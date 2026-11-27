import 'package:flutter/material.dart';

/// Brand colours, the same as the app icon, the splash
/// (`android/app/src/main/res/values/colors.xml`) and nrbedin.github.io.
abstract final class BrandColors {
  /// Primary teal.
  static const teal = Color(0xFF1F4E5F);

  /// Dark teal background of the splash.
  static const dark = Color(0xFF0E2830);

  /// Coral accent.
  static const coral = Color(0xFFFF8A65);
}

/// Material 3 themes built from the brand teal. Coral is the tertiary
/// colour. Errors keep Material's red, so a declined payment never looks
/// like an accent.
abstract final class BrandTheme {
  /// Light theme: the primary is the brand teal itself.
  static ThemeData light() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: BrandColors.teal)
            .copyWith(primary: BrandColors.teal, tertiary: BrandColors.coral),
      );

  /// Dark theme: tones of the brand teal, with the coral accent.
  static ThemeData dark() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: BrandColors.teal,
          brightness: Brightness.dark,
        ).copyWith(tertiary: BrandColors.coral),
      );
}
