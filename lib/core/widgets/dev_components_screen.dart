import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/theme/theme.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DevComponentsScreen extends ConsumerStatefulWidget {
  const DevComponentsScreen({super.key});

  @override
  ConsumerState<DevComponentsScreen> createState() =>
      _DevComponentsScreenState();
}

class _DevComponentsScreenState extends ConsumerState<DevComponentsScreen> {
  bool _buttonsLoading = false;
  bool _previewOffline = true;
  int _inputRating = 4;
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isUrdu = locale.languageCode == 'ur';
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    final navItems = <AppBottomNavItem>[
      AppBottomNavItem(
        icon: Icons.explore_outlined,
        selectedIcon: Icons.explore_rounded,
        label: l10n.navExplore,
      ),
      AppBottomNavItem(
        icon: Icons.calendar_today_outlined,
        selectedIcon: Icons.calendar_today_rounded,
        label: l10n.navBookings,
        badgeCount: 3,
      ),
      AppBottomNavItem(
        icon: Icons.agriculture_outlined,
        selectedIcon: Icons.agriculture_rounded,
        label: l10n.navMachines,
      ),
      AppBottomNavItem(
        icon: Icons.notifications_outlined,
        selectedIcon: Icons.notifications_rounded,
        label: l10n.navAlerts,
        badgeCount: 12,
      ),
      AppBottomNavItem(
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
        label: l10n.navProfile,
        showDotBadge: true,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.devComponentsTitle),
        actions: <Widget>[
          Padding(
            padding: EdgeInsetsDirectional.only(end: spacing.xs),
            child: AppButton.text(
              label: isUrdu ? l10n.english : l10n.urdu,
              icon: Icons.language_rounded,
              onPressed: () {
                ref
                    .read(localeProvider.notifier)
                    .setLocale(Locale(isUrdu ? 'en' : 'ur'));
              },
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(end: spacing.sm),
            child: AppButton.text(
              label: isDark ? l10n.themeLight : l10n.themeDark,
              icon: isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              onPressed: () {
                ref.read(themeModeProvider.notifier).setThemeMode(
                      isDark ? ThemeMode.light : ThemeMode.dark,
                    );
              },
            ),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsetsDirectional.all(spacing.lg),
        children: <Widget>[
          // Live connectivity_plus banner (appears automatically when offline)
          const OfflineBanner(),

          // Quick theme & language switcher card
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: isUrdu
                          ? AppButton.secondary(
                              label: l10n.english,
                              onPressed: () => ref
                                  .read(localeProvider.notifier)
                                  .setLocale(const Locale('en')),
                            )
                          : AppButton.primary(
                              label: l10n.english,
                              onPressed: () => ref
                                  .read(localeProvider.notifier)
                                  .setLocale(const Locale('en')),
                            ),
                    ),
                    SizedBox(width: spacing.sm),
                    Expanded(
                      child: isUrdu
                          ? AppButton.primary(
                              label: l10n.urdu,
                              onPressed: () => ref
                                  .read(localeProvider.notifier)
                                  .setLocale(const Locale('ur')),
                            )
                          : AppButton.secondary(
                              label: l10n.urdu,
                              onPressed: () => ref
                                  .read(localeProvider.notifier)
                                  .setLocale(const Locale('ur')),
                            ),
                    ),
                  ],
                ),
                SizedBox(height: spacing.sm),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: !isDark
                          ? AppButton.primary(
                              label: l10n.themeLight,
                              icon: Icons.light_mode_outlined,
                              onPressed: () => ref
                                  .read(themeModeProvider.notifier)
                                  .setThemeMode(ThemeMode.light),
                            )
                          : AppButton.secondary(
                              label: l10n.themeLight,
                              icon: Icons.light_mode_outlined,
                              onPressed: () => ref
                                  .read(themeModeProvider.notifier)
                                  .setThemeMode(ThemeMode.light),
                            ),
                    ),
                    SizedBox(width: spacing.sm),
                    Expanded(
                      child: isDark
                          ? AppButton.primary(
                              label: l10n.themeDark,
                              icon: Icons.dark_mode_outlined,
                              onPressed: () => ref
                                  .read(themeModeProvider.notifier)
                                  .setThemeMode(ThemeMode.dark),
                            )
                          : AppButton.secondary(
                              label: l10n.themeDark,
                              icon: Icons.dark_mode_outlined,
                              onPressed: () => ref
                                  .read(themeModeProvider.notifier)
                                  .setThemeMode(ThemeMode.dark),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: spacing.xl),

          // 1. Typography & PriceText
          SectionHeader(title: l10n.devSectionTypography),
          SizedBox(height: spacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l10n.devHeadlineSample, style: textStyles.headlineSmall),
                SizedBox(height: spacing.sm),
                Text(l10n.devBodySample, style: textStyles.bodyMedium),
                SizedBox(height: spacing.sm),
                Text(
                  AppFormatters.formatDate(DateTime(2025, 1, 12)),
                  textDirection: TextDirection.ltr,
                  style: textStyles.bodySmall,
                ),
                SizedBox(height: spacing.md),
                Wrap(
                  spacing: spacing.xl,
                  runSpacing: spacing.sm,
                  children: <Widget>[
                    PriceText(amount: 4500, unitLabel: l10n.perHour),
                    PriceText(amount: 12500, unitLabel: l10n.perAcre),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: spacing.xl),

          // 2. AppButton variants + loading state
          SectionHeader(
            title: l10n.devSectionButtons,
            actionLabel: l10n.toggleLoading,
            onAction: () => setState(() => _buttonsLoading = !_buttonsLoading),
          ),
          SizedBox(height: spacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AppButton.primary(
                  label: l10n.addMachine,
                  icon: Icons.add_rounded,
                  isLoading: _buttonsLoading,
                  isExpanded: true,
                  onPressed: () {},
                ),
                SizedBox(height: spacing.md),
                AppButton.secondary(
                  label: l10n.viewDetails,
                  icon: Icons.agriculture_outlined,
                  isLoading: _buttonsLoading,
                  isExpanded: true,
                  onPressed: () {},
                ),
                SizedBox(height: spacing.md),
                Wrap(
                  spacing: spacing.md,
                  runSpacing: spacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    AppButton.text(
                      label: l10n.cancelAction,
                      isLoading: _buttonsLoading,
                      onPressed: () {},
                    ),
                    AppButton.primary(
                      label: l10n.addMachine,
                      isLoading: true,
                      onPressed: () {},
                    ),
                    AppButton.primary(
                      label: l10n.addMachine,
                      onPressed: null,
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: spacing.xl),

          // 3. AppTextField
          SectionHeader(title: l10n.devSectionInputs),
          SizedBox(height: spacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AppTextField(
                  label: l10n.searchMachinesLabel,
                  hintText: l10n.searchMachinesHint,
                  prefixIcon: Icons.search_rounded,
                ),
                SizedBox(height: spacing.lg),
                AppTextField(
                  label: l10n.phoneLabel,
                  hintText: l10n.phoneHint,
                  prefixIcon: Icons.phone_outlined,
                  errorText: l10n.phoneError,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
          ),

          SizedBox(height: spacing.xl),

          // 4. StatusPill & BadgePill
          SectionHeader(title: l10n.devSectionPills),
          SizedBox(height: spacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: spacing.sm,
                  runSpacing: spacing.sm,
                  children: <Widget>[
                    StatusPill(
                      label: l10n.statusConfirmed,
                      variant: StatusPillVariant.success,
                      icon: Icons.check_circle_outline_rounded,
                    ),
                    StatusPill(
                      label: l10n.statusPending,
                      variant: StatusPillVariant.warning,
                      icon: Icons.schedule_rounded,
                    ),
                    StatusPill(
                      label: l10n.statusInField,
                      variant: StatusPillVariant.info,
                      icon: Icons.agriculture_outlined,
                    ),
                    StatusPill(
                      label: l10n.statusPaused,
                      variant: StatusPillVariant.neutral,
                    ),
                    StatusPill(
                      label: l10n.statusPeakSeason,
                      variant: StatusPillVariant.ochre,
                      icon: Icons.wb_sunny_outlined,
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    vertical: spacing.lg,
                  ),
                  child: const Divider(),
                ),
                Wrap(
                  spacing: spacing.sm,
                  runSpacing: spacing.sm,
                  children: const <Widget>[
                    BadgePill(type: BadgePillType.verified),
                    BadgePill(type: BadgePillType.topLender),
                    BadgePill(type: BadgePillType.featured),
                    BadgePill(type: BadgePillType.pro),
                    BadgePill(type: BadgePillType.plus),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: spacing.xl),

          // 5. AppCard, SectionHeader, AppAvatar, RatingStars, PriceText
          SectionHeader(
            title: l10n.devSectionCardsAvatars,
            actionLabel: l10n.seeAll,
            onAction: () {},
          ),
          SizedBox(height: spacing.md),
          AppCard(
            onTap: () {},
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    AppAvatar(name: l10n.sampleOwnerName),
                    SizedBox(width: spacing.sm),
                    AppAvatar(
                      name: l10n.sampleFarmerName,
                      size: sizes.avatarSm,
                    ),
                    SizedBox(width: spacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.sampleOwnerName,
                            style: textStyles.titleSmall,
                          ),
                          Text(
                            l10n.sampleDistrict,
                            style: textStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const BadgePill(type: BadgePillType.verified),
                  ],
                ),
                SizedBox(height: spacing.lg),
                Text(
                  l10n.sampleMachineTitle,
                  style: textStyles.titleMedium,
                ),
                SizedBox(height: spacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const RatingStars.readOnly(
                      rating: 4.5,
                      showValue: true,
                    ),
                    Flexible(
                      child: PriceText(
                        amount: 4500,
                        unitLabel: l10n.perHour,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: spacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.rateExperienceLabel,
                  style: textStyles.titleSmall?.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                SizedBox(height: spacing.xs),
                RatingStars.input(
                  rating: _inputRating,
                  onRatingChanged: (value) {
                    setState(() => _inputRating = value);
                  },
                ),
              ],
            ),
          ),

          SizedBox(height: spacing.xl),

          // 6. EmptyState, ErrorState, OfflineBanner
          SectionHeader(
            title: l10n.devSectionStates,
            actionLabel: l10n.simulateOffline,
            onAction: () => setState(() => _previewOffline = !_previewOffline),
          ),
          SizedBox(height: spacing.md),
          OfflineBanner(isOfflineOverride: _previewOffline),
          if (_previewOffline) SizedBox(height: spacing.md),
          AppCard(
            child: EmptyState(
              icon: Icons.agriculture_outlined,
              title: l10n.emptyMachinesTitle,
              message: l10n.emptyMachinesMessage,
              actionLabel: l10n.addMachine,
              onAction: () {},
            ),
          ),
          SizedBox(height: spacing.md),
          AppCard(
            child: ErrorState(
              message: l10n.errorLoadMachines,
              onRetry: () {},
            ),
          ),

          SizedBox(height: spacing.xl),

          // 7. SkeletonLoader for list cards
          SectionHeader(title: l10n.devSectionSkeletons),
          SizedBox(height: spacing.md),
          const SkeletonLoader(itemCount: 2),
          SizedBox(height: spacing.xl),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        items: navItems,
        currentIndex: _navIndex,
        onTap: (index) => setState(() => _navIndex = index),
      ),
    );
  }
}
