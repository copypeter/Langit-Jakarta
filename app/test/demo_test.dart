import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:langit_jakarta/demo_models.dart';
import 'package:langit_jakarta/models.dart';

DemoData _load() => DemoData.fromJson(
    jsonDecode(File('assets/demo.json').readAsStringSync())
        as Map<String, dynamic>);

void main() {
  test('kategori PM2.5 sama dengan backend/main.py', () {
    expect(categorizePm25(15.5), 'Baik');
    expect(categorizePm25(15.6), 'Sedang');
    expect(categorizePm25(55.4), 'Sedang');
    expect(categorizePm25(55.5), 'Tidak Sehat');
    expect(categorizePm25(150.4), 'Tidak Sehat');
    expect(categorizePm25(150.5), 'Sangat Tidak Sehat');
    expect(categorizePm25(250.5), 'Berbahaya');
  });

  test('demo.json: 31 tanggal, snapshot terakhir sama dengan forecast.json', () {
    final d = _load();
    expect(d.snapshots.length, 31);
    expect(dateKey(d.snapshots.first.updatedAt), '2026-09-22');
    expect(dateKey(d.snapshots.last.updatedAt), '2026-10-22');
    final main = AirQualityResponse.fromJson(
        jsonDecode(File('assets/forecast.json').readAsStringSync())
            as Map<String, dynamic>);
    for (var i = 0; i < 7; i++) {
      expect(d.snapshots.last.forecast[i].pm25, main.forecast[i].pm25);
      expect(d.snapshots.last.forecast[i].date, main.forecast[i].date);
    }
  });

  test('skor 24 tanggal lengkap sama dengan evaluasi di Python', () {
    final d = _load();
    final c = d.completeSnapshots;
    expect(c.length, 24);
    final s = computeScores(d, c)!;
    expect(s.days, 24 * 7);
    expect(s.model.mae, closeTo(24.53, 0.02));
    expect(s.lastValue.mae, closeTo(14.29, 0.02));
    expect(s.trainMean.mae, closeTo(14.37, 0.02));
    expect(s.model.categoryAccuracy, closeTo(0.833, 0.002));
  });

  test('tanggal tanpa nilai aktual dilewati, bukan dihitung nol', () {
    final d = _load();
    final s = computeScores(d, [d.snapshots.last]);
    expect(s, isNull); // 23-29 Okt belum punya nilai aktual
  });
}
