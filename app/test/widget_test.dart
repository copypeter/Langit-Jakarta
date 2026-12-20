import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:langit_jakarta/main.dart';
import 'package:langit_jakarta/widgets.dart';

void main() {
  // Cache asset dibawa antar tes; bersihkan supaya tiap tes mulai dari nol.
  setUp(() {
    rootBundle.evict('assets/forecast.json');
    rootBundle.evict('assets/demo.json');
  });

  testWidgets('tiga tab menampilkan data dari assets/forecast.json',
      (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const LangitJakartaApp());
    await tester.pumpAndSettle();

    // Hari Ini
    expect(find.text('Jakarta'), findsOneWidget);
    expect(find.text('Prediksi Kualitas Udara (PM2.5)'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('belum terbukti lebih akurat'), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.textContaining('belum terbukti lebih akurat'), findsOneWidget);
    expect(find.text('Kelembapan'), findsOneWidget);

    // 7 Hari: 7 baris harian, buka detail lalu kembali
    await tester.tap(find.text('7 Hari'));
    await tester.pumpAndSettle();
    expect(find.text('Prediksi 7 Hari'), findsOneWidget);
    expect(find.text('Tren 7 Hari'), findsOneWidget);
    await tester.tap(find.byType(DayTile).first);
    await tester.pumpAndSettle();
    expect(find.text('Prediksi harian · Jakarta'), findsOneWidget);
    expect(find.text('Saran'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Prediksi 7 Hari'), findsOneWidget);

    // Tentang
    await tester.tap(find.text('Tentang'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Evaluasi model'), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Evaluasi model'), findsOneWidget);
  });

  testWidgets('Mode Demo: mundur 1 hari mengubah data di tab utama',
      (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const LangitJakartaApp());
    await tester.pumpAndSettle();
    expect(find.textContaining('Prediksi untuk Jumat, 23 Oktober 2026'),
        findsOneWidget);

    await tester.tap(find.text('Tentang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mode Demo'));
    await tester.pumpAndSettle();
    expect(find.text('Prediksi vs Aktual'), findsOneWidget);

    await tester.tap(find.text('Mundur 1 hari'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hari Ini'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Mode Demo · data sampai 21 Okt'),
        findsOneWidget);
    expect(find.textContaining('Prediksi untuk Kamis, 22 Oktober 2026'),
        findsOneWidget);

    await tester.tap(find.text('Kembali ke terbaru'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Mode Demo · data sampai'), findsNothing);
    expect(find.textContaining('Prediksi untuk Jumat, 23 Oktober 2026'),
        findsOneWidget);
  });
}
