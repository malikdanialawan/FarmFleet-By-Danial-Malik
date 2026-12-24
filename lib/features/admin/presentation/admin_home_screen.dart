import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/admin/data/admin_repository.dart';
import 'package:farmfleet/features/admin/presentation/admin_guard.dart';
import 'package:farmfleet/features/admin/presentation/admin_providers.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final _adminOverviewProvider = FutureProvider.autoDispose<AdminOverviewStats>((
  ref,
) {
  return ref.watch(adminRepositoryProvider).fetchOverviewStats();
});

class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({super.key});

  String _approxCount(int count, bool hasMore) =>
      hasMore ? '$count+' : '$count';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final spacing = context.spacing;
    final overviewAsync = ref.watch(_adminOverviewProvider);

    final sections = <({
      IconData icon,
      String title,
      String route,
    })>[
      (
        icon: Icons.payments_outlined,
        title: l10n.adminPaymentRequests,
        route: '/admin/payments',
      ),
      (
        icon: Icons.people_outline_rounded,
        title: l10n.adminUsers,
        route: '/admin/users',
      ),
      (
        icon: Icons.agriculture_outlined,
        title: l10n.adminListings,
        route: '/admin/listings',
      ),
      (
        icon: Icons.calendar_today_outlined,
        title: l10n.adminBookings,
        route: '/admin/bookings',
      ),
      (
        icon: Icons.account_balance_wallet_outlined,
        title: l10n.adminCommissions,
        route: '/admin/commissions',
      ),
      (
        icon: Icons.flag_outlined,
        title: l10n.adminReports,
        route: '/admin/reports',
      ),
      (
        icon: Icons.gavel_outlined,
        title: l10n.adminDisputes,
        route: '/admin/disputes',
      ),
      (
        icon: Icons.campaign_outlined,
        title: l10n.adminBroadcast,
        route: '/admin/broadcast',
      ),
      (
        icon: Icons.tune_rounded,
        title: l10n.adminConfig,
        route: '/admin/config',
      ),
    ];

    return AdminGuard(
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(_adminOverviewProvider);
            await ref.read(_adminOverviewProvider.future);
          },
          child: ListView(
            padding: EdgeInsetsDirectional.zero,
            children: <Widget>[
              HeroHeader(
                darker: true,
                height: 180,
                title: l10n.adminPanelTitle,
                subtitle: l10n.adminApproxNote,
                backgroundAssetPath: 'assets/images/hero_sowing.jpg',
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    IconButton(
                      tooltip: l10n.navHome,
                      icon: Icon(
                        Icons.storefront_outlined,
                        color: colors.heroText,
                      ),
                      onPressed: () => context.go('/renter'),
                    ),
                    IconButton(
                      tooltip: l10n.settingsTitle,
                      icon: Icon(
                        Icons.settings_outlined,
                        color: colors.heroText,
                      ),
                      onPressed: () => context.push('/settings'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SectionHeader(title: l10n.adminOverviewTitle),
                    SizedBox(height: spacing.md),
                    overviewAsync.when(
                      loading: () => const SkeletonLoader(itemCount: 2),
                      error: (_, _) => ErrorState(
                        message: l10n.actionFailedError,
                        onRetry: () => ref.invalidate(_adminOverviewProvider),
                      ),
                      data: (stats) {
                        return GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: spacing.md,
                          crossAxisSpacing: spacing.md,
                          childAspectRatio: 1.35,
                          children: <Widget>[
                            StatTile(
                              label: l10n.adminMetricUsers,
                              value: _approxCount(
                                stats.usersCount,
                                stats.usersHasMore,
                              ),
                              icon: Icons.people_outline_rounded,
                            ),
                            StatTile(
                              label: l10n.adminMetricActiveMachines,
                              value: _approxCount(
                                stats.activeMachinesCount,
                                stats.activeMachinesHasMore,
                              ),
                              icon: Icons.agriculture_outlined,
                            ),
                            StatTile(
                              label: l10n.adminMetricBookingsMonth,
                              value: _approxCount(
                                stats.bookingsThisMonthCount,
                                stats.bookingsThisMonthHasMore,
                              ),
                              icon: Icons.calendar_today_outlined,
                            ),
                            StatTile(
                              label: l10n.adminMetricGmvMonth,
                              value: AppFormatters.formatPkr(stats.gmvThisMonth),
                              icon: Icons.payments_outlined,
                            ),
                          ],
                        );
                      },
                    ),
                    SizedBox(height: spacing.xl),
                    SectionHeader(title: l10n.adminToolsSection),
                    SizedBox(height: spacing.sm),
                    for (final s in sections) ...<Widget>[
                      ActionTile(
                        icon: s.icon,
                        title: s.title,
                        onTap: () => context.push(s.route),
                      ),
                      SizedBox(height: spacing.sm),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
