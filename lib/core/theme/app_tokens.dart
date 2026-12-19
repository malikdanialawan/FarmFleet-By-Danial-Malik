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
    this.radius = 12.0,
    this.pillRadius = 999.0,
    this.borderWidth = 1.0,
    this.focusedBorderWidth = 1.5,
    this.minTapTarget = 48.0,
    this.primaryButtonHeight = 52.0,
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
  final double pillRadius;
  final double borderWidth;
  final double focusedBorderWidth;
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
  BorderRadius get pillBorderRadius => BorderRadius.circular(pillRadius);

  static const AppSizeTokens standard = AppSizeTokens();

  @override
  AppSizeTokens copyWith({
    double? radius,
    double? pillRadius,
    double? borderWidth,
    double? focusedBorderWidth,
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
      pillRadius: pillRadius ?? this.pillRadius,
      borderWidth: borderWidth ?? this.borderWidth,
      focusedBorderWidth: focusedBorderWidth ?? this.focusedBorderWidth,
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
      pillRadius: lerpDouble(pillRadius, other.pillRadius, t)!,
      borderWidth: lerpDouble(borderWidth, other.borderWidth, t)!,
      focusedBorderWidth:
          lerpDouble(focusedBorderWidth, other.focusedBorderWidth, t)!,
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
}
