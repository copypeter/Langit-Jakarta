import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'models.dart';

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Kategori PM2.5, sama dengan categorize_pm25 di backend/main.py.
String categorizePm25(double v) {
  if (v <= 15.5) return 'Baik';
  if (v <= 55.4) return 'Sedang';
  if (v <= 150.4) return 'Tidak Sehat';
  if (v <= 250.4) return 'Sangat Tidak Sehat';
  return 'Berbahaya';
}

class DemoInfo {
  final String model;
  final int checkpointEpoch;
  final int parameters;
  final int encoderDays;
  final int predictDays;
  final String dataStart;
  final String dataEnd;
  final int dataDays;
  final int trainDays;
  final int interpolatedDays;
  final double trainMeanPm25;

  const DemoInfo({
    required this.model,
    required this.checkpointEpoch,
    required this.parameters,
    required this.encoderDays,
    required this.predictDays,
    required this.dataStart,
    required this.dataEnd,
    required this.dataDays,
    required this.trainDays,
    required this.interpolatedDays,
    required this.trainMeanPm25,
  });

  factory DemoInfo.fromJson(Map<String, dynamic> j) => DemoInfo(
        model: j['model'] as String,
        checkpointEpoch: j['checkpoint_epoch'] as int,
        parameters: j['parameters'] as int,
        encoderDays: j['encoder_days'] as int,
        predictDays: j['predict_days'] as int,
        dataStart: j['data_start'] as String,
        dataEnd: j['data_end'] as String,
        dataDays: j['data_days'] as int,
        trainDays: j['train_days'] as int,
        interpolatedDays: j['interpolated_days'] as int,
        trainMeanPm25: (j['train_mean_pm25'] as num).toDouble(),
      );
}

/// Prediksi 7 hari untuk tiap tanggal "as-of" plus nilai PM2.5 aktual.
class DemoData {
  final DemoInfo info;
  final Map<String, double> actual;
  final List<AirQualityResponse> snapshots;

  const DemoData(
      {required this.info, required this.actual, required this.snapshots});

  factory DemoData.fromJson(Map<String, dynamic> j) => DemoData(
        info: DemoInfo.fromJson(j['info'] as Map<String, dynamic>),
        actual: (j['actual'] as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, (v as num).toDouble())),
        snapshots: (j['snapshots'] as List)
            .map((e) => AirQualityResponse.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  static Future<DemoData?> load() async {
    try {
      final raw = await rootBundle.loadString('assets/demo.json');
      return DemoData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null; // fitur tambahan: kegagalan tidak boleh mengganggu app
    }
  }

  double? actualOn(DateTime d) => actual[dateKey(d)];

  /// Pembanding "ulang nilai terakhir": PM2.5 aktual pada tanggal as-of.
  double? lastValueFor(AirQualityResponse s) => actualOn(s.updatedAt);

  /// Snapshot yang ketujuh harinya punya nilai aktual.
  List<AirQualityResponse> get completeSnapshots => snapshots
      .where((s) =>
          lastValueFor(s) != null &&
          s.forecast.every((f) => actualOn(f.date) != null))
      .toList();
}

class ModelScore {
  final double mae;
  final double categoryAccuracy; // 0..1
  const ModelScore(this.mae, this.categoryAccuracy);
}

class Scores {
  final int days;
  final ModelScore model;
  final ModelScore lastValue;
  final ModelScore trainMean;
  const Scores(this.days, this.model, this.lastValue, this.trainMean);
}

/// Hitung skor dari semua hari prediksi yang punya nilai aktual.
Scores? computeScores(DemoData d, Iterable<AirQualityResponse> snaps) {
  final mean = d.info.trainMeanPm25;
  var n = 0;
  var eM = 0.0, eL = 0.0, eT = 0.0;
  var cM = 0, cL = 0, cT = 0;
  for (final s in snaps) {
    final last = d.lastValueFor(s);
    if (last == null) continue;
    for (final f in s.forecast) {
      final a = d.actualOn(f.date);
      if (a == null) continue;
      n++;
      eM += (f.pm25 - a).abs();
      eL += (last - a).abs();
      eT += (mean - a).abs();
      final ca = categorizePm25(a);
      if (categorizePm25(f.pm25) == ca) cM++;
      if (categorizePm25(last) == ca) cL++;
      if (categorizePm25(mean) == ca) cT++;
    }
  }
  if (n == 0) return null;
  return Scores(n, ModelScore(eM / n, cM / n), ModelScore(eL / n, cL / n),
      ModelScore(eT / n, cT / n));
}
