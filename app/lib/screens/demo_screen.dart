import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../demo_models.dart';
import '../models.dart';
import '../widgets.dart';

const _kLast = Color(0xFFE07B00);

/// Mode Demo: pilih tanggal lampau, bandingkan prediksi dengan nilai aktual.
class DemoScreen extends StatefulWidget {
  final DemoData demo;
  final int initialIndex;
  final ValueChanged<int> onChanged;
  const DemoScreen(
      {super.key,
      required this.demo,
      required this.initialIndex,
      required this.onChanged});

  @override
  State<DemoScreen> createState() => _DemoScreenState();
}

class _DemoScreenState extends State<DemoScreen> {
  late int _i = widget.initialIndex;

  int get _lastIndex => widget.demo.snapshots.length - 1;

  void _set(int i) {
    final v = i.clamp(0, _lastIndex);
    setState(() => _i = v);
    widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.demo;
    final s = d.snapshots[_i];
    final dayScores = computeScores(d, [s]);
    final complete = d.completeSnapshots;
    final allScores = computeScores(d, complete);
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
            const Expanded(
              child: ScreenTitleSmall('Mode Demo',
                  'Uji prediksi pada tanggal lampau di data'),
            ),
          ]),
          const SizedBox(height: 14),
          Panel(
            child: Column(children: [
              const Text('Model hanya melihat data sampai tanggal ini',
                  style: TextStyle(color: kMuted, fontSize: 12)),
              const SizedBox(height: 4),
              Text(fullDate(s.updatedAt),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800, color: kInk)),
              Slider(
                value: _i.toDouble(),
                min: 0,
                max: _lastIndex.toDouble(),
                divisions: _lastIndex,
                onChanged: (v) => _set(v.round()),
              ),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _i > 0 ? () => _set(_i - 1) : null,
                    icon: const Icon(Icons.chevron_left),
                    label: const FittedBox(fit: BoxFit.scaleDown, child: Text('Mundur 1 hari', maxLines: 1)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _i < _lastIndex ? () => _set(_i + 1) : null,
                    icon: const Icon(Icons.chevron_right),
                    label: const FittedBox(fit: BoxFit.scaleDown, child: Text('Maju 1 hari', maxLines: 1)),
                  ),
                ),
              ]),
              TextButton(
                onPressed: _i == _lastIndex ? null : () => _set(_lastIndex),
                child: Text('Kembali ke ${dayMonth(d.snapshots.last.updatedAt)}'),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          Panel(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Prediksi vs Aktual',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: kInk)),
                  const Text('PM2.5 (µg/m³), 7 hari setelah tanggal ini',
                      style: TextStyle(color: kMuted, fontSize: 12)),
                  const SizedBox(height: 8),
                  _CompareChart(demo: d, snapshot: s),
                  const SizedBox(height: 8),
                  const Wrap(spacing: 14, runSpacing: 4, children: [
                    _Legend(kBlue, 'Prediksi model'),
                    _Legend(kInk, 'Aktual'),
                    _Legend(_kLast, 'Ulang nilai terakhir'),
                  ]),
                ]),
          ),
          const SizedBox(height: 12),
          _DayTable(demo: d, snapshot: s),
          const SizedBox(height: 12),
          if (dayScores != null)
            _ScorePanel(
                title: 'Skor tanggal ini',
                subtitle: '${dayScores.days} hari punya nilai aktual',
                scores: dayScores)
          else
            const Panel(
                child: Text('Belum ada nilai aktual untuk tanggal ini.')),
          const SizedBox(height: 12),
          if (allScores != null)
            _ScorePanel(
                title: 'Skor seluruh rentang',
                subtitle:
                    '${complete.length} tanggal dengan 7 hari aktual lengkap (${allScores.days} prediksi)',
                scores: allScores),
          const SizedBox(height: 12),
          _InfoPanel(d.info),
        ]),
      ),
    );
  }
}

class ScreenTitleSmall extends StatelessWidget {
  final String title;
  final String subtitle;
  const ScreenTitleSmall(this.title, this.subtitle, {super.key});

  @override
  Widget build(BuildContext context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800, color: kInk)),
            Text(subtitle, style: const TextStyle(color: kMuted)),
          ]);
}

class _Legend extends StatelessWidget {
  final Color color;
  final String text;
  const _Legend(this.color, this.text);

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(text, style: const TextStyle(fontSize: 12, color: kMuted)),
      ]);
}

class _CompareChart extends StatelessWidget {
  final DemoData demo;
  final AirQualityResponse snapshot;
  const _CompareChart({required this.demo, required this.snapshot});

  @override
  Widget build(BuildContext context) {
    final f = snapshot.forecast;
    final last = demo.lastValueFor(snapshot);
    final actual = <FlSpot>[
      for (var i = 0; i < f.length; i++)
        if (demo.actualOn(f[i].date) != null)
          FlSpot(i.toDouble(), demo.actualOn(f[i].date)!),
    ];
    final all = [
      ...f.map((e) => e.pm25),
      ...actual.map((e) => e.y),
      if (last != null) last,
    ];
    final maxY = all.reduce((a, b) => a > b ? a : b) * 1.15;
    return SizedBox(
      height: 200,
      child: LineChart(LineChartData(
        minX: -0.3,
        maxX: f.length - 0.7,
        minY: 0,
        maxY: maxY,
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: maxY / 4,
          getDrawingHorizontalLine: (_) =>
              const FlLine(color: Color(0xFFE3EBF3), strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 34,
              interval: maxY / 4,
              getTitlesWidget: (v, m) => Text(v.round().toString(),
                  style: const TextStyle(fontSize: 11, color: kMuted)),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              interval: 1,
              getTitlesWidget: (v, m) {
                final i = v.toInt();
                if (v != i.toDouble() || i < 0 || i >= f.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(dayName(f[i].date),
                      style: const TextStyle(fontSize: 11, color: kMuted)),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          if (last != null)
            LineChartBarData(
              spots: [
                for (var i = 0; i < f.length; i++) FlSpot(i.toDouble(), last)
              ],
              color: _kLast,
              barWidth: 2,
              dashArray: [6, 4],
              dotData: const FlDotData(show: false),
            ),
          LineChartBarData(
            spots: [
              for (var i = 0; i < f.length; i++)
                FlSpot(i.toDouble(), f[i].pm25)
            ],
            color: kBlue,
            barWidth: 2.5,
            dotData: const FlDotData(show: true),
          ),
          if (actual.isNotEmpty)
            LineChartBarData(
              spots: actual,
              color: kInk,
              barWidth: 2.5,
              dotData: const FlDotData(show: true),
            ),
        ],
      )),
    );
  }
}

class _DayTable extends StatelessWidget {
  final DemoData demo;
  final AirQualityResponse snapshot;
  const _DayTable({required this.demo, required this.snapshot});

  Widget _cell(String t,
          {double flex = 1,
          bool bold = false,
          Color? color,
          TextAlign align = TextAlign.right}) =>
      Expanded(
        flex: (flex * 10).round(),
        child: Text(t,
            textAlign: align,
            style: TextStyle(
                fontSize: 13,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                color: color ?? kInk)),
      );

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(children: [
        Row(children: [
          _cell('Tanggal', flex: 1.5, align: TextAlign.left, color: kMuted),
          _cell('Prediksi', color: kMuted),
          _cell('Aktual', color: kMuted),
          _cell('Selisih', color: kMuted),
          _cell('Kat.', flex: 0.7, color: kMuted),
        ]),
        const Divider(height: 14),
        for (final f in snapshot.forecast) ...[
          Builder(builder: (_) {
            final a = demo.actualOn(f.date);
            final ok = a != null && categorizePm25(a) == f.aqiCategory;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                _cell('${dayName(f.date)}, ${dayMonth(f.date)}',
                    flex: 1.5, align: TextAlign.left),
                _cell(f.pm25.toStringAsFixed(1), bold: true),
                _cell(a == null ? '—' : a.toStringAsFixed(1)),
                _cell(a == null ? '—' : (f.pm25 - a).toStringAsFixed(1)),
                Expanded(
                  flex: 7,
                  child: a == null
                      ? const Text('—', textAlign: TextAlign.right)
                      : Icon(ok ? Icons.check_circle : Icons.cancel,
                          size: 18,
                          color: ok ? const Color(0xFF1E7F4F) : const Color(0xFFC62828)),
                ),
              ]),
            );
          }),
        ],
        const SizedBox(height: 4),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text('Kat. = kategori prediksi sama dengan kategori aktual',
              style: TextStyle(fontSize: 11, color: kMuted)),
        ),
      ]),
    );
  }
}

class _ScorePanel extends StatelessWidget {
  final String title;
  final String subtitle;
  final Scores scores;
  const _ScorePanel(
      {required this.title, required this.subtitle, required this.scores});

  TableRow _row(String name, ModelScore s, {bool best = false}) =>
      TableRow(children: [
        Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Text(name,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: best ? FontWeight.w800 : FontWeight.w400,
                    color: kInk))),
        Text(s.mae.toStringAsFixed(1),
            textAlign: TextAlign.right,
            style: TextStyle(
                fontSize: 13,
                fontWeight: best ? FontWeight.w800 : FontWeight.w400)),
        Text('${(s.categoryAccuracy * 100).toStringAsFixed(1)}%',
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 13)),
      ]);

  @override
  Widget build(BuildContext context) {
    final maes = [scores.model.mae, scores.lastValue.mae, scores.trainMean.mae];
    final bestMae = maes.reduce((a, b) => a < b ? a : b);
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w800, color: kInk)),
        Text(subtitle, style: const TextStyle(fontSize: 12, color: kMuted)),
        const SizedBox(height: 8),
        Table(
          columnWidths: const {
            0: FlexColumnWidth(2.4),
            1: FlexColumnWidth(1),
            2: FlexColumnWidth(1.2),
          },
          children: [
            const TableRow(children: [
              Text('Model', style: TextStyle(fontSize: 12, color: kMuted)),
              Text('MAE',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 12, color: kMuted)),
              Text('Kategori',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 12, color: kMuted)),
            ]),
            _row('TFT (model app)', scores.model,
                best: scores.model.mae == bestMae),
            _row('Ulang nilai terakhir', scores.lastValue,
                best: scores.lastValue.mae == bestMae),
            _row('Rata-rata data train', scores.trainMean,
                best: scores.trainMean.mae == bestMae),
          ],
        ),
        const SizedBox(height: 6),
        const Text('MAE dalam µg/m³, makin kecil makin baik (tebal = terbaik).',
            style: TextStyle(fontSize: 11, color: kMuted)),
      ]),
    );
  }
}

class _InfoPanel extends StatelessWidget {
  final DemoInfo i;
  const _InfoPanel(this.i);

  Widget _line(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 4, child: Text(k, style: const TextStyle(color: kMuted, fontSize: 13))),
          Expanded(flex: 6, child: Text(v, textAlign: TextAlign.right, style: const TextStyle(fontSize: 13))),
        ]),
      );

  @override
  Widget build(BuildContext context) => Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Info model dan data',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, color: kInk)),
          const SizedBox(height: 6),
          _line('Model', i.model),
          _line('Parameter', '${(i.parameters / 1000).toStringAsFixed(1)} ribu'),
          _line('Checkpoint', 'epoch ${i.checkpointEpoch}'),
          _line('Jendela', '${i.encoderDays} hari data untuk ${i.predictDays} hari prediksi'),
          _line('Rentang data', '${i.dataStart} s/d ${i.dataEnd} (${i.dataDays} hari)'),
          _line('Data training', '${i.trainDays} hari pertama'),
          _line('Hari diinterpolasi', '${i.interpolatedDays} hari'),
        ]),
      );
}
