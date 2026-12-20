# Langit Jakarta

Aplikasi mobile (Flutter) untuk melihat **prediksi kualitas udara (PM2.5) Jakarta 7 hari ke depan**,
ditenagai model **Temporal Fusion Transformer (TFT)**. Proyek AoL Artificial Intelligence (COMP6065001),
topik SDG 11 (Sustainable Cities and Communities): *air pollution in densely populated areas*.

> **"Jakarta" di data** = rata-rata 9 stasiun berlabel DKI Jakarta, termasuk 4 stasiun di Bekasi, Bogor, Tangsel, dan Depok (Jabodetabek).
>
> **Ruang lingkup prediksi.** Model AI hanya memprediksi **PM2.5** untuk 7 hari. Suhu dan kondisi cuaca
> pada aplikasi adalah **pengamatan terakhir** pada data (bukan prediksi) dan ditandai demikian di layar.

## Struktur
| Folder | Isi |
|---|---|
| `app/` | Aplikasi Flutter (`lib/`, `assets/forecast.json`, `test/`, `android/`) |
| `backend/` | API FastAPI (`main.py`), `export_forecast.py`, `export_demo.py`, `evaluate.py`, `requirements.txt` |
| `backend/data/` | `jakarta_daily_tft.csv` (data model), dataset pendukung ISPU, stasiun, provinsi, dan `climate_data.zip` (data iklim 2010 sampai 2020, **tidak dipakai** oleh model atau aplikasi) |
| `backend/model/` | `tft_jakarta_epoch30.ckpt` (bobot akhir setelah epoch 30, pytorch-lightning 2.6.6). Di notebook dan Drive file ini bernama `tft_jakarta_best.ckpt`, tetapi **bukan yang terbaik menurut validasi** (lihat `docs/evaluasi_model.md`) |
| `notebooks/` | `TugasAkhirAI.ipynb` (Colab): pembuatan data harian, training TFT, uji API |
| `docs/` | `design/` (Figma), `screenshots/` (tampilan app), `evaluasi_model.md` dan `.json` (hasil evaluasi) |

## Cara kerja
1. Model membaca 14 hari terakhir data Jakarta (`jakarta_daily_tft.csv`, 2 Jan sampai 22 Okt 2026).
2. Model memprediksi PM2.5 untuk 7 hari berikutnya (23 sampai 29 Okt 2026), lalu dikelompokkan jadi kategori
   Baik / Sedang / Tidak Sehat / Sangat Tidak Sehat / Berbahaya.
3. Hasilnya disimpan sebagai `app/assets/forecast.json`. **Prototype membaca file ini**, jadi app jalan
   offline tanpa server.

## Mode Demo
Data utama selalu sama (prediksi 23 sampai 29 Okt 2026). Untuk menguji lebih banyak kasus, buka tab **Tentang**, lalu
kartu **Mode Demo**:
- Mundur atau maju 1 hari (atau geser slider) pada 31 tanggal: **22 Sep sampai 22 Okt 2026**. Model hanya diberi data
  sampai tanggal itu, dan tanggal-tanggal ini tidak dipakai saat training.
- Prediksi dibandingkan dengan nilai aktual (grafik, tabel selisih, kategori cocok atau tidak).
- Skor tanggal itu dan skor seluruh rentang (24 tanggal dengan 7 hari aktual lengkap), dibandingkan dengan tebakan
  sederhana "ulang nilai terakhir" dan "rata-rata data train".
- Tab Hari Ini dan 7 Hari ikut menampilkan data tanggal pilihan, dengan banner kuning dan tombol kembali.

Semua jalan offline dari `app/assets/demo.json`. Ini bukan admin panel (tidak ada login atau edit data).
Buat ulang filenya: `cd backend && python export_demo.py`.

## Menjalankan aplikasi
Butuh Flutter SDK 3.x dan Android SDK.
```bash
cd app
flutter pub get
flutter run                  # HP atau emulator
flutter test
flutter build apk --release  # app/build/app/outputs/flutter-apk/app-release.apk
```
Memakai backend langsung (bukan data tetap):
`flutter run --dart-define=API_BASE_URL=http://alamat-server:8000`

## Menjalankan backend
```bash
cd backend
pip install torch --index-url https://download.pytorch.org/whl/cpu
pip install -r requirements.txt
uvicorn main:app --port 8000     # GET /predict
python export_forecast.py        # perbarui app/assets/forecast.json
```
Path data dan model relatif terhadap `main.py`. Ganti lewat environment variable `DATA_PATH` dan `CKPT_PATH`
(mis. di Colab).

## Memasang APK di HP Android
1. Unduh `LangitJakarta-v1.1.1.apk` dari branch [`apk-build`](../../blob/apk-build/LangitJakarta-v1.1.1.apk) (tombol *Download raw file*; repo private, perlu login dan akses). Atau build sendiri dengan perintah di atas.
2. Buka file di HP dan izinkan "Install unknown apps" bila diminta.
3. Jika Play Protect memberi peringatan, pilih "Install anyway" (APK memakai debug key, bukan Play Store).

APK hanya untuk Android.

## Format JSON
```json
{ "city": "Jakarta", "updated_at": "2026-10-22",
  "forecast_7_days": [
    { "date": "2026-10-23", "temp_c": 30.9, "condition": "Hujan",
      "pm25": 89.64, "aqi_category": "Tidak Sehat" } ],
  "latest_observation": { "date": "2026-10-22", "temp_c": 30.9, "humidity_pct": 71.2,
                          "wind_kmh": 5.7, "rainfall_mm": 14.4 } }
```

## Catatan data
`indonesia_kualitas_udara_ispu_enriched.csv` memiliki kolom turunan (mis. `cot_atmospheric_health_rationale`,
`confidence_score`) yang tampak dihasilkan otomatis. Asal dan cara pembuatan data harus dijelaskan di laporan.

## Evaluasi model (ringkas)
Pada 30 hari validasi, TFT mendapat MAE 24,4 µg/m³, lebih buruk dari baseline "ulang nilai terakhir" (14,3) dan
"rata-rata data" (14,4). Prediksinya hampir konstan (sekitar 88). Rincian dan penjelasan ada di
[`docs/evaluasi_model.md`](docs/evaluasi_model.md). Jalankan ulang: `cd backend && python evaluate.py`.

## Belum ada di repo
Perbaikan model (lihat evaluasi), laporan, buku petunjuk, form kontribusi, AI Use Declaration, dan presentasi.
