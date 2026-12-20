import 'package:flutter/material.dart';

class ForecastDay {
  final DateTime date;
  final double tempC;
  final String condition;
  final double pm25;
  final String aqiCategory;

  const ForecastDay({
    required this.date,
    required this.tempC,
    required this.condition,
    required this.pm25,
    required this.aqiCategory,
  });

  factory ForecastDay.fromJson(Map<String, dynamic> json) => ForecastDay(
        date: DateTime.parse(json['date'] as String),
        tempC: (json['temp_c'] as num).toDouble(),
        condition: json['condition'] as String,
        pm25: (json['pm25'] as num).toDouble(),
        aqiCategory: json['aqi_category'] as String,
      );

  AqiStyle get style => AqiStyle.of(aqiCategory);

  IconData get icon {
    final c = condition.toLowerCase();
    if (c.contains('hujan')) return Icons.water_drop_outlined;
    if (c.contains('cerah')) return Icons.wb_sunny_outlined;
    if (c.contains('berawan')) return Icons.cloud_outlined;
    return Icons.help_outline;
  }
}

class AirQualityResponse {
  final String city;
  final DateTime updatedAt;
  final List<ForecastDay> forecast;

  const AirQualityResponse({
    required this.city,
    required this.updatedAt,
    required this.forecast,
  });

  factory AirQualityResponse.fromJson(Map<String, dynamic> json) =>
      AirQualityResponse(
        city: json['city'] as String,
        updatedAt: DateTime.parse(json['updated_at'] as String),
        forecast: (json['forecast_7_days'] as List)
            .map((e) => ForecastDay.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// Ubah warna dan saran di sini.
class AqiStyle {
  final Color main;
  final Color soft;
  final String advice;

  const AqiStyle(this.main, this.soft, this.advice);

  static AqiStyle of(String category) => switch (category.trim().toLowerCase()) {
        'baik' => const AqiStyle(Color(0xFF1E7F4F), Color(0xFFD5F0E0),
            'Udara bersih. Cocok untuk olahraga di luar.'),
        'sedang' => const AqiStyle(Color(0xFFE0AC00), Color(0xFFFFF0B8),
            'Aman untuk umumnya. Kelompok sensitif kurangi aktivitas berat.'),
        'tidak sehat' => const AqiStyle(Color(0xFFD9590A), Color(0xFFFFE3CF),
            'Kurangi aktivitas berat di luar dan pakai masker.'),
        'sangat tidak sehat' => const AqiStyle(Color(0xFFC62828),
            Color(0xFFFADADA), 'Hindari aktivitas di luar ruangan.'),
        'berbahaya' => const AqiStyle(Color(0xFF5B1030), Color(0xFFEAD3DD),
            'Tetap di dalam ruangan dan tutup jendela.'),
        _ => const AqiStyle(Color(0xFF607D8B), Color(0xFFE3E8EB),
            'Kategori udara tidak dikenali.'),
      };
}

const _days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
];

String dayName(DateTime d) => _days[d.weekday - 1];
String shortDate(DateTime d) => '${dayName(d)}, ${d.day} ${_months[d.month - 1]}';

/// Waktu ber-zona (Z atau +07:00) diubah ke WIB; tanpa zona dianggap WIB.
String updatedLabel(DateTime d) {
  final w = d.isUtc ? d.add(const Duration(hours: 7)) : d;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${shortDate(w)} ${w.year}, ${two(w.hour)}.${two(w.minute)} WIB';
}
