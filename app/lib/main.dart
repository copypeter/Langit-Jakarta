import 'package:flutter/material.dart';

import 'home_page.dart';

void main() => runApp(const LangitJakartaApp());

class LangitJakartaApp extends StatelessWidget {
  const LangitJakartaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Langit Jakarta',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF12232E),
        scaffoldBackgroundColor: const Color(0xFFF3F6F8),
      ),
      home: const HomePage(),
    );
  }
}
