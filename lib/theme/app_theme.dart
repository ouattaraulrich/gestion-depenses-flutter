import 'package:flutter/material.dart';

/// Palette « Émeraude & nuit ».
class AppColors {
  // Bleu nuit : en-têtes, cartes héros, texte principal en clair.
  static const night = Color(0xFF0F1B2D);
  static const nightSoft = Color(0xFF1B2E4A);
  static const nightMuted = Color(0xFF8A9BB4);

  // Émeraude : actions et progression.
  static const emerald = Color(0xFF10B981);
  static const emeraldDeep = Color(0xFF059669);
  static const emeraldLight = Color(0xFF34D399);

  // Accents sémantiques.
  static const coral = Color(0xFFF25F5C);
  static const amber = Color(0xFFF5A524);

  /// Dégradé des blocs « héros » (en-tête d'accueil, cartes de synthèse).
  static const heroGradient = LinearGradient(
    colors: [night, nightSoft],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Chiffres à chasse fixe pour aligner les montants.
  static const tabular = [FontFeature.tabularFigures()];
}

/// Thèmes clair et sombre de l'application.
class AppTheme {
  static const double radius = 20;

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final background = isDark ? const Color(0xFF0A121E) : const Color(0xFFF4F6F8);
    final surface = isDark ? const Color(0xFF121D2E) : Colors.white;
    final surfaceHigh = isDark ? const Color(0xFF1A2840) : const Color(0xFFEDF0F4);
    final onSurface = isDark ? const Color(0xFFEFF3F8) : AppColors.night;
    final onSurfaceVariant = isDark ? AppColors.nightMuted : const Color(0xFF5E6E84);
    final outlineVariant = isDark ? const Color(0xFF22324A) : const Color(0xFFE3E8EE);
    final primary = isDark ? AppColors.emeraldLight : AppColors.emeraldDeep;
    final onPrimary = isDark ? AppColors.night : Colors.white;

    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      brightness: brightness,
    ).copyWith(
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: AppColors.emerald.withValues(alpha: isDark ? 0.20 : 0.12),
      onPrimaryContainer: isDark ? AppColors.emeraldLight : AppColors.emeraldDeep,
      secondary: AppColors.night,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.emerald.withValues(alpha: isDark ? 0.20 : 0.12),
      onSecondaryContainer: isDark ? AppColors.emeraldLight : AppColors.emeraldDeep,
      tertiary: AppColors.coral,
      error: AppColors.coral,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: onSurfaceVariant,
      surfaceContainerLowest: surface,
      surfaceContainerLow: surface,
      surfaceContainer: surfaceHigh,
      surfaceContainerHigh: surfaceHigh,
      surfaceContainerHighest: surfaceHigh,
      outline: onSurfaceVariant,
      outlineVariant: outlineVariant,
      inverseSurface: isDark ? const Color(0xFFEFF3F8) : AppColors.night,
      onInverseSurface: isDark ? AppColors.night : Colors.white,
    );

    final base = ThemeData(useMaterial3: true, brightness: brightness, colorScheme: scheme);

    final textTheme = base.textTheme
        .copyWith(
          displaySmall: base.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1),
          headlineLarge: base.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.8),
          headlineMedium: base.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.6),
          headlineSmall: base.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.4),
          titleLarge: base.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.3),
          titleMedium: base.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          titleSmall: base.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          labelLarge: base.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        )
        .apply(bodyColor: onSurface, displayColor: onSurface);

    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      scaffoldBackgroundColor: background,
      cardColor: surface,
      canvasColor: background,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 20,
        titleTextStyle: TextStyle(
          color: onSurface,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
        ),
        toolbarHeight: 64,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: border(outlineVariant),
        enabledBorder: border(outlineVariant),
        focusedBorder: border(primary, 1.8),
        errorBorder: border(AppColors.coral),
        focusedErrorBorder: border(AppColors.coral, 1.8),
        hintStyle: TextStyle(color: onSurfaceVariant),
        labelStyle: TextStyle(color: onSurfaceVariant),
        prefixIconColor: onSurfaceVariant,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.2),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: onSurface),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.emerald,
        foregroundColor: AppColors.night,
        elevation: 4,
        shape: const CircleBorder(),
      ),
      bottomAppBarTheme: BottomAppBarThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 72,
        padding: EdgeInsets.zero,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? (isDark ? AppColors.emeraldLight : AppColors.night) : surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? (isDark ? AppColors.night : Colors.white) : onSurface,
          ),
          side: WidgetStatePropertyAll(BorderSide(color: outlineVariant)),
          textStyle: const WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.w700)),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : null,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColors.emerald : null,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColors.emerald : null,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: TextStyle(color: onSurface, fontSize: 22, fontWeight: FontWeight.w800),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.night,
        contentTextStyle: const TextStyle(color: Colors.white),
        actionTextColor: AppColors.emeraldLight,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: DividerThemeData(color: outlineVariant, thickness: 1, space: 1),
      listTileTheme: ListTileThemeData(iconColor: onSurfaceVariant),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: primary),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: AppColors.night,
        headerForegroundColor: Colors.white,
      ),
    );
  }
}
