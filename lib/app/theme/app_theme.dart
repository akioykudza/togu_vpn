import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'colors.dart';
import 'design_tokens.dart';

enum AppBrightness { dark, light, system }

enum UiDensity { compact, standard, cozy }

extension UiDensityX on UiDensity {
  double get multiplier => switch (this) {
        UiDensity.compact => 0.86,
        UiDensity.standard => 1.0,
        UiDensity.cozy => 1.14,
      };
}

class AppTheme {
  static ThemeData buildDark(AccentSwatch accent) {
    final base = ThemeData.dark(useMaterial3: true);

    final textTheme = GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: AppColors.textBase,
      displayColor: AppColors.textHi,
    );

    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgBase,
      colorScheme: ColorScheme.dark(
        primary: accent.color,
        onPrimary: _readableOn(accent.color),
        secondary: accent.color,
        surface: AppColors.bgPanel,
        onSurface: AppColors.textHi,
        error: AppColors.danger,
      ),
      textTheme: textTheme.copyWith(
        displayLarge: textTheme.displayLarge?.copyWith(
          color: AppColors.textHi,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        headlineLarge: textTheme.headlineLarge?.copyWith(
          color: AppColors.textHi,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        headlineMedium: textTheme.headlineMedium?.copyWith(
          color: AppColors.textHi,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(
          color: AppColors.textHi,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: textTheme.bodyLarge?.copyWith(color: AppColors.textBase),
        bodyMedium: textTheme.bodyMedium?.copyWith(color: AppColors.textBase),
        labelSmall: textTheme.labelSmall?.copyWith(
          color: AppColors.textLow,
          letterSpacing: 1.6,
        ),
      ),
      iconTheme: const IconThemeData(color: AppColors.textBase),
      dividerColor: AppColors.border,
      cardColor: AppColors.bgPanel,
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.bgPanelHi,
          borderRadius: BorderRadius.circular(DT.r8),
          border: Border.all(color: AppColors.border),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: AppColors.textHi),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(accent.color.withOpacity(0.55)),
        trackColor: const WidgetStatePropertyAll(AppColors.border),
        radius: const Radius.circular(DT.r999),
        thickness: const WidgetStatePropertyAll(6),
        thumbVisibility: const WidgetStatePropertyAll(true),
        crossAxisMargin: 4,
      ),
      splashFactory: NoSplash.splashFactory,
    );
  }

  static ThemeData buildLight(AccentSwatch accent) {
    final base = ThemeData.light(useMaterial3: true);

    final textTheme = GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: AppLightColors.textBase,
      displayColor: AppLightColors.textHi,
    );

    return base.copyWith(
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppLightColors.bgBase,
      colorScheme: ColorScheme.light(
        primary: accent.color,
        onPrimary: _readableOn(accent.color),
        secondary: accent.color,
        surface: AppLightColors.bgPanel,
        onSurface: AppLightColors.textHi,
        error: AppColors.danger,
      ),
      textTheme: textTheme,
      iconTheme: const IconThemeData(color: AppLightColors.textBase),
      dividerColor: AppLightColors.border,
      cardColor: AppLightColors.bgPanel,
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(accent.color.withOpacity(0.45)),
        trackColor: const WidgetStatePropertyAll(AppLightColors.border),
        radius: const Radius.circular(DT.r999),
        thickness: const WidgetStatePropertyAll(6),
        thumbVisibility: const WidgetStatePropertyAll(true),
        crossAxisMargin: 4,
      ),
      splashFactory: NoSplash.splashFactory,
    );
  }

  static Color _readableOn(Color c) {
    final l = c.computeLuminance();
    return l > 0.5 ? const Color(0xFF0A1218) : const Color(0xFFFFFFFF);
  }
}
