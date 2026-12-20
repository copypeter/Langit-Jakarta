import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import 'models.dart';

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);
}

class ApiService {
  // Kosong (default): baca data tetap dari assets/forecast.json (mode prototype).
  // Untuk memakai backend: flutter run --dart-define=API_BASE_URL=https://xxx
  static const baseUrl = String.fromEnvironment('API_BASE_URL');

  Future<AirQualityResponse> fetchForecast() async {
    if (baseUrl.isEmpty) return _fromAsset();
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/predict'),
        headers: const {
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      ).timeout(const Duration(seconds: 15));

      if (res.statusCode != 200) {
        throw ApiException('Server membalas kode ${res.statusCode}.');
      }
      final data = AirQualityResponse.fromJson(
          jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>);
      if (data.forecast.isEmpty) {
        throw const ApiException('Data prediksi masih kosong.');
      }
      return data;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Server terlalu lama merespons.');
    } on SocketException {
      throw const ApiException('Periksa koneksi internet Anda.');
    } on http.ClientException {
      throw const ApiException('Tidak bisa terhubung ke server.');
    } catch (_) {
      // Format JSON/URL tidak sesuai.
      throw const ApiException('Data atau alamat server tidak valid.');
    }
  }

  Future<AirQualityResponse> _fromAsset() async {
    try {
      final raw = await rootBundle.loadString('assets/forecast.json');
      final data = AirQualityResponse.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
      if (data.forecast.isEmpty) {
        throw const ApiException('Data prediksi masih kosong.');
      }
      return data;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Data prediksi tidak dapat dibaca.');
    }
  }
}
