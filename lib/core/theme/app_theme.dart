import 'package:flutter/material.dart';

/// Application theme — professional desktop look:
/// white background, light grey cards, brown accent, rounded corners.
abstract final class AppTheme {
  static const Color accent = Color(0xFF795548); // brown
  static const Color accentDark = Color(0xFF5D4037);
  static const Color gold = Color(0xFFF5A800); // brand gold (from logo)
  static const Color background = Color(0xFFFFFFFF);
  static const Color surfaceGrey = Color(0xFFF5F5F7);
  static const Color cardGrey = Color(0xFFFAFAFC);
  static const Color border = Color(0xFFE4E4E9);
  static const Color textPrimary = Color(0xFF1E1E24);
  static const Color textSecondary = Color(0xFF6B6B76);

  static const double radius = 10;
  static const double radiusSmall = 8;

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: Brightness.light,
      surface: background,
    ).copyWith(
      primary: accent,
      secondary: gold,
      surfaceContainerLowest: background,
      surfaceContainerLow: cardGrey,
      surfaceContainer: surfaceGrey,
      outlineVariant: border,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      visualDensity: VisualDensity.compact,
      splashFactory: NoSplash.splashFactory,
    );

    final radiusShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );

    return base.copyWith(
      // Hardcoded (rather than base.textTheme.apply(fontSizeFactor: ...)) because
      // ThemeData.textTheme only carries color at this point — Flutter merges in
      // locale-dependent font sizes later, so every size here would be null and
      // TextStyle.apply() asserts on that when fontSizeFactor != 1.0.
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontSize: 52, color: textPrimary),
        displayMedium: TextStyle(fontSize: 41, color: textPrimary),
        displaySmall: TextStyle(fontSize: 33, color: textPrimary),
        headlineLarge: TextStyle(fontSize: 29, color: textPrimary),
        headlineMedium: TextStyle(fontSize: 26, color: textPrimary),
        headlineSmall: TextStyle(fontSize: 22, color: textPrimary),
        titleLarge:
            TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: textPrimary),
        titleMedium:
            TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textPrimary),
        titleSmall:
            TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: textPrimary),
        bodyLarge: TextStyle(fontSize: 15, color: textPrimary),
        bodyMedium: TextStyle(fontSize: 13, color: textPrimary),
        bodySmall: TextStyle(fontSize: 11, color: textPrimary),
        labelLarge:
            TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: textPrimary),
        labelMedium:
            TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: textPrimary),
        labelSmall:
            TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: textPrimary),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 48,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardGrey,
        elevation: 0,
        shape: radiusShape.copyWith(
          side: const BorderSide(color: border),
        ),
        margin: EdgeInsets.zero,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(
              fontSize: 13, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSmall),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accent,
          textStyle: const TextStyle(
              fontSize: 13, fontWeight: FontWeight.w600),
          side: const BorderSide(color: border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSmall),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          textStyle: const TextStyle(
              fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceGrey,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        hintStyle: const TextStyle(fontSize: 13, color: textSecondary),
        labelStyle: const TextStyle(fontSize: 13, color: textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          borderSide: const BorderSide(color: accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          borderSide: BorderSide(color: base.colorScheme.error),
        ),
      ),
      dividerTheme: const DividerThemeData(color: border, thickness: 1),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surfaceGrey,
        selectedIconTheme: const IconThemeData(color: accent, size: 20),
        selectedLabelTextStyle: const TextStyle(
          color: accent,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
        unselectedIconTheme: const IconThemeData(color: textSecondary, size: 20),
        unselectedLabelTextStyle:
            const TextStyle(color: textSecondary, fontSize: 12.5),
        indicatorColor: accent.withValues(alpha: 0.12),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        contentTextStyle: const TextStyle(fontSize: 13, color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
        ),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStateProperty.all(surfaceGrey),
        headingTextStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          color: textPrimary,
          fontSize: 12,
        ),
        dataTextStyle: const TextStyle(color: textPrimary, fontSize: 12),
        dataRowMinHeight: 40,
        dataRowMaxHeight: 44,
        headingRowHeight: 36,
        horizontalMargin: 14,
        columnSpacing: 20,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceGrey,
        side: const BorderSide(color: border),
        labelStyle: const TextStyle(fontSize: 12, color: textPrimary),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        textStyle: const TextStyle(fontSize: 11.5, color: Colors.white),
        decoration: BoxDecoration(
          color: textPrimary.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }
}
