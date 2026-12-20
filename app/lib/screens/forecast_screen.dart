import 'package:flutter/material.dart';

import '../models.dart';
import '../widgets.dart';
import 'detail_screen.dart';

/// Tab "7 Hari": grafik tren dan daftar harian.
class ForecastScreen extends StatelessWidget {
  final AirQualityResponse data;
  const ForecastScreen(this.data, {super.key});

  @override
  Widget build(BuildContext context) {
    final days = data.forecast;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        ScreenTitle('Prediksi 7 Hari',
            '${data.city} · ${dayMonth(days.first.date)} – ${dayMonth(days.last.date)} ${days.last.date.year}'),
        const SizedBox(height: 14),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Tren 7 Hari',
                style: TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w800, color: kInk)),
            const Text('PM2.5 (µg/m³)', style: TextStyle(color: kMuted)),
            const SizedBox(height: 8),
            TrendChart(days),
          ]),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < days.length; i++)
          DayTile(
            days[i],
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => DetailScreen(
                    day: days[i],
                    index: i,
                    previous: i > 0 ? days[i - 1] : null,
                    city: data.city))),
          ),
        const SizedBox(height: 12),
        const Text(
            'Prototype. Model belum terbukti lebih akurat dari tebakan sederhana '
            '(lihat tab Tentang). Jangan dipakai sebagai dasar keputusan kesehatan.',
            style: TextStyle(fontSize: 12, color: kMuted)),
      ],
    );
  }
}
