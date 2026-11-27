import 'package:flutter/material.dart';

/// Brand colours, the same as the app icon and the splash
/// (`android/app/src/main/res/values/colors.xml`).
abstract final class BrandColors {
  /// Primary violet: app bar, buttons, icon background.
  static const violet = Color(0xFF5B21B6);

  /// Lighter violet, the start of the gradients.
  static const violetLight = Color(0xFF7C3AED);

  /// Deep violet, the end of the gradients.
  static const violetDeep = Color(0xFF3B0F7A);

  /// Night: splash background and the terminal display.
  static const night = Color(0xFF140B2E);

  /// Mint accent: the terminal, success and approved payments.
  static const mint = Color(0xFF2DD4BF);

  /// Mint dark enough for text on a light background.
  static const mintDeep = Color(0xFF0F766E);

  /// Gradient of the hero cards (amount, receipt header).
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [violetLight, violet, violetDeep],
  );
}

/// Colours of a successful outcome (approved payment), which Material's
/// [ColorScheme] has no slot for.
@immutable
class SuccessColors extends ThemeExtension<SuccessColors> {
  /// Creates the colours.
  const SuccessColors({
    required this.success,
    required this.onSuccess,
    required this.container,
    required this.onContainer,
  });

  /// Icons and text of a success.
  final Color success;

  /// Content on [success].
  final Color onSuccess;

  /// Background of a success badge.
  final Color container;

  /// Content on [container].
  final Color onContainer;

  static const _light = SuccessColors(
    success: BrandColors.mintDeep,
    onSuccess: Colors.white,
    container: Color(0xFFCCFBF1),
    onContainer: Color(0xFF134E4A),
  );

  static const _dark = SuccessColors(
    success: BrandColors.mint,
    onSuccess: Color(0xFF042F2E),
    container: Color(0xFF134E4A),
    onContainer: Color(0xFFCCFBF1),
  );

  /// The colours of the current theme.
  static SuccessColors of(BuildContext context) =>
      Theme.of(context).extension<SuccessColors>() ?? _light;

  @override
  SuccessColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? container,
    Color? onContainer,
  }) =>
      SuccessColors(
        success: success ?? this.success,
        onSuccess: onSuccess ?? this.onSuccess,
        container: container ?? this.container,
        onContainer: onContainer ?? this.onContainer,
      );

  @override
  SuccessColors lerp(SuccessColors? other, double t) {
    if (other == null) return this;
    return SuccessColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      container: Color.lerp(container, other.container, t)!,
      onContainer: Color.lerp(onContainer, other.onContainer, t)!,
    );
  }
}

/// Material 3 themes in the brand colours: violet for structure and
/// actions, mint for the terminal and success. Errors keep Material's red.
abstract final class BrandTheme {
  /// Corner radius of fields and buttons.
  static const radius = 16.0;

  /// Corner radius of cards.
  static const cardRadius = 20.0;

  /// Light theme.
  static ThemeData light() {
    final colors = ColorScheme.fromSeed(seedColor: BrandColors.violet).copyWith(
      primary: BrandColors.violet,
      onPrimary: Colors.white,
      secondary: BrandColors.mintDeep,
      secondaryContainer: const Color(0xFFCCFBF1),
      onSecondaryContainer: const Color(0xFF134E4A),
      tertiary: BrandColors.mint,
      surface: Colors.white,
    );
    return _build(
      colors,
      scaffold: const Color(0xFFF6F4FB),
      appBar: BrandColors.violet,
      success: SuccessColors._light,
    );
  }

  /// Dark theme.
  static ThemeData dark() {
    final colors = ColorScheme.fromSeed(
      seedColor: BrandColors.violet,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFF8B5CF6),
      onPrimary: Colors.white,
      secondary: BrandColors.mint,
      secondaryContainer: const Color(0xFF134E4A),
      onSecondaryContainer: const Color(0xFFCCFBF1),
      tertiary: BrandColors.mint,
      surface: const Color(0xFF1E1440),
      surfaceContainerHighest: const Color(0xFF2A1D52),
    );
    return _build(
      colors,
      scaffold: BrandColors.night,
      appBar: BrandColors.night,
      success: SuccessColors._dark,
    );
  }

  static ThemeData _build(
    ColorScheme colors, {
    required Color scaffold,
    required Color appBar,
    required SuccessColors success,
  }) {
    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    final base = ThemeData(useMaterial3: true, colorScheme: colors);
    final text = base.textTheme;
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: colors.outlineVariant),
    );
    return base.copyWith(
      scaffoldBackgroundColor: scaffold,
      extensions: [success],
      textTheme: text.copyWith(
        displaySmall: text.displaySmall?.copyWith(fontWeight: FontWeight.w700),
        headlineSmall:
            text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: appBar,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
      cardTheme: CardTheme(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.6)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: rounded,
          textStyle: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: rounded,
          side: BorderSide(color: colors.outline),
          textStyle: text.titleMedium,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: rounded),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(shape: rounded),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: colors.outlineVariant),
        backgroundColor: colors.surface,
      ),
      listTileTheme: ListTileThemeData(iconColor: colors.primary),
      dividerTheme: DividerThemeData(
        color: colors.outlineVariant.withValues(alpha: 0.6),
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.secondary,
        linearTrackColor: colors.secondaryContainer,
        linearMinHeight: 6,
      ),
    );
  }
}
