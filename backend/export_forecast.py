"""Jalankan model TFT dan simpan hasil prediksi ke app/assets/forecast.json.

Pakai (dari folder backend/):  python export_forecast.py
"""
import json
from pathlib import Path

import main  # memuat data dan checkpoint (lihat DATA_PATH / CKPT_PATH di main.py)

out = Path(__file__).resolve().parent.parent / "app" / "assets" / "forecast.json"
out.write_text(
    json.dumps(main.run_forecast_7_days(), indent=2, ensure_ascii=False),
    encoding="utf-8",
)
print(f"Tersimpan: {out}")
