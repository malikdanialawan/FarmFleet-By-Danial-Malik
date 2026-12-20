import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/features/plans/presentation/plans_screen.dart';
import 'package:farmfleet/core/config/cities.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/router/app_mode_provider.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/theme/theme_provider.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({
    required this.shellMode,
    this.renterHomeRoute = '/renter',
    this.ownerHomeRoute = '/owner',
    this.plansRoute = '/plans',
    super.key,
  });

  final ActiveAppMode shellMode;
  final String renterHomeRoute;
  final String ownerHomeRoute;
  final String plansRoute;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isSigningOut = false;

  Future<void> _handleSignOut() async {
    setState(() {
      _isSigningOut = true;
    });
    try {
      await ref.read(authRepositoryProvider).signOut();
    } finally {
      if (mounted) {
        setState(() {
          _isSigningOut = false;
        });
      }
    }
  }

  Future<void> _handleSwitchMode() async {
    final targetMode = widget.shellMode == ActiveAppMode.owner
        ? ActiveAppMode.renter
        : ActiveAppMode.owner;
    await ref.read(appModeProvider.notifier).setMode(targetMode);
    if (!mounted) return;
    context.go(
      targetMode == ActiveAppMode.owner
          ? widget.ownerHomeRoute
          : widget.renterHomeRoute,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final userAsync = ref.watch(currentUserDocProvider);
    final effectivePlan = ref.watch(effectivePlanProvider);
    final isOffline = ref.watch(isOfflineProvider);

    final isOwnerShell = widget.shellMode == ActiveAppMode.owner;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navProfile),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: userAsync.when(
          loading: () => SingleChildScrollView(
            padding: EdgeInsetsDirectional.all(spacing.lg),
            child: const SkeletonLoader(itemCount: 2),
          ),
          error: (_, _) => ErrorState(
            message: l10n.splashErrorMessage,
            onRetry: () => ref.invalidate(currentUserDocProvider),
          ),
          data: (appUser) {
            final cityDisplay = appUser == null
                ? ''
                : (findSupportedCity(appUser.city)?.localizedName(locale) ??
                      appUser.city);

            return SingleChildScrollView(
              padding: EdgeInsetsDirectional.all(spacing.lg),
              child: Align(
                alignment: AlignmentDirectional.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (isOffline) ...<Widget>[
                        const OfflineBanner(),
                        SizedBox(height: spacing.md),
                      ],

                      // Profile header card
                      AppCard(
                        child: Row(
                          children: <Widget>[
                            AppAvatar(
                              name: appUser?.name ?? '',
                              imageUrl: appUser?.photoUrl,
                              size: sizes.avatarLg,
                            ),
                            SizedBox(width: spacing.lg),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Wrap(
                                    spacing: spacing.xs,
                                    runSpacing: spacing.xs,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: <Widget>[
                                      StatusPill(
                                        label: isOwnerShell
                                            ? l10n.currentModeOwner
                                            : l10n.currentModeRenter,
                                        variant: isOwnerShell
                                            ? StatusPillVariant.ochre
                                            : StatusPillVariant.info,
                                      ),
                                      if (appUser?.verified == true)
                                        const BadgePill(
                                          type: BadgePillType.verified,
                                        ),
                                    ],
                                  ),
                                  SizedBox(height: spacing.xs),
                                  Text(
                                    appUser?.name.trim() ?? '',
                                    style: textStyles.titleLarge,
                                  ),
                                  if (cityDisplay.trim().isNotEmpty) ...<Widget>[
                                    SizedBox(height: spacing.xs),
                                    Text(
                                      cityDisplay,
                                      style: textStyles.bodyMedium?.copyWith(
                                        color: colors.textMuted,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: spacing.xl),

                      SectionHeader(title: l10n.profileSectionAccount),
                      SizedBox(height: spacing.sm),

                      // Mode switch card (Requirement 3)
                      AppCard(
                        backgroundColor: colors.primaryContainer,
                        borderColor: colors.primary,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Icon(
                                  isOwnerShell
                                      ? Icons.search_rounded
                                      : Icons.agriculture_rounded,
                                  size: sizes.iconLg,
                                  color: colors.onPrimaryContainer,
                                ),
                                SizedBox(width: spacing.sm),
                                Expanded(
                                  child: Text(
                                    isOwnerShell
                                        ? l10n.switchToRenterMode
                                        : l10n.switchToOwnerMode,
                                    style: textStyles.titleMedium?.copyWith(
                                      color: colors.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: spacing.xs),
                            Text(
                              isOwnerShell
                                  ? l10n.renterModeSubtitle
                                  : l10n.ownerModeSubtitle,
                              style: textStyles.bodyMedium?.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                            SizedBox(height: spacing.md),
                            AppButton.primary(
                              label: isOwnerShell
                                  ? l10n.switchToRenterMode
                                  : l10n.switchToOwnerMode,
                              icon: Icons.swap_horiz_rounded,
                              isExpanded: true,
                              onPressed: _handleSwitchMode,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: spacing.md),

                      // Subscription plan summary card
                      AppCard(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  l10n.currentPlanLabel,
                                  style: textStyles.bodySmall?.copyWith(
                                    color: colors.textMuted,
                                  ),
                                ),
                                SizedBox(height: spacing.xs),
                                if (effectivePlan == UserPlan.pro)
                                  const BadgePill(type: BadgePillType.pro)
                                else if (effectivePlan == UserPlan.plus)
                                  const BadgePill(type: BadgePillType.plus)
                                else
                                  StatusPill(
                                    label: l10n.planFree,
                                    variant: StatusPillVariant.neutral,
                                  ),
                                if (effectivePlan != UserPlan.free && userAsync.value?.planExpiry != null) ...<Widget>[SizedBox(height: spacing.xs), StatusPill(label: l10n.planActiveUntil(AppFormatters.formatDate(userAsync.value!.planExpiry!)), variant: planExpiresSoon(userAsync.value!.planExpiry) ? StatusPillVariant.warning : StatusPillVariant.success)],
                              ],
                            ),
                            AppButton.secondary(
                              label: l10n.managePlanAction,
                              onPressed: () => context.push(widget.plansRoute),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: spacing.xl),

                      SectionHeader(title: l10n.profileSectionPreferences),
                      SizedBox(height: spacing.sm),

                      // Language & Theme controls
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              l10n.language,
                              style: textStyles.titleSmall,
                            ),
                            SizedBox(height: spacing.sm),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: locale.languageCode == 'en'
                                      ? AppButton.primary(
                                          label: l10n.languageCardEnglish,
                                          onPressed: () {},
                                        )
                                      : AppButton.secondary(
                                          label: l10n.languageCardEnglish,
                                          onPressed: () {
                                            ref
                                                .read(localeProvider.notifier)
                                                .setLocale(const Locale('en'));
                                          },
                                        ),
                                ),
                                SizedBox(width: spacing.sm),
                                Expanded(
                                  child: locale.languageCode == 'ur'
                                      ? AppButton.primary(
                                          label: l10n.languageCardUrdu,
                                          onPressed: () {},
                                        )
                                      : AppButton.secondary(
                                          label: l10n.languageCardUrdu,
                                          onPressed: () {
                                            ref
                                                .read(localeProvider.notifier)
                                                .setLocale(const Locale('ur'));
                                          },
                                        ),
                                ),
                              ],
                            ),
                            SizedBox(height: spacing.lg),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: themeMode != ThemeMode.dark
                                      ? AppButton.primary(
                                          label: l10n.themeLight,
                                          icon: Icons.light_mode_outlined,
                                          onPressed: () {},
                                        )
                                      : AppButton.secondary(
                                          label: l10n.themeLight,
                                          icon: Icons.light_mode_outlined,
                                          onPressed: () {
                                            ref
                                                .read(
                                                  themeModeProvider.notifier,
                                                )
                                                .setThemeMode(ThemeMode.light);
                                          },
                                        ),
                                ),
                                SizedBox(width: spacing.sm),
                                Expanded(
                                  child: themeMode == ThemeMode.dark
                                      ? AppButton.primary(
                                          label: l10n.themeDark,
                                          icon: Icons.dark_mode_outlined,
                                          onPressed: () {},
                                        )
                                      : AppButton.secondary(
                                          label: l10n.themeDark,
                                          icon: Icons.dark_mode_outlined,
                                          onPressed: () {
                                            ref
                                                .read(
                                                  themeModeProvider.notifier,
                                                )
                                                .setThemeMode(ThemeMode.dark);
                                          },
                                        ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: spacing.md),

                      AppButton.secondary(
                        label: l10n.settingsTitle,
                        icon: Icons.settings_outlined,
                        isExpanded: true,
                        onPressed: () => context.push('/settings'),
                      ),
                      SizedBox(height: spacing.md),

                      AppButton.secondary(
                        label: l10n.logoutAction,
                        icon: Icons.logout_rounded,
                        isExpanded: true,
                        isLoading: _isSigningOut,
                        onPressed: _handleSignOut,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
