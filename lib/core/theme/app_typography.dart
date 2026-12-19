import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

abstract final class AppTypography {
  static const String latinFontFamily = 'Manrope';
  static const String urduFontFamily = 'NotoNastaliqUrdu';

  static String fontFamilyForLocale(Locale locale) {
    return locale.languageCode == 'ur' ? urduFontFamily : latinFontFamily;
  }

  /// Builds the Material 3 [TextTheme] with minimum 16sp body text.
  ///
  /// Adjusts line height for Urdu Nastaliq script so ascenders and descenders
  /// never clip while maintaining balanced rhythm in Latin Manrope.
  static TextTheme buildTextTheme({
    required Locale locale,
    required AppColorTokens colors,
  }) {
    final isUrdu = locale.languageCode == 'ur';
    final fontFamily = fontFamilyForLocale(locale);
    final headingHeight = isUrdu ? 1.75 : 1.25;
    final bodyHeight = isUrdu ? 1.85 : 1.5;
    final labelHeight = isUrdu ? 1.7 : 1.3;

    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: headingHeight,
        color: colors.textPrimary,
      ),
      displayMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: headingHeight,
        color: colors.textPrimary,
      ),
      displaySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: headingHeight,
        color: colors.textPrimary,
      ),
      headlineLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: headingHeight,
        color: colors.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: headingHeight,
        color: colors.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: headingHeight,
        color: colors.textPrimary,
      ),
      titleLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: headingHeight,
        color: colors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: headingHeight,
        color: colors.textPrimary,
      ),
      titleSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: labelHeight,
        color: colors.textPrimary,
      ),
      // Minimum 16sp across all body text styles (AGENTS.md Rule 6).
      bodyLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w400,
        height: bodyHeight,
        color: colors.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: bodyHeight,
        color: colors.textPrimary,
      ),
      bodySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: bodyHeight,
        color: colors.textMuted,
      ),
      labelLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: labelHeight,
        color: colors.textPrimary,
      ),
      labelMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: labelHeight,
        color: colors.textPrimary,
      ),
      labelSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: labelHeight,
        color: colors.textMuted,
      ),
    );
  }
}
