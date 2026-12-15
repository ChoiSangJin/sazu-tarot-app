import 'package:flutter/material.dart';

const background = Color(0xFF0F111A);
const surface = Color(0xFF1A1D2E);
const gold = Color(0xFFD4AF37);
const purple = Color(0xFF7C5CFC);
const foreground = Color(0xFFF4F4F6);
const muted = Color(0xFF9CA3AF);
const border = Color(0xFF2A2E42);

ThemeData appTheme() {
  final theme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: 'Pretendard',
    colorScheme: const ColorScheme.dark(
      primary: gold, onPrimary: background, secondary: purple,
      surface: surface, onSurface: foreground, onSurfaceVariant: muted,
      outline: border, outlineVariant: border,
      secondaryContainer: Color(0xFF2B2350), onSecondaryContainer: foreground,
    ),
    scaffoldBackgroundColor: background,
    appBarTheme: const AppBarTheme(backgroundColor: background),
    cardTheme: const CardThemeData(color: surface, margin: EdgeInsets.zero),
    navigationBarTheme: const NavigationBarThemeData(backgroundColor: surface),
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
