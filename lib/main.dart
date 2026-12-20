import 'package:flutter/material.dart';

import 'ui/kategori/kategori_screen.dart';

void main() {
  runApp(const NusaKuisApp());
}

/// Aplikasi NusaKuis: kuis pengetahuan kampus Universitas Nusa Putra.
class NusaKuisApp extends StatelessWidget {
  const NusaKuisApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xFF0E7C5A),
          brightness: Brightness.light,
        ).copyWith(
          primary: const Color(0xFF0E7C5A),
          surface: Colors.white,
          surfaceContainerHighest: const Color(0xFFE2EBE6),
          outlineVariant: const Color(0xFFD3DFD8),
        );

    return MaterialApp(
      title: 'NusaKuis',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: const Color(0xFFF2F7F4),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
      home: const KategoriScreen(),
    );
  }
}
