import 'package:flutter/material.dart';

import '../models.dart';
import '../widgets.dart';

/// Tab "Tentang": cakupan, cara kerja, dan evaluasi model apa adanya.
class AboutScreen extends StatelessWidget {
  final AirQualityResponse? data;
  final VoidCallback? onOpenDemo;
  const AboutScreen(this.data, {super.key, this.onOpenDemo});

  Widget _section(String title, String body) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Panel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w800, color: kInk)),
            const SizedBox(height: 6),
            Text(body),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final d = data;
    return ListView(padding: const EdgeInsets.all(16), children: [
      const ScreenTitle('Tentang', 'Langit Jakarta · prototype'),
      const SizedBox(height: 14),
      if (onOpenDemo != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: kBlue,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: onOpenDemo,
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Row(children: [
                  Icon(Icons.science_outlined, color: Colors.white, size: 30),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Mode Demo',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800)),
                          Text(
                              'Majukan atau mundurkan tanggal, bandingkan prediksi dengan data aktual.',
                              style: TextStyle(color: Colors.white)),
                        ]),
                  ),
                  Icon(Icons.chevron_right, color: Colors.white),
                ]),
              ),
            ),
          ),
        ),
      _section('Apa ini?',
          'Aplikasi prototype untuk melihat prediksi kualitas udara (PM2.5) '
          'Jakarta 7 hari ke depan. Proyek AoL Artificial Intelligence, SDG 11 '
          '(Sustainable Cities and Communities).'),
      _section('Cara kerja',
          'Model Temporal Fusion Transformer membaca 14 hari data terakhir '
          'lalu memprediksi PM2.5 untuk 7 hari berikutnya. Prototype ini '
          'memakai hasil prediksi tetap${d == null ? '' : ' (data sampai ${dayMonth(d.updatedAt)} ${d.updatedAt.year})'}.'),
      _section('Yang diprediksi',
          'Hanya PM2.5. Suhu, kelembapan, angin, dan curah hujan adalah '
          'pengamatan terakhir pada data, bukan hasil prediksi.'),
      _section('Evaluasi model',
          'Diuji pada 30 hari terakhir data yang tidak dipakai untuk '
          'training.\n'
          '• Akurasi kategori udara: 83,3%. Angka yang sama didapat dengan '
          'selalu menebak "Tidak Sehat", karena 83% hari uji berada di '
          'kategori itu.\n'
          '• Galat rata-rata (MAE): 24,4 µg/m³. Tebakan sederhana '
          '"ulang nilai terakhir" mencapai 14,3 µg/m³, jadi model ini belum '
          'lebih baik dari baseline.'),
      _section('Keterbatasan',
          'Data hanya 294 hari dan dipakai untuk demonstrasi. Angka "Jakarta" '
          'adalah rata-rata 9 stasiun berlabel DKI Jakarta di dataset, termasuk '
          '4 stasiun di Bekasi, Bogor, Tangsel, dan Depok. Jangan dipakai '
          'sebagai dasar keputusan kesehatan.'),
    ]);
  }
}
