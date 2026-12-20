import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:langit_jakarta/main.dart';
import 'package:langit_jakarta/widgets.dart';

void main() {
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
}
