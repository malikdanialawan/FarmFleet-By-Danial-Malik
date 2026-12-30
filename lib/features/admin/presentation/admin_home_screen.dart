import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/admin/data/admin_repository.dart';
import 'package:farmfleet/features/admin/presentation/admin_guard.dart';
import 'package:farmfleet/features/admin/presentation/admin_providers.dart';
import 'package:farmfleet/features/admin/presentation/widgets/admin_dashboard_widgets.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final _adminOverviewProvider = FutureProvider.autoDispose<AdminOverviewStats>((
  ref,
) {
  return ref.watch(adminRepositoryProvider).fetchOverviewStats();
});

typedef _AdminSectionItem = ({
  IconData icon,
  String title,
  String route,
  String? badge,
  bool highlight,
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
    final textStyles = context.textStyles;
    final overviewAsync = ref.watch(_adminOverviewProvider);

    final pendingCount = overviewAsync.maybeWhen(
      data: (stats) => stats.pendingPaymentRequestsCount,
      orElse: () => 0,
    );
    final pendingHasMore = overviewAsync.maybeWhen(
      data: (stats) => stats.pendingPaymentRequestsHasMore,
      orElse: () => false,
    );
    final pendingBadge =
        pendingCount > 0 ? _approxCount(pendingCount, pendingHasMore) : null;

    final operationsSections = <_AdminSectionItem>[
      (
        icon: Icons.payments_outlined,
        title: l10n.adminPaymentRequests,
        route: '/admin/payments',
        badge: pendingBadge,
        highlight: pendingCount > 0,
      ),
      (
        icon: Icons.calendar_today_outlined,
        title: l10n.adminBookings,
        route: '/admin/bookings',
        badge: null,
        highlight: false,
      ),
      (
        icon: Icons.flag_outlined,
        title: l10n.adminReports,
        route: '/admin/reports',
        badge: null,
        highlight: false,
      ),
      (
        icon: Icons.gavel_outlined,
        title: l10n.adminDisputes,
        route: '/admin/disputes',
        badge: null,
        highlight: false,
      ),
    ];

    final systemSections = <_AdminSectionItem>[
      (
        icon: Icons.people_outline_rounded,
        title: l10n.adminUsers,
        route: '/admin/users',
        badge: null,
        highlight: false,
      ),
      (
        icon: Icons.agriculture_outlined,
        title: l10n.adminListings,
        route: '/admin/listings',
        badge: null,
        highlight: false,
      ),
      (
        icon: Icons.account_balance_wallet_outlined,
        title: l10n.adminCommissions,
        route: '/admin/commissions',
        badge: null,
        highlight: false,
      ),
      (
        icon: Icons.campaign_outlined,
        title: l10n.adminBroadcast,
        route: '/admin/broadcast',
        badge: null,
        highlight: false,
      ),
      (
        icon: Icons.tune_rounded,
        title: l10n.adminConfig,
        route: '/admin/config',
        badge: null,
        highlight: false,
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
                compact: true,
                title: l10n.adminPanelTitle,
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
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: StatusPill(
                    label: '${l10n.navAdmin} · ${l10n.adminLiveBadge}',
                    variant: StatusPillVariant.ochre,
                    showDot: false,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  spacing.lg,
                  spacing.md,
                  spacing.lg,
                  spacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const OfflineBanner(),
                    SectionHeader(title: l10n.adminOverviewTitle),
                    SizedBox(height: spacing.sm),
                    overviewAsync.when(
                      loading: () => const AdminOverviewSkeleton(),
                      error: (_, _) => ErrorState(
                        message: l10n.actionFailedError,
                        onRetry: () => ref.invalidate(_adminOverviewProvider),
                      ),
                      data: (stats) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            if (stats.pendingPaymentRequestsCount > 0) ...<Widget>[
                              AdminActionBanner(
                                title: l10n.adminActionRequiredTitle,
                                subtitle: l10n.adminPendingPaymentsBanner(
                                  _approxCount(
                                    stats.pendingPaymentRequestsCount,
                                    stats.pendingPaymentRequestsHasMore,
                                  ),
                                ),
                                actionLabel: l10n.adminReviewAction,
                                countText: _approxCount(
                                  stats.pendingPaymentRequestsCount,
                                  stats.pendingPaymentRequestsHasMore,
                                ),
                                onTap: () => context.push('/admin/payments'),
                              ),
                              SizedBox(height: spacing.md),
                            ],
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  Expanded(
                                    child: AdminBentoFinanceCard(
                                      label: l10n.adminMetricGmvMonth,
                                      value: AppFormatters.formatPkr(
                                        stats.gmvThisMonth,
                                      ),
                                      icon: Icons.payments_outlined,
                                      tone: AccentEdgeTone.featured,
                                      darkContrast: true,
                                      onTap: () =>
                                          context.push('/admin/bookings'),
                                    ),
                                  ),
                                  SizedBox(width: spacing.sm),
                                  Expanded(
                                    child: AdminBentoFinanceCard(
                                      label: l10n.adminMetricCommissionMonth,
                                      value: AppFormatters.formatPkr(
                                        stats.commissionEarnedThisMonth,
                                      ),
                                      icon: Icons
                                          .account_balance_wallet_outlined,
                                      tone: AccentEdgeTone.normal,
                                      onTap: () =>
                                          context.push('/admin/commissions'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: spacing.md),
                            AgriBarChart(
                              title: l10n.adminOverviewTitle,
                              subtitle: l10n.adminApproxNote,
                              height: 112,
                              data: <AgriBarDatum>[
                                AgriBarDatum(
                                  label: l10n.adminUsers,
                                  value: stats.usersCount.toDouble(),
                                  formattedValue: _approxCount(
                                    stats.usersCount,
                                    stats.usersHasMore,
                                  ),
                                ),
                                AgriBarDatum(
                                  label: l10n.adminListings,
                                  value: stats.activeMachinesCount.toDouble(),
                                  formattedValue: _approxCount(
                                    stats.activeMachinesCount,
                                    stats.activeMachinesHasMore,
                                  ),
                                ),
                                AgriBarDatum(
                                  label: l10n.adminBookings,
                                  value: stats.bookingsThisMonthCount.toDouble(),
                                  formattedValue: _approxCount(
                                    stats.bookingsThisMonthCount,
                                    stats.bookingsThisMonthHasMore,
                                  ),
                                ),
                                AgriBarDatum(
                                  label: l10n.adminReviewAction,
                                  value: stats.pendingPaymentRequestsCount
                                      .toDouble(),
                                  formattedValue: _approxCount(
                                    stats.pendingPaymentRequestsCount,
                                    stats.pendingPaymentRequestsHasMore,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: spacing.sm),
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                    Expanded(
                                      child: AdminCompactStatTile(
                                        label: l10n.adminMetricUsers,
                                        value: _approxCount(
                                          stats.usersCount,
                                          stats.usersHasMore,
                                        ),
                                        icon: Icons.people_outline_rounded,
                                        accentColor: colors.primary,
                                        onTap: () => context.push('/admin/users'),
                                      ),
                                    ),
                                    SizedBox(width: spacing.sm),
                                    Expanded(
                                      child: AdminCompactStatTile(
                                        label: l10n.adminMetricActiveMachines,
                                        value: _approxCount(
                                          stats.activeMachinesCount,
                                          stats.activeMachinesHasMore,
                                        ),
                                        icon: Icons.agriculture_outlined,
                                        accentColor: colors.primary,
                                        onTap: () =>
                                            context.push('/admin/listings'),
                                      ),
                                    ),
                                    SizedBox(width: spacing.sm),
                                    Expanded(
                                      child: AdminCompactStatTile(
                                        label: l10n.adminMetricBookingsMonth,
                                        value: _approxCount(
                                          stats.bookingsThisMonthCount,
                                          stats.bookingsThisMonthHasMore,
                                        ),
                                        icon: Icons.calendar_today_outlined,
                                        accentColor: colors.onAccentContainer,
                                        onTap: () =>
                                            context.push('/admin/bookings'),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            SizedBox(height: spacing.xs),
                            Text(
                              l10n.adminApproxNote,
                              style: textStyles.labelSmall?.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    SizedBox(height: spacing.lg),
                    SectionHeader(title: l10n.adminOperationsSection),
                    SizedBox(height: spacing.sm),
                    _TwoColumnActionGrid(items: operationsSections),
                    SizedBox(height: spacing.lg),
                    SectionHeader(title: l10n.adminSystemSection),
                    SizedBox(height: spacing.sm),
                    _TwoColumnActionGrid(items: systemSections),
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

class _TwoColumnActionGrid extends StatelessWidget {
  const _TwoColumnActionGrid({required this.items});

  final List<_AdminSectionItem> items;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final rows = <Widget>[];

    for (var i = 0; i < items.length; i += 2) {
      final first = items[i];
      final second = i + 1 < items.length ? items[i + 1] : null;

      if (rows.isNotEmpty) {
        rows.add(SizedBox(height: spacing.sm));
      }

      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: AdminQuickActionTile(
                  icon: first.icon,
                  title: first.title,
                  badgeText: first.badge,
                  highlight: first.highlight,
                  onTap: () => context.push(first.route),
                ),
              ),
              SizedBox(width: spacing.sm),
              Expanded(
                child: second != null
                    ? AdminQuickActionTile(
                        icon: second.icon,
                        title: second.title,
                        badgeText: second.badge,
                        highlight: second.highlight,
                        onTap: () => context.push(second.route),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}
