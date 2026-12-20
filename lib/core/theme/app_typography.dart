import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

abstract final class AppTypography {
  static const String latinFontFamily = 'Manrope';
  static const String urduFontFamily = 'NotoNastaliqUrdu';

  static String fontFamilyForLocale(Locale locale) {
    return locale.languageCode == 'ur' ? urduFontFamily : latinFontFamily;
  }

  static bool isUrduLocale(Locale locale) => locale.languageCode == 'ur';

  /// Helper for uppercase small-caps labels (disabled for Urdu script).
  static String formatEyebrow(BuildContext context, String text) {
    final locale = Localizations.maybeLocaleOf(context);
    if (locale != null && isUrduLocale(locale)) {
      return text;
    }
    return text.toUpperCase();
  }

  /// Builds the Material 3 [TextTheme] with minimum 16sp body text.
  ///
  /// Adjusts line height for Urdu Nastaliq script so ascenders and descenders
  /// never clip while maintaining balanced rhythm in Latin Manrope.
  static TextTheme buildTextTheme({
    required Locale locale,
    required AppColorTokens colors,
  }) {
    final isUrdu = isUrduLocale(locale);
    final fontFamily = fontFamilyForLocale(locale);
    final headingHeight = isUrdu ? 1.85 : 1.16;
    final displayHeight = isUrdu ? 1.85 : 1.1;
    final bodyHeight = isUrdu ? 1.9 : 1.5;
    final labelHeight = isUrdu ? 1.75 : 1.3;
    final displayLargeSpacing = isUrdu ? 0.0 : -1.0;
    final displayMediumSpacing = isUrdu ? 0.0 : -0.8;
    final headlineSpacing = isUrdu ? 0.0 : -0.4;
    final titleSpacing = isUrdu ? 0.0 : -0.2;
    final eyebrowSpacing = isUrdu ? 0.0 : 0.8;

    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 44,
        fontWeight: FontWeight.w800,
        letterSpacing: displayLargeSpacing,
        height: displayHeight,
        color: colors.textPrimary,
      ),
      displayMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 36,
        fontWeight: FontWeight.w800,
        letterSpacing: displayMediumSpacing,
        height: displayHeight,
        color: colors.textPrimary,
      ),
      displaySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w800,
        letterSpacing: headlineSpacing,
        height: headingHeight,
        color: colors.textPrimary,
      ),
      headlineLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w800,
        letterSpacing: headlineSpacing,
        height: headingHeight,
        color: colors.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 24,
        fontWeight: FontWeight.w800,
        letterSpacing: headlineSpacing,
        height: headingHeight,
        color: colors.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: titleSpacing,
        height: headingHeight,
        color: colors.textPrimary,
      ),
      titleLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: titleSpacing,
        height: headingHeight,
        color: colors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: titleSpacing,
        height: headingHeight,
        color: colors.textPrimary,
      ),
      titleSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w700,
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
        fontWeight: FontWeight.w700,
        height: labelHeight,
        color: colors.textPrimary,
      ),
      labelMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: eyebrowSpacing,
        height: labelHeight,
        color: colors.textPrimary,
      ),
      labelSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: eyebrowSpacing,
        height: labelHeight,
        color: colors.textMuted,
      ),
    );
  }
}
