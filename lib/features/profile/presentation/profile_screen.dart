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
      body: userAsync.when(
        loading: () => SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsetsDirectional.all(spacing.lg),
            child: const SkeletonLoader(itemCount: 2),
          ),
        ),
        error: (_, _) => SafeArea(
          child: ErrorState(
            message: l10n.splashErrorMessage,
            onRetry: () => ref.invalidate(currentUserDocProvider),
          ),
        ),
        data: (appUser) {
          final cityDisplay = appUser == null
              ? ''
              : (findSupportedCity(appUser.city)?.localizedName(locale) ??
                    appUser.city);
          final ratingStr = appUser?.formatRating(newLabel: l10n.ratingNew) ??
              l10n.ratingNew;
          final completedCount = appUser?.completedRentals ?? 0;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // HeroHeader with avatar overlapping bottom edge
                Stack(
                  clipBehavior: Clip.none,
                  alignment: AlignmentDirectional.bottomCenter,
                  children: <Widget>[
                    HeroHeader(
                      title: l10n.navProfile,
                      height: 200,
                      backgroundAssetPath: 'assets/images/welcome_1.jpg',
                      bottomPadding: 72 / 2 + spacing.lg,
                      trailing: IconButton(
                        tooltip: l10n.settingsTitle,
                        icon: Icon(
                          Icons.settings_outlined,
                          color: colors.heroText,
                        ),
                        onPressed: () => context.push('/settings'),
                      ),
                    ),
                    Positioned(
                      bottom: -(72 / 2),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.surface,
                          border: Border.all(
                            color: colors.accent,
                            width: 3,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(3),
                          child: AppAvatar(
                            name: appUser?.name ?? '',
                            imageUrl: appUser?.photoUrl,
                            size: 72,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 72 / 2 + spacing.md),

                // Name, city, badges
                Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: spacing.lg,
                  ),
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
                          Text(
                            appUser?.name.trim() ?? '',
                            textAlign: TextAlign.center,
                            style: textStyles.headlineSmall,
                          ),
                          if (cityDisplay.trim().isNotEmpty) ...<Widget>[
                            SizedBox(height: spacing.xs),
                            Text(
                              cityDisplay,
                              textAlign: TextAlign.center,
                              style: textStyles.bodyMedium?.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                          ],
                          SizedBox(height: spacing.sm),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: spacing.xs,
                            runSpacing: spacing.xs,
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
                                TrustBadge(
                                  kind: TrustBadgeKind.verified,
                                  label: l10n.badgeVerified,
                                ),
                              if ((appUser?.averageRating ?? 0.0) >= 4.5 &&
                                  (appUser?.completedRentals ?? 0) >= 20)
                                TrustBadge(
                                  kind: TrustBadgeKind.topLender,
                                  label: l10n.badgeTopLender,
                                ),
                              if (effectivePlan == UserPlan.pro)
                                TrustBadge(
                                  kind: TrustBadgeKind.pro,
                                  label: l10n.badgePro,
                                )
                              else if (effectivePlan == UserPlan.plus)
                                TrustBadge(
                                  kind: TrustBadgeKind.plus,
                                  label: l10n.badgePlus,
                                ),
                            ],
                          ),
                          SizedBox(height: spacing.lg),

                          // Stat row with TrustRing
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: StatTile(
                                  value: '$completedCount',
                                  label: l10n.dashCompleted,
                                  icon: Icons.check_circle_outline_rounded,
                                ),
                              ),
                              SizedBox(width: spacing.sm),
                              Expanded(
                                child: AppCard(
                                  padding: EdgeInsetsDirectional.all(spacing.md),
                                  child: Row(
                                    children: <Widget>[
                                      TrustRing(
                                        ratingSum: appUser?.ratingSum ?? 0,
                                        ratingCount: appUser?.ratingCount ?? 0,
                                        newLabel: l10n.ratingNew,
                                        size: 48,
                                      ),
                                      SizedBox(width: spacing.sm),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            Text(
                                              ratingStr,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: textStyles.titleMedium
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            Text(
                                              l10n.sortRating,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: textStyles.labelMedium
                                                  ?.copyWith(
                                                color: colors.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: spacing.md),
                          FurrowDivider(verticalPadding: spacing.xs),
                          SizedBox(height: spacing.md),

                          SectionHeader(title: l10n.profileSectionAccount),
                          SizedBox(height: spacing.sm),

                          // Mode switch card
                          AccentEdge(
                            tone: AccentEdgeTone.featured,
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
                                AccentButton(
                                  label: isOwnerShell
                                      ? l10n.switchToRenterMode
                                      : l10n.switchToOwnerMode,
                                  icon: Icons.swap_horiz_rounded,
                                  onPressed: _handleSwitchMode,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: spacing.md),

                          // Plan ActionTile
                          ActionTile(
                            icon: Icons.workspace_premium_outlined,
                            title: l10n.currentPlanLabel,
                            subtitle: effectivePlan == UserPlan.pro
                                ? l10n.badgePro
                                : effectivePlan == UserPlan.plus
                                    ? l10n.badgePlus
                                    : l10n.planFree,
                            trailing: (effectivePlan != UserPlan.free &&
                                    userAsync.value?.planExpiry != null)
                                ? StatusPill(
                                    label: l10n.planActiveUntil(
                                      AppFormatters.formatDate(
                                        userAsync.value!.planExpiry!,
                                      ),
                                    ),
                                    variant: planExpiresSoon(
                                      userAsync.value!.planExpiry,
                                    )
                                        ? StatusPillVariant.warning
                                        : StatusPillVariant.success,
                                  )
                                : null,
                            onTap: () => context.push(widget.plansRoute),
                          ),
                          SizedBox(height: spacing.md),
                          FurrowDivider(verticalPadding: spacing.xs),
                          SizedBox(height: spacing.md),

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
                                                    .read(
                                                      localeProvider.notifier,
                                                    )
                                                    .setLocale(
                                                      const Locale('en'),
                                                    );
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
                                                    .read(
                                                      localeProvider.notifier,
                                                    )
                                                    .setLocale(
                                                      const Locale('ur'),
                                                    );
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
                                                      themeModeProvider
                                                          .notifier,
                                                    )
                                                    .setThemeMode(
                                                      ThemeMode.light,
                                                    );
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
                                                      themeModeProvider
                                                          .notifier,
                                                    )
                                                    .setThemeMode(
                                                      ThemeMode.dark,
                                                    );
                                              },
                                            ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: spacing.md),

                          ActionTile(
                            icon: Icons.smart_toy_outlined,
                            title: l10n.aiAssistantTitle,
                            subtitle: l10n.aiAssistantSubtitle,
                            onTap: () => context.push('/ai-chat'),
                          ),
                          SizedBox(height: spacing.sm),
                          ActionTile(
                            icon: Icons.settings_outlined,
                            title: l10n.settingsTitle,
                            onTap: () => context.push('/settings'),
                          ),
                          SizedBox(height: spacing.sm),
                          ActionTile(
                            icon: Icons.help_outline_rounded,
                            title: l10n.helpCenterTitle,
                            onTap: () => context.push('/settings/help'),
                          ),
                          SizedBox(height: spacing.sm),
                          ActionTile(
                            icon: Icons.info_outline_rounded,
                            title: l10n.aboutTitle,
                            trailing: const FarmFleetWordmark(fontSize: 15),
                            onTap: () => context.push('/settings/about'),
                          ),
                          SizedBox(height: spacing.lg),

                          AppButton.secondary(
                            label: l10n.logoutAction,
                            icon: Icons.logout_rounded,
                            isExpanded: true,
                            isLoading: _isSigningOut,
                            onPressed: _handleSignOut,
                          ),
                          SizedBox(height: spacing.xl),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
