import 'package:flutter/material.dart';

ThemeData buildAppTheme() {
  const accent = Color(0xFFD7FF2F);
  const surface = Color(0xFF171717);
  const panel = Color(0xFF232323);
  const text = Color(0xFFF4F4F4);

  final base = ThemeData.dark(useMaterial3: true);

  return base.copyWith(
    scaffoldBackgroundColor: surface,
    colorScheme: base.colorScheme.copyWith(
      primary: accent,
      secondary: accent,
      surface: surface,
    ),
    textTheme: base.textTheme.apply(
      bodyColor: text,
      displayColor: text,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: surface,
      elevation: 0,
      centerTitle: true,
      foregroundColor: text,
    ),
    cardTheme: const CardThemeData(
      color: panel,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
  );
}
