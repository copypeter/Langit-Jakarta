import 'package:flutter/material.dart';

import '../models.dart';
import '../widgets.dart';

/// Detail satu hari prediksi.
class DetailScreen extends StatelessWidget {
  final ForecastDay day;
  final int index;
  final ForecastDay? previous;
  final String city;
  const DetailScreen(
      {super.key,
      required this.day,
      required this.index,
      required this.previous,
      required this.city});

  String _delta() {
    final p = previous;
    if (p == null) return '—';
    final d = day.pm25 - p.pm25;
    final sign = d > 0 ? '+' : '';
    return '$sign${d.toStringAsFixed(1)} µg/m³';
  }

  @override
  Widget build(BuildContext context) {
    final s = day.style;
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Row(children: [
            Material(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(0xFFE3EBF3))),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => Navigator.of(context).pop(),
                child: const Padding(
                    padding: EdgeInsets.all(10),
                    child: Icon(Icons.arrow_back, color: kInk)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fullDate(day.date),
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: kInk)),
                    Text('Prediksi harian · $city',
                        style: const TextStyle(color: kMuted)),
                  ]),
            ),
          ]),
          const SizedBox(height: 16),
          AqiPanel(title: 'Prediksi PM2.5', day: day, showAdvice: false),
          const SizedBox(height: 16),
          const Text('Parameter',
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w800, color: kInk)),
          const SizedBox(height: 8),
          TileGrid([
            MetricTile(
                icon: Icons.cloud_outlined,
                label: 'PM2.5',
                value: '${day.pm25.toStringAsFixed(1)} µg/m³'),
            MetricTile(
                icon: Icons.speed,
                label: 'Kategori',
                value: day.aqiCategory),
            MetricTile(
                icon: Icons.trending_up,
                label: 'Selisih kemarin',
                value: _delta()),
            MetricTile(
                icon: Icons.event_outlined,
                label: 'Hari prediksi',
                value: '${index + 1} dari 7'),
          ]),
          const SizedBox(height: 6),
          Panel(
            color: s.soft,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Saran',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, color: s.main)),
                  const SizedBox(height: 4),
                  Text(s.advice),
                ]),
          ),
        ]),
      ),
    );
  }
}
