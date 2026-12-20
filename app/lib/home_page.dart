import 'package:flutter/material.dart';

import 'api_service.dart';
import 'demo_models.dart';
import 'models.dart';
import 'screens/about_screen.dart';
import 'screens/demo_screen.dart';
import 'screens/forecast_screen.dart';
import 'screens/today_screen.dart';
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
  int _tab = 0;
  DemoData? _demo;
  int? _demoIndex; // null = data utama (terbaru)

  @override
  void initState() {
    super.initState();
    _load();
    DemoData.load().then((d) {
      if (mounted) setState(() => _demo = d);
    });
  }

  /// Data yang ditampilkan: data utama, atau snapshot tanggal pilihan Mode Demo.
  AirQualityResponse? get _shown {
    final d = _demo, i = _demoIndex;
    if (d != null && i != null && i < d.snapshots.length - 1) {
      return d.snapshots[i];
    }
    return _data;
  }

  bool get _inPast => _shown != null && !identical(_shown, _data);

  void _openDemo() {
    final d = _demo;
    if (d == null) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => DemoScreen(
        demo: d,
        initialIndex: _demoIndex ?? d.snapshots.length - 1,
        onChanged: (i) => setState(() => _demoIndex = i),
      ),
    ));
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

  Widget _body() {
    if (_tab == 2) {
      return AboutScreen(_data, onOpenDemo: _demo == null ? null : _openDemo);
    }
    final data = _shown;
    if (data == null) {
      return _error == null
          ? const LoadingView()
          : ErrorView(message: _error!, onRetry: _load);
    }
    final screen = RefreshIndicator(
      onRefresh: _load,
      child: _tab == 0 ? TodayScreen(data) : ForecastScreen(data),
    );
    if (!_inPast) return screen;
    return Column(children: [
      Container(
        width: double.infinity,
        color: const Color(0xFFFFF3C4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(children: [
          const Icon(Icons.science_outlined, size: 18),
          const SizedBox(width: 8),
          Expanded(
              child: Text('Mode Demo · data sampai ${dayMonth(data.updatedAt)}',
                  style: const TextStyle(fontWeight: FontWeight.w700))),
          TextButton(
              onPressed: () => setState(() => _demoIndex = null),
              child: const Text('Kembali ke terbaru')),
        ]),
      ),
      Expanded(child: screen),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _body()),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Hari Ini'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: '7 Hari'),
          NavigationDestination(
              icon: Icon(Icons.info_outline),
              selectedIcon: Icon(Icons.info),
              label: 'Tentang'),
        ],
      ),
    );
  }
}
