import 'package:flutter/material.dart';

/// Centralized Neo-Brutalist color tokens for GeoCam (Light Editorial theme).
abstract final class NeoColors {
  // Light palette — crisp paper white & ink black
  static const Color lightBackground = Color(0xFFF7F7F4);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFEFECE4);
  static const Color lightText = Color(0xFF111111);
  static const Color lightTextSecondary = Color(0xFF52525B);
  static const Color lightBorder = Color(0xFF111111);

  // Dark palette (retained for ThemeData compatibility; app runs in light mode)
  static const Color darkBackground = Color(0xFF141416);
  static const Color darkSurface = Color(0xFF1E1E22);
  static const Color darkSurfaceAlt = Color(0xFF28282E);
  static const Color darkText = Color(0xFFF4F1EA);
  static const Color darkTextSecondary = Color(0xFFA1A1AA);
  static const Color darkBorder = Color(0xFFEAE6DC);

  // Editorial multi-color accents (professional, non-flashy)
  static const Color electricYellow = Color(0xFFF6D96B); // Warm editorial gold
  static const Color warmBanner = Color(0xFFFDF4C8);
  static const Color cobaltBlue = Color(0xFF2563EB);
  static const Color indigoPurple = Color(0xFF7C3AED);
  static const Color success = Color(0xFF16A34A);
  static const Color error = Color(0xFFDC2626);
  static const Color warning = Color(0xFFD97706);
  static const Color neutralGrey = Color(0xFF71717A);
  static const Color black = Color(0xFF111111);
  static const Color white = Color(0xFFFFFFFF);
}

/// ThemeExtension carrying Neo-Brutalist tokens for light and dark modes.
class NeoThemeData extends ThemeExtension<NeoThemeData> {
  const NeoThemeData({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.shadowColor,
    required this.accent,
    required this.secondaryAccent,
    required this.success,
    required this.error,
    required this.warning,
    required this.borderWidth,
    required this.shadowOffset,
  });

  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color shadowColor;
  final Color accent;
  final Color secondaryAccent;
  final Color success;
  final Color error;
  final Color warning;
  final double borderWidth;
  final Offset shadowOffset;

  static const NeoThemeData light = NeoThemeData(
    brightness: Brightness.light,
    background: NeoColors.lightBackground,
    surface: NeoColors.lightSurface,
    surfaceAlt: NeoColors.lightSurfaceAlt,
    textPrimary: NeoColors.lightText,
    textSecondary: NeoColors.lightTextSecondary,
    border: NeoColors.lightBorder,
    shadowColor: NeoColors.lightBorder,
    accent: NeoColors.electricYellow,
    secondaryAccent: NeoColors.cobaltBlue,
    success: NeoColors.success,
    error: NeoColors.error,
    warning: NeoColors.warning,
    borderWidth: 2.0,
    shadowOffset: Offset(3, 3),
  );

  static const NeoThemeData dark = NeoThemeData(
    brightness: Brightness.dark,
    background: NeoColors.darkBackground,
    surface: NeoColors.darkSurface,
    surfaceAlt: NeoColors.darkSurfaceAlt,
    textPrimary: NeoColors.darkText,
    textSecondary: NeoColors.darkTextSecondary,
    border: NeoColors.darkBorder,
    shadowColor: Color(0xFF000000),
    accent: NeoColors.electricYellow,
    secondaryAccent: NeoColors.cobaltBlue,
    success: NeoColors.success,
    error: NeoColors.error,
    warning: NeoColors.warning,
    borderWidth: 2.0,
    shadowOffset: Offset(3, 3),
  );

  BoxDecoration boxDecoration({
    Color? color,
    Color? borderColor,
    double? borderWidth,
    Offset? shadowOffset,
    bool withShadow = true,
  }) {
    final effectiveOffset = shadowOffset ?? this.shadowOffset;
    return BoxDecoration(
      color: color ?? surface,
      border: Border.all(
        color: borderColor ?? border,
        width: borderWidth ?? this.borderWidth,
      ),
      boxShadow: withShadow
          ? [
              BoxShadow(
                color: shadowColor,
                offset: effectiveOffset,
                blurRadius: 0,
                spreadRadius: 0,
              ),
            ]
          : null,
    );
  }

  @override
  NeoThemeData copyWith({
    Brightness? brightness,
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? shadowColor,
    Color? accent,
    Color? secondaryAccent,
    Color? success,
    Color? error,
    Color? warning,
    double? borderWidth,
    Offset? shadowOffset,
  }) {
    return NeoThemeData(
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      shadowColor: shadowColor ?? this.shadowColor,
      accent: accent ?? this.accent,
      secondaryAccent: secondaryAccent ?? this.secondaryAccent,
      success: success ?? this.success,
      error: error ?? this.error,
      warning: warning ?? this.warning,
      borderWidth: borderWidth ?? this.borderWidth,
      shadowOffset: shadowOffset ?? this.shadowOffset,
    );
  }

  @override
  NeoThemeData lerp(ThemeExtension<NeoThemeData>? other, double t) {
    if (other is! NeoThemeData) return this;
    return NeoThemeData(
      brightness: t < 0.5 ? brightness : other.brightness,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      secondaryAccent: Color.lerp(secondaryAccent, other.secondaryAccent, t)!,
      success: Color.lerp(success, other.success, t)!,
      error: Color.lerp(error, other.error, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      borderWidth: borderWidth + (other.borderWidth - borderWidth) * t,
      shadowOffset: Offset.lerp(shadowOffset, other.shadowOffset, t)!,
    );
  }
}

extension NeoThemeContext on BuildContext {
  NeoThemeData get neo =>
      Theme.of(this).extension<NeoThemeData>() ?? NeoThemeData.light;
}

/// Centralized typography helpers for Neo-Brutalist hierarchy.
abstract final class NeoTypography {
  static TextStyle display(Color color, {double size = 28}) => TextStyle(
    color: color,
    fontSize: size,
    fontWeight: FontWeight.w900,
    letterSpacing: -0.5,
    height: 1.05,
  );

  static TextStyle title(Color color, {double size = 18}) => TextStyle(
    color: color,
    fontSize: size,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.4,
    height: 1.15,
  );

  static TextStyle label(Color color, {double size = 11}) => TextStyle(
    color: color,
    fontSize: size,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.1,
    height: 1.1,
  );

  static TextStyle body(Color color, {double size = 14}) => TextStyle(
    color: color,
    fontSize: size,
    fontWeight: FontWeight.w500,
    height: 1.35,
  );

  static TextStyle mono(Color color, {double size = 12, FontWeight? weight}) =>
      TextStyle(
        color: color,
        fontFamily: 'monospace',
        fontSize: size,
        fontWeight: weight ?? FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
        letterSpacing: 0.2,
        height: 1.25,
      );
}

/// Builds light and dark Material ThemeData backed by [NeoThemeData].
abstract final class NeoTheme {
  static ThemeData light() => _build(NeoThemeData.light);
  static ThemeData dark() => _build(NeoThemeData.dark);

  static ThemeData _build(NeoThemeData neo) {
    final isDark = neo.brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: neo.brightness,
      primary: neo.accent,
      onPrimary: NeoColors.black,
      secondary: neo.secondaryAccent,
      onSecondary: NeoColors.white,
      error: neo.error,
      onError: NeoColors.white,
      surface: neo.surface,
      onSurface: neo.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: neo.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: neo.background,
      extensions: [neo],
      appBarTheme: AppBarTheme(
        backgroundColor: neo.background,
        foregroundColor: neo.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: NeoTypography.title(neo.textPrimary, size: 18),
        shape: Border(
          bottom: BorderSide(color: neo.border, width: neo.borderWidth),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? NeoColors.electricYellow : NeoColors.black,
        contentTextStyle: NeoTypography.label(
          isDark ? NeoColors.black : NeoColors.white,
          size: 12,
        ),
        shape: Border.all(color: neo.border, width: 2),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: neo.surface,
        shape: Border.all(color: neo.border, width: neo.borderWidth),
        titleTextStyle: NeoTypography.title(neo.textPrimary),
      ),
    );
  }
}
