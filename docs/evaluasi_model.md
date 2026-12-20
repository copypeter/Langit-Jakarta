# Evaluasi model TFT (PM2.5, 7 hari)

Dihasilkan oleh `backend/evaluate.py`. Angka lengkap ada di `evaluasi_model.json`.

## Cara evaluasi
- Pembagian data sama dengan notebook (`notebooks/TugasAkhirAI.ipynb`, sel 4): 264 hari pertama untuk training,
  30 hari terakhir (time_idx 264 sampai 293, 24 window 14 hari ke 7 hari) untuk validasi.
- Checkpoint disimpan dengan `trainer.save_checkpoint` (epoch 30, bukan "best by val_loss"), jadi data validasi tidak dipakai
  untuk memilih model. Data validasi hanya dipakai untuk penjadwal learning rate selama training.
- Tidak ada set test terpisah.

## Hasil (data validasi, horizon 7 hari)
| Model | MAE | RMSE | MAPE | Bias | Akurasi kategori |
|---|---|---|---|---|---|
| **TFT (median)** | **24,43** | **27,69** | 44,0% | +22,26 | 83,3% |
| Ulang nilai terakhir | 14,29 | 18,24 | 23,6% | +3,17 | 76,8% |
| Rata-rata data train | 14,37 | 16,89 | 25,0% | +7,13 | 83,3% |

Satuan MAE, RMSE, dan bias: µg/m³. PM2.5 aktual pada validasi: rata-rata 65,8 (rentang 34,4 sampai 100,2).

## Temuan
1. **TFT lebih buruk dari dua pembanding sederhana** (MAE 24,4 berbanding 14,3).
2. **Prediksi hampir konstan.** Rentang prediksi hanya 84,5 sampai 95,0 (rata-rata 88,0), padahal aktual 34,4 sampai 100,2.
   Model selalu menebak sekitar 88 dan tidak mengikuti input. Rata-rata PM2.5 14 hari terakhir data adalah 58,1, sedangkan
   prediksi 23 sampai 29 Okt sekitar 86 sampai 90.
3. **Akurasi kategori 83,3% tidak berarti.** Pada validasi, 140 dari 168 nilai aktual berada di kategori "Tidak Sehat". Menebak
   kategori mayoritas atau rata-rata sudah memberi 83,3%, sama dengan TFT.
4. Rubrik meminta akurasi ≥85% untuk nilai Excellent. Dengan hasil di atas, angka itu tidak bisa diklaim secara jujur.

## Catatan data
- Notebook mengambil baris `province == "DKI Jakarta"` pada dataset ISPU. Stasiun di dalamnya termasuk Bekasi, Bogor,
  dan Tangsel (label wilayah Jabodetabek).
- 3 dari 294 hari tidak ada observasi dan diisi interpolasi linear.
- `climate_data.csv` tidak dipakai di notebook; data dibuat hanya dari dataset ISPU.
- Hanya 294 hari data (264 untuk training) dengan model 25.400 parameter.
