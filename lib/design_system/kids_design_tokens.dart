import 'package:flutter/material.dart';

import 'brand_tokens.dart';

final class KidsDesignTokens {
  const KidsDesignTokens._();

  static const Color canvas = BrandTokens.background;
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSoft = Color(0xFFFFF1E5);
  static const Color ink = BrandTokens.outline;
  static const Color inkMuted = Color(0xFF786D78);
  static const Color primary = BrandTokens.primary;
  static const Color primaryDark = Color(0xFF4D8FA8);
  static const Color secondary = BrandTokens.secondary;
  static const Color accent = BrandTokens.accent;
  static const Color success = Color(0xFF77B978);
  static const Color outline = Color(0xFFE8DDE2);

  static const double minTouchTarget = 64;
  static const double radiusSmall = 18;
  static const double radiusMedium = 24;
  static const double radiusLarge = 32;
  static const double spaceSmall = 8;
  static const double spaceMedium = 16;
  static const double spaceLarge = 24;
  static const double spaceXLarge = 32;
  static const double iconSize = 30;
}

final class KidsDesignTheme {
  const KidsDesignTheme._();

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: KidsDesignTokens.primary,
      brightness: Brightness.light,
      surface: KidsDesignTokens.surface,
    ).copyWith(
      primary: KidsDesignTokens.primary,
      onPrimary: Colors.white,
      secondary: KidsDesignTokens.secondary,
      onSecondary: Colors.white,
      surface: KidsDesignTokens.surface,
      onSurface: KidsDesignTokens.ink,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: KidsDesignTokens.canvas,
      fontFamily: 'sans',
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: KidsDesignTokens.ink),
        titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: KidsDesignTokens.ink),
        titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: KidsDesignTokens.ink),
        bodyLarge: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: KidsDesignTokens.ink),
        bodyMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: KidsDesignTokens.inkMuted),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: KidsDesignTokens.canvas,
        foregroundColor: KidsDesignTokens.ink,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: KidsDesignTokens.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KidsDesignTokens.radiusMedium),
          side: const BorderSide(color: KidsDesignTokens.outline),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(KidsDesignTokens.minTouchTarget, KidsDesignTokens.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KidsDesignTokens.radiusMedium)),
          elevation: 0,
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(KidsDesignTokens.minTouchTarget, KidsDesignTokens.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KidsDesignTokens.radiusMedium)),
          side: const BorderSide(color: KidsDesignTokens.outline, width: 2),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(KidsDesignTokens.minTouchTarget, KidsDesignTokens.minTouchTarget),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KidsDesignTokens.radiusMedium)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KidsDesignTokens.radiusMedium)),
        side: const BorderSide(color: KidsDesignTokens.outline),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }
}
