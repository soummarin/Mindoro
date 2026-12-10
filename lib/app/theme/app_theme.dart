import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mindoro/app/theme/mindoro_colors.dart';
import 'package:mindoro/features/profile/data/models/app_theme_mode.dart';

ThemeData buildAppTheme(AppThemeMode mode, {bool useGoogleFonts = true}) {
  return switch (mode) {
    AppThemeMode.dark => _buildDarkTheme(useGoogleFonts: useGoogleFonts),
    AppThemeMode.light => _buildLightTheme(useGoogleFonts: useGoogleFonts),
    AppThemeMode.girly => _buildNeonTheme(useGoogleFonts: useGoogleFonts),
  };
}

// ── Dark Theme ──────────────────────────────────────────────────────────────

ThemeData _buildDarkTheme({bool useGoogleFonts = true}) {
  final textTheme = _buildTextTheme(Brightness.dark, useGoogleFonts: useGoogleFonts);
  final scheme = ColorScheme.dark(
    surface: MindoroColors.navy,
    onSurface: MindoroColors.textPrimary,
    primary: MindoroColors.indigo,
    onPrimary: MindoroColors.navy,
    primaryContainer: MindoroColors.navyCard,
    onPrimaryContainer: MindoroColors.indigo,
    secondary: MindoroColors.purple,
    onSecondary: Colors.white,
    secondaryContainer: MindoroColors.navySurface,
    onSecondaryContainer: MindoroColors.purpleLight,
    surfaceContainerHighest: MindoroColors.navyCard,
    outline: MindoroColors.borderDark,
    outlineVariant: MindoroColors.borderDark,
    error: MindoroColors.error,
    onError: Colors.white,
    shadow: Colors.black,
  );
  return _applyCommon(scheme, textTheme, Brightness.dark, useGoogleFonts: useGoogleFonts);
}

// ── Light Theme ─────────────────────────────────────────────────────────────

ThemeData _buildLightTheme({bool useGoogleFonts = true}) {
  final textTheme = _buildTextTheme(Brightness.light, useGoogleFonts: useGoogleFonts);
  final scheme = ColorScheme.light(
    surface: MindoroColors.lightBg,
    onSurface: MindoroColors.textPrimaryLight,
    primary: MindoroColors.indigoMuted,
    onPrimary: Colors.white,
    primaryContainer: MindoroColors.lightCard,
    onPrimaryContainer: MindoroColors.indigoMuted,
    secondary: MindoroColors.purple,
    onSecondary: Colors.white,
    secondaryContainer: const Color(0xFFEDE9FE),
    onSecondaryContainer: MindoroColors.purpleDark,
    surfaceContainerHighest: MindoroColors.lightCard,
    outline: MindoroColors.borderLight,
    outlineVariant: MindoroColors.borderLight,
    error: MindoroColors.errorDark,
    onError: Colors.white,
    shadow: const Color(0x1A000000),
  );
  return _applyCommon(scheme, textTheme, Brightness.light, useGoogleFonts: useGoogleFonts);
}

// ── Neon Purple Theme (ex-girly) ────────────────────────────────────────────

ThemeData _buildNeonTheme({bool useGoogleFonts = true}) {
  final textTheme = _buildTextTheme(Brightness.dark, useGoogleFonts: useGoogleFonts);
  final scheme = ColorScheme.dark(
    surface: MindoroColors.neonBg,
    onSurface: MindoroColors.textPrimary,
    primary: MindoroColors.purple,
    onPrimary: Colors.white,
    primaryContainer: MindoroColors.neonCard,
    onPrimaryContainer: MindoroColors.purpleLight,
    secondary: MindoroColors.indigo,
    onSecondary: MindoroColors.navy,
    secondaryContainer: MindoroColors.neonSurface,
    onSecondaryContainer: MindoroColors.indigoLight,
    surfaceContainerHighest: MindoroColors.neonCard,
    outline: const Color(0xFF2D2560),
    outlineVariant: const Color(0xFF2D2560),
    error: MindoroColors.error,
    onError: Colors.white,
    shadow: Colors.black,
  );
  return _applyCommon(scheme, textTheme, Brightness.dark, useGoogleFonts: useGoogleFonts);
}

// ── Common ──────────────────────────────────────────────────────────────────

ThemeData _applyCommon(
  ColorScheme scheme,
  TextTheme textTheme,
  Brightness brightness, {
  bool useGoogleFonts = true,
}) {
  final isDark = brightness == Brightness.dark;
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: useGoogleFonts ? GoogleFonts.inter().fontFamily : 'Inter',
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    textTheme: textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    ),
    appBarTheme: AppBarTheme(
      centerTitle: true,
      scrolledUnderElevation: 0,
      elevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: scheme.onSurface,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: isDark
          ? scheme.surface.withValues(alpha: 0.85)
          : scheme.surface.withValues(alpha: 0.92),
      elevation: 0,
      indicatorColor: scheme.primary.withValues(alpha: 0.15),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final isSelected = states.contains(WidgetState.selected);
        return textTheme.labelSmall?.copyWith(
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? scheme.primary : scheme.onSurface.withValues(alpha: 0.5),
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final isSelected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: isSelected ? scheme.primary : scheme.onSurface.withValues(alpha: 0.5),
          size: 24,
        );
      }),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        side: BorderSide(color: scheme.outline),
        textStyle: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        textStyle: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.outline.withValues(alpha: 0.3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.outline.withValues(alpha: 0.3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.error),
      ),
      labelStyle: textTheme.bodyMedium?.copyWith(
        color: scheme.onSurface.withValues(alpha: 0.5),
      ),
      hintStyle: textTheme.bodyMedium?.copyWith(
        color: scheme.onSurface.withValues(alpha: 0.35),
      ),
      prefixIconColor: scheme.onSurface.withValues(alpha: 0.4),
      suffixIconColor: scheme.onSurface.withValues(alpha: 0.4),
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerHighest,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outline.withValues(alpha: 0.3),
      thickness: 1,
      space: 1,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: isDark ? MindoroColors.navySurface : scheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      showDragHandle: true,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 4,
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: scheme.primary,
      inactiveTrackColor: scheme.outline.withValues(alpha: 0.2),
      thumbColor: scheme.primary,
      overlayColor: scheme.primary.withValues(alpha: 0.12),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return scheme.primary;
        return Colors.transparent;
      }),
      checkColor: WidgetStateProperty.all(scheme.onPrimary),
      side: BorderSide(color: scheme.outline, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}

// ── Typography ──────────────────────────────────────────────────────────────

TextTheme _buildTextTheme(Brightness brightness, {bool useGoogleFonts = true}) {
  final base = useGoogleFonts
      ? GoogleFonts.interTextTheme()
      : ThemeData(brightness: brightness).textTheme.apply(fontFamily: 'Inter');
  return base.copyWith(
    displayLarge: base.displayLarge?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -1.5,
    ),
    displayMedium: base.displayMedium?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -1.0,
    ),
    displaySmall: base.displaySmall?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
    ),
    headlineLarge: base.headlineLarge?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
    ),
    headlineMedium: base.headlineMedium?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    ),
    headlineSmall: base.headlineSmall?.copyWith(
      fontWeight: FontWeight.w700,
    ),
    titleLarge: base.titleLarge?.copyWith(
      fontWeight: FontWeight.w700,
    ),
    titleMedium: base.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
    ),
    titleSmall: base.titleSmall?.copyWith(
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: base.bodyLarge?.copyWith(
      fontWeight: FontWeight.w400,
      height: 1.6,
    ),
    bodyMedium: base.bodyMedium?.copyWith(
      fontWeight: FontWeight.w400,
      height: 1.5,
    ),
    bodySmall: base.bodySmall?.copyWith(
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),
    labelLarge: base.labelLarge?.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
    ),
    labelSmall: base.labelSmall?.copyWith(
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
    ),
  );
}
