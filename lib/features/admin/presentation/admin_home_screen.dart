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
    final sizes = context.sizes;
    final textStyles = context.textStyles;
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
        appBar: AppBar(
          title: Text(l10n.adminPanelTitle),
          actions: <Widget>[
            IconButton(
              tooltip: l10n.navHome,
              icon: const Icon(Icons.storefront_outlined),
              onPressed: () => context.go('/renter'),
            ),
            IconButton(
              tooltip: l10n.settingsTitle,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.push('/settings'),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(_adminOverviewProvider);
            await ref.read(_adminOverviewProvider.future);
          },
          child: ListView(
            padding: EdgeInsetsDirectional.all(spacing.lg),
            children: <Widget>[
              SectionHeader(title: l10n.adminOverviewTitle),
              SizedBox(height: spacing.xs),
              Text(
                l10n.adminApproxNote,
                style: textStyles.bodySmall?.copyWith(color: colors.textMuted),
              ),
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
                    childAspectRatio: 1.55,
                    children: <Widget>[
                      _MetricCard(
                        label: l10n.adminMetricUsers,
                        value: _approxCount(
                          stats.usersCount,
                          stats.usersHasMore,
                        ),
                      ),
                      _MetricCard(
                        label: l10n.adminMetricActiveMachines,
                        value: _approxCount(
                          stats.activeMachinesCount,
                          stats.activeMachinesHasMore,
                        ),
                      ),
                      _MetricCard(
                        label: l10n.adminMetricBookingsMonth,
                        value: _approxCount(
                          stats.bookingsThisMonthCount,
                          stats.bookingsThisMonthHasMore,
                        ),
                      ),
                      _MetricCard(
                        label: l10n.adminMetricGmvMonth,
                        value: AppFormatters.formatPkr(stats.gmvThisMonth),
                      ),
                    ],
                  );
                },
              ),
              SizedBox(height: spacing.xl),
              SectionHeader(title: l10n.adminToolsSection),
              SizedBox(height: spacing.sm),
              for (final s in sections) ...<Widget>[
                AppCard(
                  onTap: () => context.push(s.route),
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: spacing.lg,
                    vertical: spacing.md,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: sizes.minTapTarget),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          s.icon,
                          size: sizes.iconMd,
                          color: colors.primary,
                        ),
                        SizedBox(width: spacing.md),
                        Expanded(
                          child: Text(
                            s.title,
                            style: textStyles.titleMedium,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: sizes.iconMd,
                          color: colors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: spacing.sm),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    return AppCard(
      padding: EdgeInsetsDirectional.all(spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textStyles.bodySmall?.copyWith(color: colors.textMuted),
          ),
          SizedBox(height: spacing.xs),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyles.titleLarge?.copyWith(color: colors.primary),
          ),
        ],
      ),
    );
  }
}
