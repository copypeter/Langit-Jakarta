"""Hasilkan app/assets/demo.json untuk Mode Demo di aplikasi.

Untuk setiap tanggal "as-of" dari 22 Sep sampai 22 Okt 2026 (data yang tidak dipakai
training, time_idx >= 263), model dijalankan hanya dengan data sampai tanggal itu,
persis seperti /predict di main.py. Nilai aktual PM2.5 ikut disimpan untuk dibandingkan.

Pakai (dari folder backend/):  python export_demo.py
"""
import json
from pathlib import Path

import pandas as pd

import main  # memuat data dan checkpoint

ROOT = Path(__file__).resolve().parent.parent
FIRST_ASOF_IDX = 263          # time_idx terakhir yang masuk training (lihat notebook, sel 4)
full = main.df.copy()
last_idx = int(full["time_idx"].max())

snapshots = []
for idx in range(FIRST_ASOF_IDX, last_idx + 1):
    main.df = full[full["time_idx"] <= idx].copy()   # model hanya melihat data sampai idx
    snapshots.append(main.run_forecast_7_days())
main.df = full

pm = "pm25_concentration_ugm3"
actual = {
    str(r["date"])[:10]: round(float(r[pm]), 2)
    for _, r in full[full["time_idx"] >= FIRST_ASOF_IDX].iterrows()
}
train = full[full["time_idx"] <= FIRST_ASOF_IDX]
out = {
    "info": {
        "model": "Temporal Fusion Transformer (pytorch-forecasting)",
        "checkpoint_epoch": 30,
        "parameters": 25400,
        "encoder_days": main.MAX_ENCODER_LENGTH,
        "predict_days": main.MAX_PREDICTION_LENGTH,
        "data_start": str(full["date"].iloc[0])[:10],
        "data_end": str(full["date"].iloc[-1])[:10],
        "data_days": int(len(full)),
        "train_days": int(len(train)),
        "interpolated_days": 3,
        "train_mean_pm25": round(float(train[pm].mean()), 2),
    },
    "actual": actual,
    "snapshots": snapshots,
}
dest = ROOT / "app" / "assets" / "demo.json"
dest.write_text(json.dumps(out, indent=1, ensure_ascii=False), encoding="utf-8")
print(f"Tersimpan: {dest} ({len(snapshots)} tanggal)")
