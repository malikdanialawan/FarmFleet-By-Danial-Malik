import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

abstract final class AppTheme {
  static ThemeData light(Locale locale) {
    return _buildTheme(
      brightness: Brightness.light,
      locale: locale,
      colors: AppColorTokens.light,
    );
  }

  static ThemeData dark(Locale locale) {
    return _buildTheme(
      brightness: Brightness.dark,
      locale: locale,
      colors: AppColorTokens.dark,
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Locale locale,
    required AppColorTokens colors,
  }) {
    const spacing = AppSpacingTokens.standard;
    const sizes = AppSizeTokens.standard;
    final fontFamily = AppTypography.fontFamilyForLocale(locale);
    final textTheme = AppTypography.buildTextTheme(
      locale: locale,
      colors: colors,
    );

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      primaryContainer: colors.primaryContainer,
      onPrimaryContainer: colors.onPrimaryContainer,
      secondary: colors.accent,
      onSecondary: colors.onAccent,
      secondaryContainer: colors.accentContainer,
      onSecondaryContainer: colors.onAccentContainer,
      tertiary: colors.info,
      onTertiary: colors.onInfo,
      tertiaryContainer: colors.infoContainer,
      onTertiaryContainer: colors.info,
      error: colors.error,
      onError: colors.onError,
      errorContainer: colors.errorContainer,
      onErrorContainer: colors.error,
      surface: colors.surface,
      onSurface: colors.textPrimary,
      surfaceContainerHighest: colors.surfaceSubtle,
      onSurfaceVariant: colors.textMuted,
      outline: colors.border,
      outlineVariant: colors.borderSubtle,
      shadow: colors.transparent,
      scrim: colors.textPrimary,
      surfaceTint: colors.transparent,
    );

    final borderShape = RoundedRectangleBorder(
      borderRadius: sizes.cardBorderRadius,
      side: BorderSide(color: colors.border, width: sizes.borderWidth),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.background,
      dividerColor: colors.borderSubtle,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[
        colors,
        spacing,
        sizes,
      ],
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        surfaceTintColor: colors.transparent,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
        ),
        shape: Border(
          bottom: BorderSide(
            color: colors.accent,
            width: sizes.underlineHeight,
          ),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: _SharedAxisPageTransitionsBuilder(),
          TargetPlatform.iOS: _SharedAxisPageTransitionsBuilder(),
          TargetPlatform.windows: _SharedAxisPageTransitionsBuilder(),
          TargetPlatform.linux: _SharedAxisPageTransitionsBuilder(),
          TargetPlatform.macOS: _SharedAxisPageTransitionsBuilder(),
        },
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surface,
        selectedColor: colors.chipSelectedBg,
        secondarySelectedColor: colors.chipSelectedBg,
        disabledColor: colors.disabledBackground,
        labelStyle: textTheme.labelMedium?.copyWith(
          color: colors.textPrimary,
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: colors.chipSelectedFg,
        ),
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: spacing.md,
          vertical: spacing.xs,
        ),
        shape: StadiumBorder(
          side: BorderSide(color: colors.border, width: sizes.borderWidth),
        ),
        showCheckmark: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: colors.surface,
        surfaceTintColor: colors.transparent,
        shadowColor: colors.transparent,
        shape: borderShape,
      ),
      dividerTheme: DividerThemeData(
        color: colors.borderSubtle,
        thickness: sizes.borderWidth,
        space: sizes.borderWidth,
      ),
      iconTheme: IconThemeData(
        color: colors.textPrimary,
        size: sizes.iconLg,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          disabledBackgroundColor: colors.disabledBackground,
          disabledForegroundColor: colors.disabledForeground,
          minimumSize: Size(sizes.minTapTarget, sizes.primaryButtonHeight),
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: spacing.xl,
            vertical: spacing.md,
          ),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: sizes.buttonBorderRadius,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          elevation: 0,
          backgroundColor: colors.surface,
          foregroundColor: colors.textPrimary,
          disabledForegroundColor: colors.disabledForeground,
          minimumSize: Size(sizes.minTapTarget, sizes.primaryButtonHeight),
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: spacing.xl,
            vertical: spacing.md,
          ),
          textStyle: textTheme.labelLarge,
          side: BorderSide(
            color: colors.accent,
            width: sizes.focusedBorderWidth,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: sizes.buttonBorderRadius,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.primary,
          disabledForegroundColor: colors.disabledForeground,
          minimumSize: Size(sizes.minTapTarget, sizes.minTapTarget),
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: spacing.md,
            vertical: spacing.sm,
          ),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: sizes.buttonBorderRadius,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        hintStyle: textTheme.bodyMedium?.copyWith(color: colors.textMuted),
        errorStyle: textTheme.bodySmall?.copyWith(color: colors.error),
        contentPadding: EdgeInsetsDirectional.symmetric(
          horizontal: spacing.lg,
          vertical: spacing.md,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: sizes.inputBorderRadius,
          borderSide: BorderSide(
            color: colors.border,
            width: sizes.borderWidth,
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: sizes.inputBorderRadius,
          borderSide: BorderSide(
            color: colors.borderSubtle,
            width: sizes.borderWidth,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: sizes.inputBorderRadius,
          borderSide: BorderSide(
            color: colors.borderFocused,
            width: sizes.focusedBorderWidth,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: sizes.inputBorderRadius,
          borderSide: BorderSide(
            color: colors.error,
            width: sizes.borderWidth,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: sizes.inputBorderRadius,
          borderSide: BorderSide(
            color: colors.error,
            width: sizes.focusedBorderWidth,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: colors.textPrimary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colors.background,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: sizes.buttonBorderRadius,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: colors.transparent,
        elevation: 0,
        showDragHandle: true,
        dragHandleColor: colors.border,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(sizes.sheetTopRadius),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: sizes.cardBorderRadius,
          side: BorderSide(color: colors.borderSubtle, width: sizes.borderWidth),
        ),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colors.textMuted,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colors.primary,
        unselectedLabelColor: colors.textMuted,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w500,
        ),
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(
            color: colors.accent,
            width: 3.0,
          ),
          borderRadius: sizes.pillBorderRadius,
        ),
        dividerColor: colors.borderSubtle,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return colors.primary;
            }
            return colors.surfaceSubtle;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return colors.onPrimary;
            }
            return colors.textPrimary;
          }),
          side: WidgetStatePropertyAll<BorderSide>(
            BorderSide(color: colors.borderSubtle, width: sizes.borderWidth),
          ),
          shape: WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(borderRadius: sizes.buttonBorderRadius),
          ),
          minimumSize: WidgetStatePropertyAll<Size>(
            Size(sizes.minTapTarget, sizes.minTapTarget),
          ),
          textStyle: WidgetStatePropertyAll<TextStyle?>(textTheme.labelMedium),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: colors.transparent,
        indicatorColor: colors.navSelectedPill,
        elevation: 0,
        height: sizes.bottomNavHeight,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: isSelected ? colors.primary : colors.textMuted,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colors.surface,
        selectedItemColor: colors.primary,
        unselectedItemColor: colors.textMuted,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colors.primary,
        titleTextStyle: textTheme.titleSmall,
        subtitleTextStyle: textTheme.bodySmall,
        contentPadding: EdgeInsetsDirectional.symmetric(
          horizontal: spacing.lg,
          vertical: spacing.xs,
        ),
        minVerticalPadding: spacing.sm,
        shape: RoundedRectangleBorder(borderRadius: sizes.cardBorderRadius),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.onPrimary;
          }
          return colors.textMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.primary;
          }
          return colors.surfaceSubtle;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.transparent;
          }
          return colors.border;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.primary;
          }
          return colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll<Color>(colors.onPrimary),
        side: BorderSide(color: colors.border, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.primary;
          }
          return colors.textMuted;
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 2,
        highlightElevation: 2,
        shape: RoundedRectangleBorder(borderRadius: sizes.cardBorderRadius),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colors.surface,
        surfaceTintColor: colors.transparent,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: sizes.cardBorderRadius,
          side: BorderSide(color: colors.borderSubtle, width: sizes.borderWidth),
        ),
        textStyle: textTheme.bodyMedium,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primary,
        linearTrackColor: colors.surfaceSubtle,
        circularTrackColor: colors.surfaceSubtle,
      ),
    );
  }
}

class _SharedAxisPageTransitionsBuilder extends PageTransitionsBuilder {
  const _SharedAxisPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final beginOffset = Offset(isRtl ? -0.08 : 0.08, 0.0);
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: beginOffset,
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
