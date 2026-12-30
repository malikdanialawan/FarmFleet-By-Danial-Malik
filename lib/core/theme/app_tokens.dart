import 'dart:ui';

import 'package:farmfleet/core/theme/app_palette.dart';
import 'package:flutter/material.dart';

@immutable
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  const AppColorTokens({
    required this.background,
    required this.surface,
    required this.surfaceSubtle,
    required this.textPrimary,
    required this.textMuted,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.accent,
    required this.onAccent,
    required this.accentContainer,
    required this.onAccentContainer,
    required this.accentBorder,
    required this.border,
    required this.borderSubtle,
    required this.borderFocused,
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.successBorder,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.warningBorder,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.infoBorder,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.errorBorder,
    required this.skeletonBase,
    required this.skeletonHighlight,
    required this.disabledBackground,
    required this.disabledForeground,
    required this.transparent,
    this.heroGradientStart = AppPalette.fieldGreen,
    this.heroGradientEnd = AppPalette.fieldGreenDeep,
    this.adminHeroGradientStart = AppPalette.fieldGreenDeep,
    this.adminHeroGradientEnd = AppPalette.fieldGreenDarker,
    this.heroText = AppPalette.bone,
    this.heroTextMuted = AppPalette.heroMutedLight,
    this.furrowGreen = AppPalette.fieldGreenLight,
    this.furrowOchre = AppPalette.harvestOchre,
    this.photoScrim = AppPalette.photoScrim,
    this.navSelectedPill = AppPalette.ochreContainerLight,
    this.brandGreen = AppPalette.fieldGreen,
    this.onBrandGreen = AppPalette.bone,
    this.chipSelectedBg = AppPalette.fieldGreen,
    this.chipSelectedFg = AppPalette.bone,
  });

  final Color background;
  final Color surface;
  final Color surfaceSubtle;
  final Color textPrimary;
  final Color textMuted;

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;

  final Color accent;
  final Color onAccent;
  final Color accentContainer;
  final Color onAccentContainer;
  final Color accentBorder;

  /// 1px standard border color token.
  final Color border;

  /// 1px subtle divider / inner border color token.
  final Color borderSubtle;

  /// Focused input / active card border color token.
  final Color borderFocused;

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color successBorder;

  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color warningBorder;

  final Color info;
  final Color onInfo;
  final Color infoContainer;
  final Color infoBorder;

  final Color error;
  final Color onError;
  final Color errorContainer;
  final Color errorBorder;

  final Color skeletonBase;
  final Color skeletonHighlight;

  final Color disabledBackground;
  final Color disabledForeground;
  final Color transparent;

  final Color heroGradientStart;
  final Color heroGradientEnd;
  final Color adminHeroGradientStart;
  final Color adminHeroGradientEnd;
  final Color heroText;
  final Color heroTextMuted;
  final Color furrowGreen;
  final Color furrowOchre;
  final Color photoScrim;
  final Color navSelectedPill;
  final Color brandGreen;
  final Color onBrandGreen;
  final Color chipSelectedBg;
  final Color chipSelectedFg;

  static const AppColorTokens light = AppColorTokens(
    background: AppPalette.paper,
    surface: AppPalette.bone,
    surfaceSubtle: AppPalette.lightSurfaceSubtle,
    textPrimary: AppPalette.ink,
    textMuted: AppPalette.clayGray,
    primary: AppPalette.fieldGreen,
    onPrimary: AppPalette.bone,
    primaryContainer: AppPalette.lightPrimaryContainer,
    onPrimaryContainer: AppPalette.fieldGreen,
    accent: AppPalette.harvestOchre,
    onAccent: AppPalette.ink,
    accentContainer: AppPalette.ochreContainerLight,
    onAccentContainer: AppPalette.ochreOnContainerLight,
    accentBorder: AppPalette.ochreBorderLight,
    border: AppPalette.lightBorder,
    borderSubtle: AppPalette.lightBorderSubtle,
    borderFocused: AppPalette.fieldGreen,
    success: AppPalette.sprout,
    onSuccess: AppPalette.bone,
    successContainer: AppPalette.sproutContainerLight,
    successBorder: AppPalette.sproutBorderLight,
    warning: AppPalette.rust,
    onWarning: AppPalette.bone,
    warningContainer: AppPalette.rustContainerLight,
    warningBorder: AppPalette.rustBorderLight,
    info: AppPalette.irrigationBlue,
    onInfo: AppPalette.bone,
    infoContainer: AppPalette.irrigationContainerLight,
    infoBorder: AppPalette.irrigationBorderLight,
    error: AppPalette.errorLight,
    onError: AppPalette.bone,
    errorContainer: AppPalette.errorContainerLight,
    errorBorder: AppPalette.errorBorderLight,
    skeletonBase: AppPalette.lightSurfaceSubtle,
    skeletonHighlight: AppPalette.lightSkeletonHighlight,
    disabledBackground: AppPalette.lightDisabledBg,
    disabledForeground: AppPalette.lightDisabledFg,
    transparent: AppPalette.transparent,
    heroGradientStart: AppPalette.fieldGreen,
    heroGradientEnd: AppPalette.fieldGreenDeep,
    adminHeroGradientStart: AppPalette.fieldGreenDeep,
    adminHeroGradientEnd: AppPalette.fieldGreenDarker,
    heroText: AppPalette.bone,
    heroTextMuted: AppPalette.heroMutedLight,
    furrowGreen: AppPalette.fieldGreenLight,
    furrowOchre: AppPalette.harvestOchre,
    photoScrim: AppPalette.photoScrim,
    navSelectedPill: AppPalette.ochreContainerLight,
    brandGreen: AppPalette.fieldGreen,
    onBrandGreen: AppPalette.bone,
    chipSelectedBg: AppPalette.fieldGreen,
    chipSelectedFg: AppPalette.bone,
  );

  /// Dark theme: bg #0F1A13 with Harvest Ochre (#E0A22E) as the single accent.
  static const AppColorTokens dark = AppColorTokens(
    background: AppPalette.darkBackground,
    surface: AppPalette.darkSurface,
    surfaceSubtle: AppPalette.darkSurfaceSubtle,
    textPrimary: AppPalette.darkText,
    textMuted: AppPalette.darkTextMuted,
    primary: AppPalette.harvestOchre,
    onPrimary: AppPalette.ink,
    primaryContainer: AppPalette.ochreContainerDark,
    onPrimaryContainer: AppPalette.harvestOchre,
    accent: AppPalette.harvestOchre,
    onAccent: AppPalette.ink,
    accentContainer: AppPalette.ochreContainerDark,
    onAccentContainer: AppPalette.harvestOchre,
    accentBorder: AppPalette.ochreBorderDark,
    border: AppPalette.darkBorder,
    borderSubtle: AppPalette.darkBorderSubtle,
    borderFocused: AppPalette.harvestOchre,
    success: AppPalette.sproutDark,
    onSuccess: AppPalette.ink,
    successContainer: AppPalette.sproutContainerDark,
    successBorder: AppPalette.sproutBorderDark,
    warning: AppPalette.rustDark,
    onWarning: AppPalette.ink,
    warningContainer: AppPalette.rustContainerDark,
    warningBorder: AppPalette.rustBorderDark,
    info: AppPalette.irrigationDark,
    onInfo: AppPalette.ink,
    infoContainer: AppPalette.irrigationContainerDark,
    infoBorder: AppPalette.irrigationBorderDark,
    error: AppPalette.errorDark,
    onError: AppPalette.ink,
    errorContainer: AppPalette.errorContainerDark,
    errorBorder: AppPalette.errorBorderDark,
    skeletonBase: AppPalette.darkSurfaceSubtle,
    skeletonHighlight: AppPalette.darkSkeletonHighlight,
    disabledBackground: AppPalette.darkDisabledBg,
    disabledForeground: AppPalette.darkDisabledFg,
    transparent: AppPalette.transparent,
    heroGradientStart: AppPalette.darkHeroStart,
    heroGradientEnd: AppPalette.darkHeroEnd,
    adminHeroGradientStart: AppPalette.darkAdminHeroStart,
    adminHeroGradientEnd: AppPalette.darkAdminHeroEnd,
    heroText: AppPalette.darkText,
    heroTextMuted: AppPalette.darkTextMuted,
    furrowGreen: AppPalette.fieldGreenLight,
    furrowOchre: AppPalette.harvestOchre,
    photoScrim: AppPalette.photoScrim,
    navSelectedPill: AppPalette.ochreContainerDark,
    brandGreen: AppPalette.fieldGreen,
    onBrandGreen: AppPalette.bone,
    chipSelectedBg: AppPalette.harvestOchre,
    chipSelectedFg: AppPalette.ink,
  );

  @override
  AppColorTokens copyWith({
    Color? background,
    Color? surface,
    Color? surfaceSubtle,
    Color? textPrimary,
    Color? textMuted,
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? accent,
    Color? onAccent,
    Color? accentContainer,
    Color? onAccentContainer,
    Color? accentBorder,
    Color? border,
    Color? borderSubtle,
    Color? borderFocused,
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? successBorder,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? warningBorder,
    Color? info,
    Color? onInfo,
    Color? infoContainer,
    Color? infoBorder,
    Color? error,
    Color? onError,
    Color? errorContainer,
    Color? errorBorder,
    Color? skeletonBase,
    Color? skeletonHighlight,
    Color? disabledBackground,
    Color? disabledForeground,
    Color? transparent,
    Color? heroGradientStart,
    Color? heroGradientEnd,
    Color? adminHeroGradientStart,
    Color? adminHeroGradientEnd,
    Color? heroText,
    Color? heroTextMuted,
    Color? furrowGreen,
    Color? furrowOchre,
    Color? photoScrim,
    Color? navSelectedPill,
    Color? brandGreen,
    Color? onBrandGreen,
    Color? chipSelectedBg,
    Color? chipSelectedFg,
  }) {
    return AppColorTokens(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentContainer: accentContainer ?? this.accentContainer,
      onAccentContainer: onAccentContainer ?? this.onAccentContainer,
      accentBorder: accentBorder ?? this.accentBorder,
      border: border ?? this.border,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderFocused: borderFocused ?? this.borderFocused,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      successBorder: successBorder ?? this.successBorder,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      warningBorder: warningBorder ?? this.warningBorder,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoContainer: infoContainer ?? this.infoContainer,
      infoBorder: infoBorder ?? this.infoBorder,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      errorContainer: errorContainer ?? this.errorContainer,
      errorBorder: errorBorder ?? this.errorBorder,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
      disabledBackground: disabledBackground ?? this.disabledBackground,
      disabledForeground: disabledForeground ?? this.disabledForeground,
      transparent: transparent ?? this.transparent,
      heroGradientStart: heroGradientStart ?? this.heroGradientStart,
      heroGradientEnd: heroGradientEnd ?? this.heroGradientEnd,
      adminHeroGradientStart:
          adminHeroGradientStart ?? this.adminHeroGradientStart,
      adminHeroGradientEnd: adminHeroGradientEnd ?? this.adminHeroGradientEnd,
      heroText: heroText ?? this.heroText,
      heroTextMuted: heroTextMuted ?? this.heroTextMuted,
      furrowGreen: furrowGreen ?? this.furrowGreen,
      furrowOchre: furrowOchre ?? this.furrowOchre,
      photoScrim: photoScrim ?? this.photoScrim,
      navSelectedPill: navSelectedPill ?? this.navSelectedPill,
      brandGreen: brandGreen ?? this.brandGreen,
      onBrandGreen: onBrandGreen ?? this.onBrandGreen,
      chipSelectedBg: chipSelectedBg ?? this.chipSelectedBg,
      chipSelectedFg: chipSelectedFg ?? this.chipSelectedFg,
    );
  }

  @override
  AppColorTokens lerp(ThemeExtension<AppColorTokens>? other, double t) {
    if (other is! AppColorTokens) return this;
    return AppColorTokens(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer:
          Color.lerp(primaryContainer, other.primaryContainer, t)!,
      onPrimaryContainer:
          Color.lerp(onPrimaryContainer, other.onPrimaryContainer, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentContainer: Color.lerp(accentContainer, other.accentContainer, t)!,
      onAccentContainer:
          Color.lerp(onAccentContainer, other.onAccentContainer, t)!,
      accentBorder: Color.lerp(accentBorder, other.accentBorder, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderFocused: Color.lerp(borderFocused, other.borderFocused, t)!,
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      successBorder: Color.lerp(successBorder, other.successBorder, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t)!,
      warningBorder: Color.lerp(warningBorder, other.warningBorder, t)!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      infoBorder: Color.lerp(infoBorder, other.infoBorder, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      errorContainer: Color.lerp(errorContainer, other.errorContainer, t)!,
      errorBorder: Color.lerp(errorBorder, other.errorBorder, t)!,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
      skeletonHighlight:
          Color.lerp(skeletonHighlight, other.skeletonHighlight, t)!,
      disabledBackground:
          Color.lerp(disabledBackground, other.disabledBackground, t)!,
      disabledForeground:
          Color.lerp(disabledForeground, other.disabledForeground, t)!,
      transparent: Color.lerp(transparent, other.transparent, t)!,
      heroGradientStart:
          Color.lerp(heroGradientStart, other.heroGradientStart, t)!,
      heroGradientEnd: Color.lerp(heroGradientEnd, other.heroGradientEnd, t)!,
      adminHeroGradientStart: Color.lerp(
        adminHeroGradientStart,
        other.adminHeroGradientStart,
        t,
      )!,
      adminHeroGradientEnd: Color.lerp(
        adminHeroGradientEnd,
        other.adminHeroGradientEnd,
        t,
      )!,
      heroText: Color.lerp(heroText, other.heroText, t)!,
      heroTextMuted: Color.lerp(heroTextMuted, other.heroTextMuted, t)!,
      furrowGreen: Color.lerp(furrowGreen, other.furrowGreen, t)!,
      furrowOchre: Color.lerp(furrowOchre, other.furrowOchre, t)!,
      photoScrim: Color.lerp(photoScrim, other.photoScrim, t)!,
      navSelectedPill: Color.lerp(navSelectedPill, other.navSelectedPill, t)!,
      brandGreen: Color.lerp(brandGreen, other.brandGreen, t)!,
      onBrandGreen: Color.lerp(onBrandGreen, other.onBrandGreen, t)!,
      chipSelectedBg: Color.lerp(chipSelectedBg, other.chipSelectedBg, t)!,
      chipSelectedFg: Color.lerp(chipSelectedFg, other.chipSelectedFg, t)!,
    );
  }
}

/// Spacing scale tokens: 4 / 8 / 12 / 16 / 24 / 32.
@immutable
class AppSpacingTokens extends ThemeExtension<AppSpacingTokens> {
  const AppSpacingTokens({
    this.zero = 0.0,
    this.xs = 4.0,
    this.sm = 8.0,
    this.md = 12.0,
    this.lg = 16.0,
    this.xl = 24.0,
    this.xxl = 32.0,
  });

  final double zero;
  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;

  double get s4 => xs;
  double get s8 => sm;
  double get s12 => md;
  double get s16 => lg;
  double get s24 => xl;
  double get s32 => xxl;

  static const AppSpacingTokens standard = AppSpacingTokens();

  @override
  AppSpacingTokens copyWith({
    double? zero,
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
  }) {
    return AppSpacingTokens(
      zero: zero ?? this.zero,
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      xxl: xxl ?? this.xxl,
    );
  }

  @override
  AppSpacingTokens lerp(ThemeExtension<AppSpacingTokens>? other, double t) {
    if (other is! AppSpacingTokens) return this;
    return AppSpacingTokens(
      zero: lerpDouble(zero, other.zero, t)!,
      xs: lerpDouble(xs, other.xs, t)!,
      sm: lerpDouble(sm, other.sm, t)!,
      md: lerpDouble(md, other.md, t)!,
      lg: lerpDouble(lg, other.lg, t)!,
      xl: lerpDouble(xl, other.xl, t)!,
      xxl: lerpDouble(xxl, other.xxl, t)!,
    );
  }
}

/// Radius (12px), 1px border width, and interactive sizing tokens (48dp / 52dp).
@immutable
class AppSizeTokens extends ThemeExtension<AppSizeTokens> {
  const AppSizeTokens({
    this.radius = 24.0,
    this.buttonRadius = 999.0,
    this.inputRadius = 20.0,
    this.pillRadius = 999.0,
    this.heroCurveRadius = 32.0,
    this.sheetTopRadius = 28.0,
    this.borderWidth = 1.0,
    this.focusedBorderWidth = 1.5,
    this.accentEdgeWidth = 4.0,
    this.underlineHeight = 2.0,
    this.underlineWidth = 36.0,
    this.chipHeight = 40.0,
    this.actionIconBox = 48.0,
    this.minTapTarget = 48.0,
    this.primaryButtonHeight = 56.0,
    this.bottomNavHeight = 68.0,
    this.iconSm = 16.0,
    this.iconMd = 20.0,
    this.iconLg = 24.0,
    this.iconXl = 32.0,
    this.avatarSm = 36.0,
    this.avatarMd = 48.0,
    this.avatarLg = 64.0,
    this.progressSize = 20.0,
    this.progressStroke = 2.0,
  });

  final double radius;
  final double buttonRadius;
  final double inputRadius;
  final double pillRadius;
  final double heroCurveRadius;
  final double sheetTopRadius;
  final double borderWidth;
  final double focusedBorderWidth;
  final double accentEdgeWidth;
  final double underlineHeight;
  final double underlineWidth;
  final double chipHeight;
  final double actionIconBox;
  final double minTapTarget;
  final double primaryButtonHeight;
  final double bottomNavHeight;
  final double iconSm;
  final double iconMd;
  final double iconLg;
  final double iconXl;
  final double avatarSm;
  final double avatarMd;
  final double avatarLg;
  final double progressSize;
  final double progressStroke;

  BorderRadius get cardBorderRadius => BorderRadius.circular(radius);
  BorderRadius get buttonBorderRadius => BorderRadius.circular(buttonRadius);
  BorderRadius get inputBorderRadius => BorderRadius.circular(inputRadius);
  BorderRadius get pillBorderRadius => BorderRadius.circular(pillRadius);

  static const AppSizeTokens standard = AppSizeTokens();

  @override
  AppSizeTokens copyWith({
    double? radius,
    double? buttonRadius,
    double? inputRadius,
    double? pillRadius,
    double? heroCurveRadius,
    double? sheetTopRadius,
    double? borderWidth,
    double? focusedBorderWidth,
    double? accentEdgeWidth,
    double? underlineHeight,
    double? underlineWidth,
    double? chipHeight,
    double? actionIconBox,
    double? minTapTarget,
    double? primaryButtonHeight,
    double? bottomNavHeight,
    double? iconSm,
    double? iconMd,
    double? iconLg,
    double? iconXl,
    double? avatarSm,
    double? avatarMd,
    double? avatarLg,
    double? progressSize,
    double? progressStroke,
  }) {
    return AppSizeTokens(
      radius: radius ?? this.radius,
      buttonRadius: buttonRadius ?? this.buttonRadius,
      inputRadius: inputRadius ?? this.inputRadius,
      pillRadius: pillRadius ?? this.pillRadius,
      heroCurveRadius: heroCurveRadius ?? this.heroCurveRadius,
      sheetTopRadius: sheetTopRadius ?? this.sheetTopRadius,
      borderWidth: borderWidth ?? this.borderWidth,
      focusedBorderWidth: focusedBorderWidth ?? this.focusedBorderWidth,
      accentEdgeWidth: accentEdgeWidth ?? this.accentEdgeWidth,
      underlineHeight: underlineHeight ?? this.underlineHeight,
      underlineWidth: underlineWidth ?? this.underlineWidth,
      chipHeight: chipHeight ?? this.chipHeight,
      actionIconBox: actionIconBox ?? this.actionIconBox,
      minTapTarget: minTapTarget ?? this.minTapTarget,
      primaryButtonHeight: primaryButtonHeight ?? this.primaryButtonHeight,
      bottomNavHeight: bottomNavHeight ?? this.bottomNavHeight,
      iconSm: iconSm ?? this.iconSm,
      iconMd: iconMd ?? this.iconMd,
      iconLg: iconLg ?? this.iconLg,
      iconXl: iconXl ?? this.iconXl,
      avatarSm: avatarSm ?? this.avatarSm,
      avatarMd: avatarMd ?? this.avatarMd,
      avatarLg: avatarLg ?? this.avatarLg,
      progressSize: progressSize ?? this.progressSize,
      progressStroke: progressStroke ?? this.progressStroke,
    );
  }

  @override
  AppSizeTokens lerp(ThemeExtension<AppSizeTokens>? other, double t) {
    if (other is! AppSizeTokens) return this;
    return AppSizeTokens(
      radius: lerpDouble(radius, other.radius, t)!,
      buttonRadius: lerpDouble(buttonRadius, other.buttonRadius, t)!,
      inputRadius: lerpDouble(inputRadius, other.inputRadius, t)!,
      pillRadius: lerpDouble(pillRadius, other.pillRadius, t)!,
      heroCurveRadius: lerpDouble(heroCurveRadius, other.heroCurveRadius, t)!,
      sheetTopRadius: lerpDouble(sheetTopRadius, other.sheetTopRadius, t)!,
      borderWidth: lerpDouble(borderWidth, other.borderWidth, t)!,
      focusedBorderWidth:
          lerpDouble(focusedBorderWidth, other.focusedBorderWidth, t)!,
      accentEdgeWidth: lerpDouble(accentEdgeWidth, other.accentEdgeWidth, t)!,
      underlineHeight: lerpDouble(underlineHeight, other.underlineHeight, t)!,
      underlineWidth: lerpDouble(underlineWidth, other.underlineWidth, t)!,
      chipHeight: lerpDouble(chipHeight, other.chipHeight, t)!,
      actionIconBox: lerpDouble(actionIconBox, other.actionIconBox, t)!,
      minTapTarget: lerpDouble(minTapTarget, other.minTapTarget, t)!,
      primaryButtonHeight:
          lerpDouble(primaryButtonHeight, other.primaryButtonHeight, t)!,
      bottomNavHeight: lerpDouble(bottomNavHeight, other.bottomNavHeight, t)!,
      iconSm: lerpDouble(iconSm, other.iconSm, t)!,
      iconMd: lerpDouble(iconMd, other.iconMd, t)!,
      iconLg: lerpDouble(iconLg, other.iconLg, t)!,
      iconXl: lerpDouble(iconXl, other.iconXl, t)!,
      avatarSm: lerpDouble(avatarSm, other.avatarSm, t)!,
      avatarMd: lerpDouble(avatarMd, other.avatarMd, t)!,
      avatarLg: lerpDouble(avatarLg, other.avatarLg, t)!,
      progressSize: lerpDouble(progressSize, other.progressSize, t)!,
      progressStroke: lerpDouble(progressStroke, other.progressStroke, t)!,
    );
  }
}

extension AppThemeBuildContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textStyles => Theme.of(this).textTheme;
  AppColorTokens get colors =>
      Theme.of(this).extension<AppColorTokens>() ?? AppColorTokens.light;
  AppSpacingTokens get spacing =>
      Theme.of(this).extension<AppSpacingTokens>() ?? AppSpacingTokens.standard;
  AppSizeTokens get sizes =>
      Theme.of(this).extension<AppSizeTokens>() ?? AppSizeTokens.standard;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// Soft diffused brand elevation shadow (light mode only).
  List<BoxShadow> get cardShadow => isDarkMode
      ? const <BoxShadow>[]
      : const <BoxShadow>[
          BoxShadow(
            color: Color(0x0F101814),
            blurRadius: 28,
            offset: Offset(0, 10),
          ),
        ];

  /// High-contrast dark capsule surface (RunMate / SAS style).
  Color get capsuleDarkBg =>
      isDarkMode ? AppPalette.darkCapsule : AppPalette.ink;

  Color get onCapsuleDark => AppPalette.paper;

  /// Soft sage/mint surface accent (AgriFlow style).
  Color get sageSurface =>
      isDarkMode ? AppPalette.darkSurfaceSubtle : AppPalette.sageMint;
}
