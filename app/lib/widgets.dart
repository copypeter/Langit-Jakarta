import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'models.dart';

BoxDecoration _box([Color color = Colors.white]) =>
    BoxDecoration(color: color, borderRadius: BorderRadius.circular(20));

class HeroCard extends StatelessWidget {
  final ForecastDay day;
  const HeroCard(this.day, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = day.style;
    final isToday = DateUtils.isSameDay(day.date, DateTime.now());
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _box(s.soft),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(isToday ? 'Hari ini' : shortDate(day.date),
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Chip(
            label: Text(day.aqiCategory),
            backgroundColor: Colors.white,
            side: BorderSide(color: s.main, width: 2),
          ),
          FittedBox(
            child: Text('${day.pm25.round()}',
                style:
                    const TextStyle(fontSize: 88, fontWeight: FontWeight.w800)),
          ),
          const Text('µg/m³ PM2.5'),
          const SizedBox(height: 12),
          Row(children: [
            Icon(day.icon, size: 32),
            const SizedBox(width: 8),
            Text('${day.tempC.round()}°C, ${day.condition}'),
          ]),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: _box(),
            child: Text(s.advice),
          ),
        ],
      ),
    );
  }
}

class TrendChart extends StatelessWidget {
  final List<ForecastDay> days;
  const TrendChart(this.days, {super.key});

  AxisTitles _labels(String Function(ForecastDay) text) => AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 24,
          getTitlesWidget: (value, meta) => Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(text(days[value.toInt()]),
                style: const TextStyle(fontSize: 12)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      padding: const EdgeInsets.all(16),
      decoration: _box(),
      child: BarChart(BarChartData(
        minY: 0,
        alignment: BarChartAlignment.spaceAround,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(enabled: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          topTitles: _labels((d) => '${d.pm25.round()}'),
          bottomTitles: _labels((d) => dayName(d.date)),
        ),
        barGroups: [
          for (var i = 0; i < days.length; i++)
            BarChartGroupData(x: i, barRods: [
              BarChartRodData(
                toY: days[i].pm25,
                color: days[i].style.main,
                width: 24,
                borderRadius: BorderRadius.circular(8),
              ),
            ]),
        ],
      )),
    );
  }
}

class DayTile extends StatelessWidget {
  final ForecastDay day;
  const DayTile(this.day, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: _box(),
      child: Row(children: [
        Icon(day.icon, size: 30),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(shortDate(day.date),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('${day.condition}, ${day.tempC.round()}°C'),
            ],
          ),
        ),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${day.pm25.round()} µg/m³',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: _box(day.style.soft),
                child: Text(day.aqiCategory,
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}

/// Skeleton berkedip, tanpa package tambahan.
class LoadingView extends StatefulWidget {
  const LoadingView({super.key});

  @override
  State<LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<LoadingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 800))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.4, end: 1.0).animate(_c),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final h in [56.0, 300.0, 200.0, 72.0, 72.0])
            Container(
              height: h,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: _box(const Color(0xFFDCE4E9)),
            ),
        ],
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(children: [
          const Icon(Icons.cloud_off, size: 80),
          const SizedBox(height: 16),
          const Text('Data gagal dimuat',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
        ]),
      ),
    );
  }
}
