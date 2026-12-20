"""Evaluasi model TFT pada 30 hari terakhir data (pembagian yang sama dengan notebook).

Pakai (dari folder backend/):  python evaluate.py
Hasil dicetak dan disimpan ke ../docs/evaluasi_model.json.
Data validasi (time_idx >= 264) tidak dipakai untuk training. Pembanding: ulang nilai
terakhir dan rata-rata data train.
"""
import json
import os
from pathlib import Path

import numpy as np
import pandas as pd
from pytorch_forecasting import TemporalFusionTransformer, TimeSeriesDataSet

BASE = Path(__file__).resolve().parent
DATA = os.getenv("DATA_PATH", str(BASE / "data" / "jakarta_daily_tft.csv"))
CKPT = os.getenv("CKPT_PATH", str(BASE / "model" / "tft_jakarta_epoch30.ckpt"))
ENC, PRED = 14, 7
UNK = ["pm25_concentration_ugm3", "pm10_concentration_ugm3", "ispu_calculated_index",
       "ambient_temperature_celsius", "relative_humidity_pct", "wind_speed_kmh",
       "rainfall_intensity_mm"]
KNOWN = ["time_idx", "month", "day_of_week"]
BATAS_KATEGORI = [15.5, 55.4, 150.4, 250.4]  # sama dengan categorize_pm25 di main.py

df = pd.read_csv(DATA)
cut = df["time_idx"].max() - 30
train_df = df[df["time_idx"] <= cut].copy()
val_df = df[df["time_idx"] > (cut - ENC)].copy()

training = TimeSeriesDataSet(
    train_df, time_idx="time_idx", target=UNK[0], group_ids=["location"],
    min_encoder_length=ENC, max_encoder_length=ENC,
    min_prediction_length=PRED, max_prediction_length=PRED,
    time_varying_unknown_reals=UNK, time_varying_known_reals=KNOWN,
    add_relative_time_idx=True, add_target_scales=True, add_encoder_length=True)
val = TimeSeriesDataSet.from_dataset(training, val_df, predict=False, stop_randomization=True)

model = TemporalFusionTransformer.load_from_checkpoint(CKPT)
model.eval()
mi = model.loss.quantiles.index(0.5)
out = model.predict(val.to_dataloader(batch_size=16, shuffle=False), mode="quantiles",
                    return_y=True, trainer_kwargs=dict(accelerator="cpu", logger=False,
                                                       enable_progress_bar=False))
pred = out.output[:, :, mi].cpu().numpy()
y = out.y[0].cpu().numpy()

# Window k: encoder berakhir di time_idx cut+k, target cut+k+1 .. cut+k+7
p25 = df.set_index("time_idx")[UNK[0]]
K = len(y)
assert np.allclose(np.stack([[p25[cut + k + 1 + h] for h in range(PRED)] for k in range(K)]), y, atol=1e-3)
ulang_terakhir = np.stack([[p25[cut + k]] * PRED for k in range(K)])
rata_train = np.full_like(y, train_df[UNK[0]].mean())


def kategori(a):
    return np.digitize(a, BATAS_KATEGORI, right=True)


def laporan(nama, p):
    e = p - y
    return {"model": nama, "MAE": round(float(np.abs(e).mean()), 2),
            "RMSE": round(float(np.sqrt((e ** 2).mean())), 2),
            "MAPE_persen": round(float((np.abs(e) / y).mean() * 100), 1),
            "bias_pred_minus_aktual": round(float(e.mean()), 2),
            "akurasi_kategori_persen": round(float((kategori(p) == kategori(y)).mean() * 100), 1)}


hasil = {
    "jumlah_window_validasi": int(K), "horizon_hari": PRED, "hari_train": int(len(train_df)),
    "pm25_aktual_val": {"mean": round(float(y.mean()), 2), "std": round(float(y.std()), 2),
                        "min": round(float(y.min()), 1), "max": round(float(y.max()), 1)},
    "pm25_prediksi_val": {"mean": round(float(pred.mean()), 2), "min": round(float(pred.min()), 1),
                          "max": round(float(pred.max()), 1)},
    "metrik": [laporan("TFT (median)", pred), laporan("Ulang nilai terakhir", ulang_terakhir),
               laporan("Rata-rata data train", rata_train)],
    "MAE_TFT_per_hari_ke_depan": [round(float(np.abs(pred[:, h] - y[:, h]).mean()), 2) for h in range(PRED)],
}
print(json.dumps(hasil, indent=2, ensure_ascii=False))
dest = BASE.parent / "docs" / "evaluasi_model.json"
dest.write_text(json.dumps(hasil, indent=2, ensure_ascii=False), encoding="utf-8")
