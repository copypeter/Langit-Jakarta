import os
from datetime import timedelta
from pathlib import Path
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import pandas as pd
from pytorch_forecasting import TemporalFusionTransformer, TimeSeriesDataSet

# Path relatif terhadap file ini. Bisa diganti lewat environment variable
# (mis. di Colab: DATA_PATH=/content/drive/MyDrive/.../jakarta_daily_tft.csv).
BASE_DIR = Path(__file__).resolve().parent
DATA_PATH = os.getenv("DATA_PATH", str(BASE_DIR / "data" / "jakarta_daily_tft.csv"))
# Checkpoint = bobot akhir setelah epoch 30 (bukan yang terbaik menurut validasi).
CKPT_PATH = os.getenv("CKPT_PATH", str(BASE_DIR / "model" / "tft_jakarta_epoch30.ckpt"))

app = FastAPI(title="Jakarta Air & Weather AI API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

MAX_ENCODER_LENGTH = 14
MAX_PREDICTION_LENGTH = 7

UNKNOWN_REALS = [
    "pm25_concentration_ugm3",
    "pm10_concentration_ugm3",
    "ispu_calculated_index",
    "ambient_temperature_celsius",
    "relative_humidity_pct",
    "wind_speed_kmh",
    "rainfall_intensity_mm",
]
KNOWN_REALS = ["time_idx", "month", "day_of_week"]

df = pd.read_csv(DATA_PATH)
model = TemporalFusionTransformer.load_from_checkpoint(CKPT_PATH)
model.eval()


def categorize_pm25(pm25: float) -> str:
    if pm25 <= 15.5:
        return "Baik"
    elif pm25 <= 55.4:
        return "Sedang"
    elif pm25 <= 150.4:
        return "Tidak Sehat"
    elif pm25 <= 250.4:
        return "Sangat Tidak Sehat"
    else:
        return "Berbahaya"


def run_forecast_7_days():
    last_window = df.tail(MAX_ENCODER_LENGTH).copy()
    last_date = pd.to_datetime(last_window["date"].max())
    last_time_idx = int(last_window["time_idx"].max())

    future_dates = pd.date_range(
        start=last_date + timedelta(days=1),
        periods=MAX_PREDICTION_LENGTH,
        freq="D",
    )

    future_df = pd.DataFrame({
        "date": future_dates,
        "location": "Jakarta",
        "time_idx": range(last_time_idx + 1, last_time_idx + 1 + MAX_PREDICTION_LENGTH),
    })
    future_df["month"] = future_df["date"].dt.month
    future_df["day_of_week"] = future_df["date"].dt.dayofweek

    for col in UNKNOWN_REALS:
        future_df[col] = float(last_window[col].iloc[-1])

    pred_input = pd.concat([last_window, future_df], ignore_index=True)

    base_dataset = TimeSeriesDataSet(
        df,
        time_idx="time_idx",
        target="pm25_concentration_ugm3",
        group_ids=["location"],
        min_encoder_length=MAX_ENCODER_LENGTH,
        max_encoder_length=MAX_ENCODER_LENGTH,
        min_prediction_length=MAX_PREDICTION_LENGTH,
        max_prediction_length=MAX_PREDICTION_LENGTH,
        time_varying_unknown_reals=UNKNOWN_REALS,
        time_varying_known_reals=KNOWN_REALS,
        add_relative_time_idx=True,
        add_target_scales=True,
        add_encoder_length=True,
    )

    pred_dataset = TimeSeriesDataSet.from_dataset(
        base_dataset, pred_input, predict=True, stop_randomization=True
    )
    pred_loader = pred_dataset.to_dataloader(batch_size=1, shuffle=False)

    median_idx = (
        model.loss.quantiles.index(0.5)
        if 0.5 in model.loss.quantiles
        else len(model.loss.quantiles) // 2
    )
    raw_preds = model.predict(pred_loader, mode="quantiles")
    pred_values = raw_preds[0, :, median_idx].cpu().numpy()

    last_temp = float(last_window["ambient_temperature_celsius"].iloc[-1])
    last_rain = float(last_window["rainfall_intensity_mm"].iloc[-1])
    condition = "Hujan" if last_rain > 1.0 else "Cerah / Berawan"

    forecast_list = []
    for d, pm_val in zip(future_dates, pred_values):
        pm_clean = round(max(0.0, float(pm_val)), 2)
        forecast_list.append({
            "date": d.strftime("%Y-%m-%d"),
            "temp_c": round(last_temp, 1),
            "condition": condition,
            "pm25": pm_clean,
            "aqi_category": categorize_pm25(pm_clean),
        })

    last_row = last_window.iloc[-1]
    return {
        "city": "Jakarta",
        "updated_at": last_date.strftime("%Y-%m-%d"),
        # Hanya pm25 dan aqi_category yang berasal dari model.
        "weather_note": "temp_c dan condition disalin dari pengamatan terakhir (latest_observation), bukan hasil prediksi.",
        # Pengamatan terakhir (bukan prediksi), ditampilkan app sebagai info cuaca.
        "latest_observation": {
            "date": last_date.strftime("%Y-%m-%d"),
            "temp_c": round(float(last_row["ambient_temperature_celsius"]), 1),
            "humidity_pct": round(float(last_row["relative_humidity_pct"]), 1),
            "wind_kmh": round(float(last_row["wind_speed_kmh"]), 1),
            "rainfall_mm": round(float(last_row["rainfall_intensity_mm"]), 1),
        },
        "forecast_7_days": forecast_list,
    }


@app.get("/")
def root():
    return {"status": "ok", "message": "Jakarta Air & Weather AI API is running"}


@app.get("/predict")
def predict():
    return run_forecast_7_days()
