import 'dart:ui';

/// Raw brand palette from AGENTS.md.
///
/// Only `app_tokens.dart` may reference these colors. All UI widgets must read
/// colors exclusively through `BuildContext.colors` (`AppColorTokens`).
abstract final class AppPalette {
  // Core brand colors (Synthesized Design System)
  static const Color fieldGreen = Color(0xFF1F5E3B);
  static const Color fieldGreenDeep = Color(0xFF1F3D2B);
  static const Color fieldGreenDarker = Color(0xFF12261B);
  static const Color fieldGreenLight = Color(0xFF3E8E4E);
  static const Color sageMint = Color(0xFFDCEFE2);
  static const Color sageChart = Color(0xFF6BBE8E);
  static const Color harvestOchre = Color(0xFFE0A22E);
  static const Color paper = Color(0xFFF3F5F2);
  static const Color bone = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF101815);
  static const Color clayGray = Color(0xFF6B6F66);
  static const Color sprout = Color(0xFF3E8E4E);
  static const Color rust = Color(0xFFB4532A);
  static const Color irrigationBlue = Color(0xFF2F6F8F);
  static const Color heroMutedLight = Color(0xFFD4E4DA);
  static const Color photoScrim = Color(0xB3101815);

  // Dark hero tonal stops
  static const Color darkHeroStart = Color(0xFF163223);
  static const Color darkHeroEnd = Color(0xFF0A140F);
  static const Color darkAdminHeroStart = Color(0xFF10251A);
  static const Color darkAdminHeroEnd = Color(0xFF0A100C);

  // Light theme supporting tokens (soft warm-sage neutral canvas)
  static const Color lightSurfaceSubtle = Color(0xFFE9EEEA);
  static const Color lightSkeletonHighlight = Color(0xFFF5F7F5);
  static const Color lightBorder = Color(0xFFDCE3DD);
  static const Color lightBorderSubtle = Color(0xFFE6ECE7);
  static const Color lightPrimaryContainer = Color(0xFFDCEFE2);
  static const Color lightDisabledBg = Color(0xFFE4E9E5);
  static const Color lightDisabledFg = Color(0xFF8C948E);

  static const Color sproutContainerLight = Color(0xFFDCEFE2);
  static const Color sproutBorderLight = Color(0xFFB2DFC0);

  static const Color rustContainerLight = Color(0xFFF9ECE6);
  static const Color rustBorderLight = Color(0xFFE6C0AF);

  static const Color irrigationContainerLight = Color(0xFFE5F0F5);
  static const Color irrigationBorderLight = Color(0xFFB7D3E2);

  static const Color ochreOnContainerLight = Color(0xFF7A5309);
  static const Color ochreContainerLight = Color(0xFFFCF3DF);
  static const Color ochreBorderLight = Color(0xFFE7C885);

  static const Color errorLight = Color(0xFFB4342A);
  static const Color errorContainerLight = Color(0xFFFBEAE8);
  static const Color errorBorderLight = Color(0xFFE6B5B0);

  // Dark theme tokens (bg #0E1712, surface #16231B, capsule #0A100C)
  static const Color darkBackground = Color(0xFF0E1712);
  static const Color darkSurface = Color(0xFF16231B);
  static const Color darkSurfaceSubtle = Color(0xFF1E2F24);
  static const Color darkSkeletonHighlight = Color(0xFF283E30);
  static const Color darkBorder = Color(0xFF283B2E);
  static const Color darkBorderSubtle = Color(0xFF1F3025);
  static const Color darkText = Color(0xFFF3F5F2);
  static const Color darkTextMuted = Color(0xFFA0ABA3);
  static const Color darkDisabledBg = Color(0xFF1B2920);
  static const Color darkDisabledFg = Color(0xFF606E64);
  static const Color darkCapsule = Color(0xFF0A100C);

  static const Color sproutDark = Color(0xFF65C178);
  static const Color sproutContainerDark = Color(0xFF162E1C);
  static const Color sproutBorderDark = Color(0xFF2B5735);

  static const Color rustDark = Color(0xFFE6875E);
  static const Color rustContainerDark = Color(0xFF301E17);
  static const Color rustBorderDark = Color(0xFF5F3727);

  static const Color irrigationDark = Color(0xFF6CB2D6);
  static const Color irrigationContainerDark = Color(0xFF152933);
  static const Color irrigationBorderDark = Color(0xFF284F63);

  static const Color ochreContainerDark = Color(0xFF2E2412);
  static const Color ochreBorderDark = Color(0xFF634C1D);

  static const Color errorDark = Color(0xFFE8786B);
  static const Color errorContainerDark = Color(0xFF331B19);
  static const Color errorBorderDark = Color(0xFF63302B);

  static const Color transparent = Color(0x00000000);
}
