import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'models.dart';

const kInk = Color(0xFF12232E);
const kBlue = Color(0xFF1976D2);
const kBlueSoft = Color(0xFFD6E8FB);
const kMuted = Color(0xFF5B6B79);
const _kBorder = Color(0xFFE3EBF3);

/// Kartu putih bergaris tipis, bentuk dasar semua panel di desain Figma.
BoxDecoration panelBox([Color color = Colors.white]) => BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: _kBorder),
    );

class Panel extends StatelessWidget {
  final Widget child;
  final Color color;
  final EdgeInsets padding;
  const Panel(
      {super.key,
      required this.child,
      this.color = Colors.white,
      this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: panelBox(color),
        child: child,
      );
}

class ScreenTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  const ScreenTitle(this.title, this.subtitle, {super.key});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 30, fontWeight: FontWeight.w800, color: kInk)),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(color: kMuted)),
        ],
      );
}

class CategoryChip extends StatelessWidget {
  final String category;
  const CategoryChip(this.category, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = AqiStyle.of(category);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
          color: s.soft, borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: s.main, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Flexible(
          child: Text(category,
              style: TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 13, color: s.main)),
        ),
      ]),
    );
  }
}

/// Batang 5 segmen (Baik sampai Berbahaya). Segmen aktif berwarna penuh.
class AqiBar extends StatelessWidget {
  final int level;
  const AqiBar(this.level, {super.key});

  @override
  Widget build(BuildContext context) => Row(children: [
        for (var i = 0; i < AqiStyle.categories.length; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: Container(
              height: 8,
              decoration: BoxDecoration(
                color: i == level
                    ? AqiStyle.of(AqiStyle.categories[i]).main
                    : AqiStyle.of(AqiStyle.categories[i]).soft,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ],
      ]);
}

/// Kartu PM2.5: nilai, kategori, batang segmen, dan saran singkat.
class AqiPanel extends StatelessWidget {
  final String title;
  final ForecastDay day;
  final bool showAdvice;
  const AqiPanel(
      {super.key,
      required this.title,
      required this.day,
      this.showAdvice = true});

  @override
  Widget build(BuildContext context) => Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child: Text(title, style: const TextStyle(color: kMuted))),
            const SizedBox(width: 8),
            Flexible(child: CategoryChip(day.aqiCategory)),
          ]),
          const SizedBox(height: 4),
          Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('${day.pm25.round()}',
                    style: const TextStyle(
                        fontSize: 52,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: kInk)),
                const SizedBox(width: 6),
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text('µg/m³', style: TextStyle(color: kMuted)),
                ),
              ]),
          const SizedBox(height: 8),
          AqiBar(day.level),
          if (showAdvice) ...[
            const SizedBox(height: 12),
            Text(day.style.advice),
          ],
        ]),
      );
}

class MetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const MetricTile(
      {super.key,
      required this.icon,
      required this.label,
      required this.value});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: panelBox(),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
                color: kBlueSoft.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: kBlue, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(label,
                        maxLines: 1,
                        style: const TextStyle(fontSize: 12, color: kMuted)),
                  ),
                  Text(value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: kInk)),
                ]),
          ),
        ]),
      );
}

/// Dua kolom tanpa ukuran tetap, supaya tidak overflow di layar sempit.
class TileGrid extends StatelessWidget {
  final List<Widget> tiles;
  const TileGrid(this.tiles, {super.key});

  @override
  Widget build(BuildContext context) => Column(children: [
        for (var i = 0; i < tiles.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              Expanded(child: tiles[i]),
              const SizedBox(width: 10),
              Expanded(
                  child: i + 1 < tiles.length
                      ? tiles[i + 1]
                      : const SizedBox.shrink()),
            ]),
          ),
      ]);
}

class TrendChart extends StatelessWidget {
  final List<ForecastDay> days;
  const TrendChart(this.days, {super.key});

  AxisTitles _labels(String Function(ForecastDay) text, {bool bold = false}) =>
      AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 26,
          interval: 1,
          getTitlesWidget: (value, meta) {
            final i = value.toInt();
            if (value != i.toDouble() || i < 0 || i >= days.length) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(text(days[i]),
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                      color: bold ? kInk : kMuted)),
            );
          },
        ),
      );

  @override
  Widget build(BuildContext context) {
    final maxY = days.map((d) => d.pm25).reduce((a, b) => a > b ? a : b);
    return SizedBox(
      height: 190,
      child: LineChart(LineChartData(
        minX: -0.4,
        maxX: days.length - 0.6,
        minY: 0,
        maxY: maxY * 1.15,
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: (maxY * 1.15) / 3,
          getDrawingHorizontalLine: (_) =>
              const FlLine(color: _kBorder, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          topTitles: _labels((d) => '${d.pm25.round()}', bold: true),
          bottomTitles: _labels((d) => dayName(d.date)),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < days.length; i++)
                FlSpot(i.toDouble(), days[i].pm25),
            ],
            color: kBlue,
            barWidth: 2.5,
            dotData: FlDotData(
              getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                  radius: 4,
                  color: Colors.white,
                  strokeWidth: 2.5,
                  strokeColor: kBlue),
            ),
          ),
        ],
      )),
    );
  }
}

class DayTile extends StatelessWidget {
  final ForecastDay day;
  final VoidCallback? onTap;
  const DayTile(this.day, {super.key, this.onTap});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: _kBorder)),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                SizedBox(
                  width: 70,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(dayName(day.date),
                            style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: kInk)),
                        Text(dayMonth(day.date),
                            style: const TextStyle(
                                fontSize: 12, color: kMuted)),
                      ]),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          CategoryChip(day.aqiCategory),
                          const SizedBox(height: 3),
                          Text('PM2.5 ${day.pm25.round()}',
                              style: const TextStyle(
                                  fontSize: 12, color: kMuted)),
                        ]),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right, color: kMuted),
              ]),
            ),
          ),
        ),
      );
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
          for (final h in [56.0, 150.0, 170.0, 72.0, 72.0])
            Container(
              height: h,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: panelBox(const Color(0xFFDCE4E9)),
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
