import 'package:flutter/material.dart';

const background = Color(0xFFFAF7F1);
const surface = Color(0xFFFFFCF7);
const gold = Color(0xFF795315);
const purple = Color(0xFF644997);
const foreground = Color(0xFF241A31);
const muted = Color(0xFF66596E);
const lavender = Color(0xFFEBE1F5);
const border = Color(0xFFDDD2E5);

ThemeData appTheme() {
  final theme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: 'Pretendard',
    colorScheme: const ColorScheme.light(
      primary: purple, onPrimary: Colors.white, secondary: gold,
      surface: surface, onSurface: foreground, onSurfaceVariant: muted,
      outline: border, outlineVariant: border,
      secondaryContainer: lavender, onSecondaryContainer: foreground,
    ),
    scaffoldBackgroundColor: background,
    appBarTheme: const AppBarTheme(backgroundColor: background),
    cardTheme: const CardThemeData(
      color: surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: border),
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(backgroundColor: surface, indicatorColor: lavender),
    dividerColor: border,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: border),
      ),
    ),
  );
  return theme.copyWith(
    textTheme: theme.textTheme.copyWith(
      bodyLarge: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
      bodyMedium: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
      bodySmall: theme.textTheme.bodySmall?.copyWith(height: 1.6),
    ),
  );
}
