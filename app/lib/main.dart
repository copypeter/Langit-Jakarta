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
        colorSchemeSeed: const Color(0xFF1976D2),
        scaffoldBackgroundColor: const Color(0xFFF1F6FB),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: Colors.transparent,
        ),
      ),
      home: const HomePage(),
    );
  }
}
