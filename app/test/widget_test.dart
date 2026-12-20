import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:langit_jakarta/main.dart';

void main() {
  testWidgets('menampilkan data prediksi dari assets/forecast.json',
      (tester) async {
    await tester.pumpWidget(const LangitJakartaApp());
    await tester.pumpAndSettle();

    expect(find.text('Jakarta'), findsOneWidget);
    expect(find.text('Tren PM2.5, 7 hari'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Rincian harian'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Rincian harian'), findsOneWidget);
  });
}
