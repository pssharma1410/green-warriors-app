import 'package:flutter/material.dart';

abstract final class AppTextStyles {
  static TextTheme textTheme(ColorScheme colorScheme) {
    return TextTheme(
      displaySmall: TextStyle(
        color: colorScheme.onSurface,
        fontSize: 28,
        height: 1.05,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: TextStyle(
        color: colorScheme.onSurface,
        fontSize: 24,
        height: 1.12,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: TextStyle(
        color: colorScheme.onSurface,
        fontSize: 21,
        height: 1.14,
        fontWeight: FontWeight.w800,
      ),
      titleLarge: TextStyle(
        color: colorScheme.onSurface,
        fontSize: 18,
        height: 1.2,
        fontWeight: FontWeight.w800,
      ),
      titleMedium: TextStyle(
        color: colorScheme.onSurface,
        fontSize: 15,
        height: 1.25,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: TextStyle(
        color: colorScheme.onSurface,
        fontSize: 13,
        height: 1.25,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: TextStyle(
        color: colorScheme.onSurface,
        fontSize: 15,
        height: 1.35,
      ),
      bodyMedium: TextStyle(
        color: colorScheme.onSurface,
        fontSize: 13,
        height: 1.35,
      ),
      bodySmall: TextStyle(
        color: colorScheme.onSurface,
        fontSize: 12,
        height: 1.3,
      ),
      labelLarge: TextStyle(
        color: colorScheme.onSurface,
        fontSize: 13,
        height: 1.15,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: TextStyle(
        color: colorScheme.onSurface,
        fontSize: 12,
        height: 1.12,
        fontWeight: FontWeight.w700,
      ),
      labelSmall: TextStyle(
        color: colorScheme.onSurface,
        fontSize: 11,
        height: 1.1,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
