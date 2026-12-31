import 'package:material_ui/material_ui.dart';

// The same in both themes
const lime = Color(0xFFC6E04F);
const ink = Color(0xFF231A15);
const refuse = Color(0xFFB23C17);
const camera = Color(0xFF2E2A27);

const _light = ColorScheme.light(
  primary: lime,
  onPrimary: ink,
  surface: Colors.white,
  onSurface: ink,
  onSurfaceVariant: Color(0xFF6A605A), // Quieter text
  surfaceContainer: Color(0xFFF5F5F1), // Quiet boxes
  outline: Color(0xFF8F867F), // Edges of fields
  outlineVariant: Color(0xFFE6E5DF), // Lines between rows
  error: refuse,
);
const _dark = ColorScheme.dark(
  primary: lime,
  onPrimary: ink,
  surface: Color(0xFF1B1613),
  onSurface: Color(0xFFF4F2EE),
  onSurfaceVariant: Color(0xFFABA49D),
  surfaceContainer: Color(0xFF27211D),
  outline: Color(0xFF857C75),
  outlineVariant: Color(0xFF3A332E),
  error: Color(0xFFF08A66),
);

extension ThemeShortcuts on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
}

ThemeData appTheme(Brightness brightness) {
  final colors = brightness == Brightness.dark ? _dark : _light;
  TextStyle style(double size, FontWeight weight, {double height = 1.4, double spacing = 0}) =>
      TextStyle(
        fontFamily: 'Onest',
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: spacing,
        color: colors.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color, width: width),
  );

  return ThemeData(
    brightness: brightness,
    colorScheme: colors,
    scaffoldBackgroundColor: colors.surface,
    fontFamily: 'Onest',
    splashFactory: NoSplash.splashFactory,
    textTheme: TextTheme(
      displayLarge: style(56, FontWeight.w700, height: 1.15, spacing: -1.1),
      displayMedium: style(40, FontWeight.w700, height: 1.2, spacing: -0.8),
      headlineLarge: style(28, FontWeight.w700, height: 1.2, spacing: -0.5),
      headlineSmall: style(24, FontWeight.w700, height: 1.2),
      titleLarge: style(20, FontWeight.w600, height: 1.3),
      titleMedium: style(17, FontWeight.w600, height: 1.25),
      bodyLarge: style(17, FontWeight.w500),
      bodyMedium: style(17, FontWeight.w500),
      bodySmall: style(15, FontWeight.w500),
      labelLarge: style(17, FontWeight.w600, height: 1.2),
      labelSmall: style(13, FontWeight.w500, height: 1.2),
    ),
    dividerTheme: DividerThemeData(color: colors.outlineVariant, space: 1, thickness: 1),
    iconTheme: IconThemeData(color: colors.onSurface, size: 24),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: colors.onSurfaceVariant),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: colors.onSurface,
      selectionColor: lime.withValues(alpha: 0.5),
      selectionHandleColor: colors.onSurface,
    ),
    inputDecorationTheme: InputDecorationTheme(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      enabledBorder: border(colors.outline, 1),
      focusedBorder: border(colors.onSurface, 2),
      errorBorder: border(colors.error, 1),
      focusedErrorBorder: border(colors.error, 2),
      errorStyle: style(15, FontWeight.w600).copyWith(color: colors.error),
      helperStyle: style(15, FontWeight.w500).copyWith(color: colors.onSurfaceVariant),
      errorMaxLines: 3,
      helperMaxLines: 3,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colors.onSurface,
      contentTextStyle: style(16, FontWeight.w600).copyWith(color: colors.surface),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
