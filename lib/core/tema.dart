import 'package:flutter/material.dart';

import '../theme.dart';

class ExploraTema {
  ExploraTema._();

  static ThemeData claro() => _montar(
        brilho: Brightness.light,
        fundo: const Color(0xFFF4F6FA),
        superficie: Colors.white,
      );

  static ThemeData escuro() => _montar(
        brilho: Brightness.dark,
        fundo: const Color(0xFF0E1311),
        superficie: const Color(0xFF1A201D),
      );

  static ThemeData _montar({
    required Brightness brilho,
    required Color fundo,
    required Color superficie,
  }) {
    final esquema = ColorScheme.fromSeed(
      seedColor: kGreen,
      brightness: brilho,
    ).copyWith(primary: kGreen, onPrimary: Colors.white, surface: superficie);

    final forma = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));

    return ThemeData(
      useMaterial3: true,
      brightness: brilho,
      colorScheme: esquema,
      scaffoldBackgroundColor: fundo,
      appBarTheme: AppBarTheme(
        backgroundColor: superficie,
        foregroundColor: esquema.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: esquema.onSurface,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: superficie,
        indicatorColor: kGreenLight,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((estados) {
          final ativo = estados.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: ativo ? FontWeight.w800 : FontWeight.w500,
            color: ativo ? kGreen : kMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((estados) {
          final ativo = estados.contains(WidgetState.selected);
          return IconThemeData(color: ativo ? kGreen : kMuted);
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: kGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 46),
          shape: forma,
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: kGreen,
          side: const BorderSide(color: kGreen),
          minimumSize: const Size(0, 46),
          shape: forma,
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
