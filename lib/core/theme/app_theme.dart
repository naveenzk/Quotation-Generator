import 'package:flutter/material.dart';

/// Brightness-aware color palette.
///
/// Light — "Soft Blue": near-white slate canvas, white cards, blue accent.
/// Dark — "Deep Slate": deep navy canvas, slate cards, indigo accent.
/// Look up the active palette with [AppColors.of].
class AppColors {
  const AppColors({
    required this.primary,
    required this.primaryHover,
    required this.onPrimary,
    required this.success,
    required this.danger,
    required this.background,
    required this.card,
    required this.surface,
    required this.border,
    required this.text,
    required this.textSecondary,
    required this.grandTotal,
  });

  final Color primary;
  final Color primaryHover;
  final Color onPrimary;
  final Color success;
  final Color danger;
  final Color background;

  /// Cards, dialogs, top bar, inputs.
  final Color card;

  /// Table headers, input fill on tinted panels, hover fills.
  final Color surface;
  final Color border;
  final Color text;
  final Color textSecondary;

  /// Emphasis color for the grand-total amount (red in light, indigo in dark
  /// — matches the reference design).
  final Color grandTotal;

  static const light = AppColors(
    primary: Color(0xFF2563EB),
    primaryHover: Color(0xFF1D4ED8),
    onPrimary: Colors.white,
    success: Color(0xFF16A34A),
    danger: Color(0xFFDC2626),
    background: Color(0xFFEEF2F7),
    card: Color(0xFFFFFFFF),
    surface: Color(0xFFF1F5F9),
    border: Color(0xFFE2E8F0),
    text: Color(0xFF0F172A),
    textSecondary: Color(0xFF64748B),
    grandTotal: Color(0xFFDC2626),
  );

  static const dark = AppColors(
    primary: Color(0xFF6366F1),
    primaryHover: Color(0xFF4F46E5),
    onPrimary: Colors.white,
    success: Color(0xFF4ADE80),
    danger: Color(0xFFF87171),
    background: Color(0xFF0B1220),
    card: Color(0xFF141D2F),
    surface: Color(0xFF1D2940),
    border: Color(0xFF2A3752),
    text: Color(0xFFE6EAF2),
    textSecondary: Color(0xFF93A0B8),
    grandTotal: Color(0xFF8B8DF7),
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// Application theme — modern desktop look matching the FurniPro reference:
/// soft slate canvas, bordered white/slate cards, blue/indigo accent,
/// Inter typography, light and dark variants.
abstract final class AppTheme {
  static const String fontFamily = 'Inter';

  static const double radius = 12;
  static const double radiusSmall = 7;

  static TextStyle _ts(double size, FontWeight weight, Color color) =>
      TextStyle(
          fontFamily: fontFamily,
          fontSize: size,
          fontWeight: weight,
          color: color);

  static ThemeData light() => _build(AppColors.light, Brightness.light);
  static ThemeData dark() => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors c, Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: c.primary,
      brightness: brightness,
      surface: c.card,
    ).copyWith(
      primary: c.primary,
      secondary: c.primary,
      error: c.danger,
      onSurface: c.text,
      surfaceContainerLowest: c.card,
      surfaceContainerLow: c.card,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surface,
      outline: c.border,
      outlineVariant: c.border,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: c.background,
      visualDensity: VisualDensity.compact,
      splashFactory: NoSplash.splashFactory,
    );

    TextStyle ts(double size, FontWeight weight, [Color? color]) =>
        _ts(size, weight, color ?? c.text);

    return base.copyWith(
      // Sizes are hardcoded (rather than base.textTheme.apply(fontSizeFactor))
      // because ThemeData.textTheme only carries color at this point — Flutter
      // merges in locale-dependent geometry later, so every fontSize here
      // would be null and TextStyle.apply() asserts on that.
      textTheme: TextTheme(
        displayLarge: ts(52, FontWeight.w400),
        displayMedium: ts(41, FontWeight.w400),
        displaySmall: ts(33, FontWeight.w400),
        headlineLarge: ts(29, FontWeight.w600),
        headlineMedium: ts(26, FontWeight.w600),
        headlineSmall: ts(22, FontWeight.w600),
        titleLarge: ts(18, FontWeight.w700),
        titleMedium: ts(14, FontWeight.w600),
        titleSmall: ts(13, FontWeight.w500),
        bodyLarge: ts(15, FontWeight.w400),
        bodyMedium: ts(13, FontWeight.w400),
        bodySmall: ts(11.5, FontWeight.w400, c.textSecondary),
        labelLarge: ts(13, FontWeight.w500),
        labelMedium: ts(11.5, FontWeight.w500),
        labelSmall: ts(10.5, FontWeight.w500, c.textSecondary),
      ),
      iconTheme: IconThemeData(color: c.textSecondary),
      appBarTheme: AppBarTheme(
        backgroundColor: c.card,
        foregroundColor: c.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 52,
        titleTextStyle: ts(15, FontWeight.w600),
      ),
      cardTheme: CardThemeData(
        color: c.card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: c.border),
        ),
        margin: EdgeInsets.zero,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        elevation: 12,
        shadowColor: const Color(0x330F172A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: c.border),
        ),
        titleTextStyle: ts(16, FontWeight.w700),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          disabledBackgroundColor: c.primary.withValues(alpha: 0.4),
          disabledForegroundColor: c.onPrimary.withValues(alpha: 0.7),
          textStyle: ts(13, FontWeight.w600, c.onPrimary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSmall),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        ).copyWith(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return c.primary.withValues(alpha: 0.4);
            }
            return states.contains(WidgetState.hovered)
                ? c.primaryHover
                : c.primary;
          }),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.text,
          backgroundColor: c.card,
          textStyle: ts(13, FontWeight.w500),
          side: BorderSide(color: c.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSmall),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.hovered) ? c.surface : null),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.primary,
          textStyle: ts(13, FontWeight.w600, c.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSmall),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.card,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        hintStyle: ts(13, FontWeight.w400, c.textSecondary),
        labelStyle: ts(13, FontWeight.w400, c.textSecondary),
        helperStyle: ts(11, FontWeight.w400, c.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          borderSide: BorderSide(color: c.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          borderSide: BorderSide(color: c.danger),
        ),
        hoverColor: c.surface.withValues(alpha: 0.5),
      ),
      dividerTheme: DividerThemeData(color: c.border, thickness: 1),
      checkboxTheme: CheckboxThemeData(
        side: BorderSide(color: c.border, width: 1.4),
        fillColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? c.primary
                : Colors.transparent),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.text,
        contentTextStyle: ts(13, FontWeight.w500, c.background),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
        ),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStateProperty.all(c.surface),
        headingTextStyle: ts(12, FontWeight.w600),
        dataTextStyle: ts(12.5, FontWeight.w400),
        dataRowMinHeight: 42,
        dataRowMaxHeight: 48,
        headingRowHeight: 38,
        horizontalMargin: 16,
        columnSpacing: 24,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surface,
        selectedColor: c.primary.withValues(alpha: 0.15),
        side: BorderSide(color: c.border),
        labelStyle: ts(12, FontWeight.w500),
        secondaryLabelStyle: ts(12, FontWeight.w600, c.primary),
        checkmarkColor: c.primary,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        textStyle: ts(11.5, FontWeight.w400, c.background),
        decoration: BoxDecoration(
          color: c.text.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(8),
        ),
        waitDuration: const Duration(milliseconds: 350),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.card,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shadowColor: const Color(0x1F0F172A),
        textStyle: ts(13, FontWeight.w400),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          side: BorderSide(color: c.border),
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(
            brightness == Brightness.dark
                ? const Color(0xFF334665)
                : const Color(0xFFCBD5E1)),
        radius: const Radius.circular(8),
        thickness: WidgetStateProperty.all(8),
      ),
    );
  }
}
