import 'package:flutter/material.dart';

import 'api_service.dart';
import 'models.dart';
import 'widgets.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _api = ApiService();
  AirQualityResponse? _data;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final data = await _api.fetchForecast();
      if (mounted) setState(() => _data = data);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (_data == null) {
        setState(() => _error = e.message);
      } else {
        // Refresh gagal: data lama tetap tampil.
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal memperbarui. ${e.message}')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: SafeArea(child: _body()));
  }

  Widget _body() {
    final data = _data;
    if (data == null) {
      return _error == null
          ? const LoadingView()
          : ErrorView(message: _error!, onRetry: _load);
    }
    const heading = TextStyle(fontSize: 17, fontWeight: FontWeight.bold);
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          Text(data.city,
              style:
                  const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          Text('Diperbarui ${updatedLabel(data.updatedAt)}'),
          const SizedBox(height: 16),
          HeroCard(data.forecast.first),
          const SizedBox(height: 8),
          const Text(
              'Hanya PM2.5 yang diprediksi model AI. Suhu dan kondisi cuaca '
              'adalah pengamatan terakhir, bukan prediksi.',
              style: TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 20),
          const Text('Tren PM2.5, 7 hari', style: heading),
          const SizedBox(height: 8),
          TrendChart(data.forecast),
          const SizedBox(height: 20),
          const Text('Rincian harian', style: heading),
          const SizedBox(height: 8),
          for (final day in data.forecast) DayTile(day),
        ],
      ),
    );
  }
}
