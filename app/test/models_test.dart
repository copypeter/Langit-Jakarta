import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:langit_jakarta/models.dart';

ForecastDay _day(String condition) => ForecastDay(
      date: DateTime(2026, 10, 23),
      tempC: 30,
      condition: condition,
      pm25: 50,
      aqiCategory: 'Sedang',
    );

void main() {
  test('ikon cuaca mengenali semua nilai dari main.py', () {
    expect(_day('Hujan').icon, Icons.water_drop_outlined);
    expect(_day('Cerah / Berawan').icon, Icons.wb_sunny_outlined);
    expect(_day('Berawan').icon, Icons.cloud_outlined);
    expect(_day('???').icon, Icons.help_outline);
  });

  test('semua kategori dari main.py punya gaya', () {
    for (final c in [
      'Baik', 'Sedang', 'Tidak Sehat', 'Sangat Tidak Sehat', 'Berbahaya'
    ]) {
      expect(AqiStyle.of(c).advice, isNot('Kategori udara tidak dikenali.'));
    }
  });
}
