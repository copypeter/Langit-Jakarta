import 'package:flutter/material.dart';

import '../models.dart';
import '../widgets.dart';

/// Tab "Hari Ini": PM2.5 hasil prediksi untuk hari pertama, plus pengamatan terakhir.
class TodayScreen extends StatelessWidget {
  final AirQualityResponse data;
  const TodayScreen(this.data, {super.key});

  @override
  Widget build(BuildContext context) {
    final first = data.forecast.first;
    final obs = data.observation;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        ScreenTitle(data.city, 'Prediksi untuk ${fullDate(first.date)}'),
        const SizedBox(height: 14),
        Panel(
          color: kBlueSoft,
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        'Pengamatan terakhir · ${dayMonth(obs?.date ?? first.date)}',
                        style: const TextStyle(color: kMuted)),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                          '${(obs?.tempC ?? first.tempC).round()}°C',
                          style: const TextStyle(
                              fontSize: 52,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              color: kInk)),
                    ),
                    Text(first.condition,
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: kInk)),
                  ]),
            ),
            Icon(first.icon, size: 72, color: kBlue),
          ]),
        ),
        const SizedBox(height: 12),
        AqiPanel(title: 'Prediksi Kualitas Udara (PM2.5)', day: first),
        if (obs != null) ...[
          const SizedBox(height: 12),
          TileGrid([
            MetricTile(
                icon: Icons.water_drop_outlined,
                label: 'Kelembapan',
                value: '${obs.humidityPct.round()}%'),
            MetricTile(
                icon: Icons.air,
                label: 'Kecepatan Angin',
                value: '${obs.windKmh.round()} km/jam'),
            MetricTile(
                icon: Icons.grain,
                label: 'Curah Hujan',
                value: '${obs.rainfallMm.toStringAsFixed(1)} mm'),
            MetricTile(
                icon: Icons.event_outlined,
                label: 'Data terakhir',
                value: dayMonth(obs.date)),
          ]),
        ],
        const SizedBox(height: 4),
        const Text(
            'Hanya PM2.5 yang diprediksi model AI. Suhu, kelembapan, angin, '
            'dan hujan adalah pengamatan terakhir, bukan prediksi.',
            style: TextStyle(fontSize: 12, color: kMuted)),
        const SizedBox(height: 12),
        const Text(
            'Prototype. Model belum terbukti lebih akurat dari tebakan sederhana '
            '(lihat tab Tentang). Jangan dipakai sebagai dasar keputusan kesehatan.',
            style: TextStyle(fontSize: 12, color: kMuted)),
      ],
    );
  }
}
