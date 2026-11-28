import 'package:flutter/material.dart';

/// Brand colours, the same as the app icon and the splash
/// (`android/app/src/main/res/values/colors.xml`).
abstract final class BrandColors {
  /// Petrol: app bar, buttons, icon background.
  static const petrol = Color(0xFF0B4F5C);

  /// Lighter petrol, the start of the gradients.
  static const petrolLight = Color(0xFF13707F);

  /// Deep petrol: splash background, terminal display, end of the gradients.
  static const deep = Color(0xFF062A30);

  /// Lime accent: the mark on dark backgrounds, success and approved
  /// payments.
  static const lime = Color(0xFFC6F432);

  /// Lime dark enough for text on a light background.
  static const limeDeep = Color(0xFF4D7C0F);

  /// Mist: text on dark backgrounds, light scaffold.
  static const mist = Color(0xFFEAF2EE);

  /// Gradient of the hero cards (amount, receipt header).
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [petrolLight, petrol, deep],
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
    success: BrandColors.limeDeep,
    onSuccess: Colors.white,
    container: Color(0xFFECFCCB),
    onContainer: Color(0xFF365314),
  );

  static const _dark = SuccessColors(
    success: BrandColors.lime,
    onSuccess: BrandColors.deep,
    container: Color(0xFF2F4A0B),
    onContainer: Color(0xFFECFCCB),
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

/// Material 3 themes in the brand colours: petrol for structure and
/// actions, lime for the terminal and success (and for actions in the dark
/// theme). Errors keep Material's red.
abstract final class BrandTheme {
  /// Corner radius of fields and buttons.
  static const radius = 16.0;

  /// Corner radius of cards.
  static const cardRadius = 20.0;

  /// Light theme.
  static ThemeData light() {
    final colors = ColorScheme.fromSeed(seedColor: BrandColors.petrol).copyWith(
      primary: BrandColors.petrol,
      onPrimary: Colors.white,
      secondary: BrandColors.limeDeep,
      secondaryContainer: const Color(0xFFECFCCB),
      onSecondaryContainer: const Color(0xFF365314),
      tertiary: BrandColors.lime,
      surface: Colors.white,
    );
    return _build(
      colors,
      scaffold: const Color(0xFFF2F7F4),
      appBar: BrandColors.petrol,
      success: SuccessColors._light,
    );
  }

  /// Dark theme.
  static ThemeData dark() {
    final colors = ColorScheme.fromSeed(
      seedColor: BrandColors.petrol,
      brightness: Brightness.dark,
    ).copyWith(
      primary: BrandColors.lime,
      onPrimary: BrandColors.deep,
      secondary: BrandColors.lime,
      secondaryContainer: const Color(0xFF2F4A0B),
      onSecondaryContainer: const Color(0xFFECFCCB),
      tertiary: BrandColors.lime,
      surface: const Color(0xFF0B3A44),
      surfaceContainerHighest: const Color(0xFF124954),
    );
    return _build(
      colors,
      scaffold: BrandColors.deep,
      appBar: BrandColors.deep,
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
