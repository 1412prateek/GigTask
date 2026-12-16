import 'package:flutter/material.dart';

/// Semantic status colors not directly covered by Material 3 [ColorScheme].
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
  });

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;

  static const light = AppSemanticColors(
    success: Color(0xFF15803D),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFDCFCE7),
    onSuccessContainer: Color(0xFF14532D),
    warning: Color(0xFFA24000),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFFDBCC),
    onWarningContainer: Color(0xFF571F00),
  );

  static const dark = AppSemanticColors(
    success: Color(0xFF4ADE80),
    onSuccess: Color(0xFF052E16),
    successContainer: Color(0xFF14532D),
    onSuccessContainer: Color(0xFFDCFCE7),
    warning: Color(0xFFFFB695),
    onWarning: Color(0xFF571F00),
    warningContainer: Color(0xFFA44100),
    onWarningContainer: Color(0xFFFFD2BE),
  );

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
    );
  }

  @override
  AppSemanticColors lerp(
    covariant ThemeExtension<AppSemanticColors>? other,
    double t,
  ) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
    );
  }
}

/// Material 3 light and dark themes following the GigTask design tokens.
abstract final class AppTheme {
  static const Color _primaryLight = Color(0xFF3525CD);
  static const Color _primaryContainerLight = Color(0xFF4F46E5);

  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: _primaryLight,
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: _primaryContainerLight,
    onPrimaryContainer: Color(0xFFFFFFFF),
    secondary: Color(0xFF58579B),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFE2DFFF),
    onSecondaryContainer: Color(0xFF1D00A5),
    tertiary: Color(0xFF7E3000),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFFDBCC),
    onTertiaryContainer: Color(0xFF571F00),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    surface: Color(0xFFFCF8FF),
    onSurface: Color(0xFF1B1B24),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF5F2FF),
    surfaceContainer: Color(0xFFF0ECF9),
    surfaceContainerHigh: Color(0xFFEAE6F4),
    surfaceContainerHighest: Color(0xFFE4E1EE),
    onSurfaceVariant: Color(0xFF464555),
    outline: Color(0xFF777587),
    outlineVariant: Color(0xFFC7C4D8),
    inverseSurface: Color(0xFF302F39),
    onInverseSurface: Color(0xFFF3EFFC),
    inversePrimary: Color(0xFFC3C0FF),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
  );

  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFC3C0FF),
    onPrimary: Color(0xFF1D00A5),
    primaryContainer: Color(0xFF4F46E5),
    onPrimaryContainer: Color(0xFFDAD7FF),
    secondary: Color(0xFFC3C0FF),
    onSecondary: Color(0xFF2A276A),
    secondaryContainer: Color(0xFF413F82),
    onSecondaryContainer: Color(0xFFE2DFFF),
    tertiary: Color(0xFFFFB695),
    onTertiary: Color(0xFF571F00),
    tertiaryContainer: Color(0xFFA44100),
    onTertiaryContainer: Color(0xFFFFD2BE),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF13121B),
    onSurface: Color(0xFFE4E1EE),
    surfaceContainerLowest: Color(0xFF0E0D16),
    surfaceContainerLow: Color(0xFF1B1B24),
    surfaceContainer: Color(0xFF1F1F28),
    surfaceContainerHigh: Color(0xFF2A2933),
    surfaceContainerHighest: Color(0xFF35343E),
    onSurfaceVariant: Color(0xFFC7C4D8),
    outline: Color(0xFF918FA1),
    outlineVariant: Color(0xFF464555),
    inverseSurface: Color(0xFFE4E1EE),
    onInverseSurface: Color(0xFF302F39),
    inversePrimary: Color(0xFF4D44E3),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
  );

  static ThemeData get light => _buildTheme(
    colorScheme: _lightColorScheme,
    semanticColors: AppSemanticColors.light,
  );

  static ThemeData get dark => _buildTheme(
    colorScheme: _darkColorScheme,
    semanticColors: AppSemanticColors.dark,
  );

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required AppSemanticColors semanticColors,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      extensions: [semanticColors],
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surfaceContainerLowest,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(double.infinity, 48),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

