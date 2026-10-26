import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const CuacaKitaApp());
}

class CuacaKitaApp extends StatefulWidget {
  const CuacaKitaApp({super.key});

  @override
  State<CuacaKitaApp> createState() => _CuacaKitaAppState();
}

class _CuacaKitaAppState extends State<CuacaKitaApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CuacaKita',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2878E5),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7FC),
        cardColor: Colors.white,
        fontFamily: 'Roboto',
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF69B7FF),
          brightness: Brightness.dark,
          surface: const Color(0xFF1B2638),
        ),
        scaffoldBackgroundColor: const Color(0xFF101827),
        cardColor: const Color(0xFF1B2638),
        fontFamily: 'Roboto',
      ),
      home: HomeScreen(
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}
