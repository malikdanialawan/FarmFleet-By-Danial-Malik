import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/settings/presentation/settings_providers.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

int _net(Booking b) => b.totalCost - b.commissionAmount;

DateTime _doneAt(Booking b) =>
    b.completedAt ?? b.updatedAt ?? b.createdAt ?? b.endDate;

/// Owner dashboard (overview) and earnings, computed client-side from the
/// owner's paginated bookings and machines.
class OwnerDashboardScreen extends ConsumerStatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  ConsumerState<OwnerDashboardScreen> createState() =>
      _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends ConsumerState<OwnerDashboardScreen> {
  Paged<Booking>? _bookings;
  Paged<Equipment>? _machines;
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool moreBookings = false, bool moreMachines = false}) async {
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return;
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      if (moreBookings) {
        _bookings = await ref
            .read(bookingRepositoryProvider)
            .listForOwner(ownerId: uid, previousPage: _bookings);
      } else if (moreMachines) {
        _machines = await ref
            .read(equipmentRepositoryProvider)
            .ownerListings(ownerId: uid, previousPage: _machines);
      } else {
        final r = await Future.wait<Object>(<Future<Object>>[
          ref.read(bookingRepositoryProvider).listForOwner(ownerId: uid),
          ref.read(equipmentRepositoryProvider).ownerListings(ownerId: uid),
        ]);
        _bookings = r[0] as Paged<Booking>;
        _machines = r[1] as Paged<Equipment>;
      }
    } catch (_) {
      _error = true;
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    final plan = ref.watch(effectivePlanProvider);
    final bookings = _bookings?.items ?? const <Booking>[];
    final machines = _machines?.items ?? const <Equipment>[];

    Widget wrap(Widget child) {
      if (_error && _bookings == null) {
        return ErrorState(message: l10n.actionFailedError, onRetry: _load);
      }
      if (_loading && _bookings == null) {
        return Padding(
          padding: EdgeInsetsDirectional.all(spacing.lg),
          child: const SkeletonLoader(itemCount: 3),
        );
      }
      return child;
    }

    final completedCount =
        bookings.where((b) => b.status == BookingStatus.completed).length;
    final totalViews = machines.fold<int>(0, (s, e) => s + e.viewCount);
    final colors = context.colors;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final lowData = ref.watch(lowDataModeProvider);
    final userName =
        (ref.watch(currentUserDocProvider).value?.name.trim() ?? '')
            .split(RegExp(r'\s+'))
            .first;
    final planLabel = switch (plan) {
      UserPlan.pro => l10n.badgePro,
      UserPlan.plus => l10n.badgePlus,
      UserPlan.free => l10n.planFree,
    };

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, _) => <Widget>[
            SliverAppBar(
              pinned: true,
              expandedHeight: 260,
              toolbarHeight: 56,
              backgroundColor: colors.heroGradientStart,
              foregroundColor: colors.heroText,
              systemOverlayStyle: SystemUiOverlayStyle.light,
              title: Text(
                l10n.navDashboard,
                style: textStyles.titleLarge?.copyWith(
                  color: colors.heroText,
                  fontWeight: FontWeight.w800,
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.parallax,
                background: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: AlignmentDirectional.topStart,
                          end: AlignmentDirectional.bottomEnd,
                          colors: <Color>[
                            colors.heroGradientStart,
                            colors.heroGradientEnd,
                          ],
                        ),
                      ),
                    ),
                    if (!lowData)
                      const RepaintBoundary(
                        child: AssetPhoto(
                          assetPath: 'assets/images/hero_harvest.jpg',
                          cacheWidth: 1080,
                        ),
                      ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: AlignmentDirectional.topCenter,
                          end: AlignmentDirectional.bottomCenter,
                          colors: <Color>[
                            colors.brandGreen.withValues(alpha: 0.60),
                            colors.heroGradientEnd.withValues(alpha: 0.88),
                          ],
                        ),
                      ),
                    ),
                    const FurrowPattern(
                      tone: FurrowTone.green,
                      lineCount: 6,
                      opacity: 0.16,
                    ),
                    SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          spacing.lg,
                          56 + spacing.sm,
                          spacing.lg,
                          spacing.md,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    userName.isNotEmpty
                                        ? l10n.homeGreeting(userName)
                                        : l10n.homeGreetingDefault,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textStyles.titleMedium?.copyWith(
                                      color: colors.heroTextMuted,
                                    ),
                                  ),
                                ),
                                SizedBox(width: spacing.sm),
                                StatusPill(
                                  label: planLabel,
                                  variant: plan == UserPlan.free
                                      ? StatusPillVariant.neutral
                                      : StatusPillVariant.ochre,
                                  showDot: false,
                                ),
                              ],
                            ),
                            SizedBox(height: spacing.md),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: StatTile(
                                    onHero: true,
                                    value: '$totalViews',
                                    label: l10n.dashTotalViews,
                                    icon: Icons.visibility_outlined,
                                  ),
                                ),
                                SizedBox(width: spacing.sm),
                                Expanded(
                                  child: StatTile(
                                    onHero: true,
                                    value: '$completedCount',
                                    label: l10n.dashCompleted,
                                    icon: Icons.check_circle_outline_rounded,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: BorderDirectional(
                    bottom: BorderSide(
                      color: colors.border,
                      width: sizes.borderWidth,
                    ),
                  ),
                ),
                child: TabBar(
                  labelColor: colors.primary,
                  unselectedLabelColor: colors.textMuted,
                  indicatorColor: colors.accent,
                  tabs: <Widget>[
                    Tab(text: l10n.dashTabOverview),
                    Tab(text: l10n.dashTabEarnings),
                  ],
                ),
              ),
            ),
          ],
          body: TabBarView(
            children: <Widget>[
              wrap(
                _Overview(
                  plan: plan,
                  bookings: bookings,
                  machines: machines,
                  loading: _loading,
                  moreBookings: _bookings?.hasMore ?? false,
                  moreMachines: _machines?.hasMore ?? false,
                  onMoreBookings: () => _load(moreBookings: true),
                  onMoreMachines: () => _load(moreMachines: true),
                ),
              ),
              wrap(
                _Earnings(
                  bookings: bookings,
                  loading: _loading,
                  hasMore: _bookings?.hasMore ?? false,
                  onMore: () => _load(moreBookings: true),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return StatTile(
      value: value,
      label: label,
      icon: Icons.insights_outlined,
    );
  }
}

class _LockCard extends StatelessWidget {
  const _LockCard({required this.title, required this.message});
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final spacing = context.spacing;
    return AccentEdge(
      tone: AccentEdgeTone.featured,
      backgroundColor: colors.accentContainer,
      borderColor: colors.accentBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.lock_outline_rounded, color: colors.onAccentContainer),
              SizedBox(width: spacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: context.textStyles.titleMedium?.copyWith(
                    color: colors.onAccentContainer,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: spacing.xs),
          Text(
            message,
            style: context.textStyles.bodyMedium?.copyWith(
              color: colors.onAccentContainer,
            ),
          ),
          SizedBox(height: spacing.md),
          AccentButton(
            label: l10n.dashUpgradeAction,
            trailingArrow: true,
            onPressed: () => context.push('/plans'),
          ),
        ],
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({
    required this.plan,
    required this.bookings,
    required this.machines,
    required this.loading,
    required this.moreBookings,
    required this.moreMachines,
    required this.onMoreBookings,
    required this.onMoreMachines,
  });

  final UserPlan plan;
  final List<Booking> bookings;
  final List<Equipment> machines;
  final bool loading;
  final bool moreBookings;
  final bool moreMachines;
  final VoidCallback onMoreBookings;
  final VoidCallback onMoreMachines;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    final now = DateTime.now();
    final plus = plan != UserPlan.free;
    final pro = plan == UserPlan.pro;

    final completed =
        bookings.where((b) => b.status == BookingStatus.completed).toList();
    final accepted = bookings.where((b) =>
        b.status == BookingStatus.accepted ||
        b.status == BookingStatus.ongoing ||
        b.status == BookingStatus.returnedPending ||
        b.status == BookingStatus.completed).length;
    final rate = bookings.isEmpty ? 0 : (accepted * 100 / bookings.length).round();
    final month = completed
        .where((b) => _doneAt(b).year == now.year && _doneAt(b).month == now.month)
        .fold<int>(0, (s, b) => s + _net(b));
    final totalViews = machines.fold<int>(0, (s, e) => s + e.viewCount);

    final months = <DateTime>[
      for (var i = 5; i >= 0; i--) DateTime(now.year, now.month - i),
    ];
    final sums = <int>[
      for (final m in months)
        completed
            .where((b) => _doneAt(b).year == m.year && _doneAt(b).month == m.month)
            .fold<int>(0, (s, b) => s + _net(b)),
    ];
    final maxSum = sums.fold<int>(0, (a, b) => b > a ? b : a);

    final byMachine = <String, int>{};
    final titles = <String, String>{};
    for (final b in completed) {
      byMachine[b.equipmentId] = (byMachine[b.equipmentId] ?? 0) + _net(b);
      titles[b.equipmentId] = b.equipmentTitle;
    }
    String? topId;
    byMachine.forEach((k, v) {
      if (topId == null || v > byMachine[topId]!) topId = k;
    });

    return ListView(
      padding: EdgeInsetsDirectional.all(spacing.lg),
      children: <Widget>[
        const OfflineBanner(),
        _Stat(l10n.dashTotalViews, '$totalViews'),
        SizedBox(height: spacing.md),
        SectionHeader(title: l10n.dashViewsPerMachine),
        SizedBox(height: spacing.sm),
        if (machines.isEmpty)
          Text(l10n.dashNoData)
        else
          for (final e in machines)
            Padding(
              padding: EdgeInsetsDirectional.only(bottom: spacing.xs),
              child: Row(
                children: <Widget>[
                  Expanded(child: Text(e.title)),
                  Text('${e.viewCount}', textDirection: TextDirection.ltr),
                ],
              ),
            ),
        if (moreMachines)
          AppButton.text(label: l10n.loadMoreAction, onPressed: onMoreMachines),
        SizedBox(height: spacing.xl),
        if (!plus)
          _LockCard(title: l10n.dashLockedPlus, message: l10n.planBasicAnalytics)
        else ...<Widget>[
          Wrap(
            spacing: spacing.md,
            runSpacing: spacing.md,
            children: <Widget>[
              _sized(context, _Stat(l10n.dashTotalRequests, '${bookings.length}')),
              _sized(context, _Stat(l10n.dashAcceptRate, '$rate%')),
              _sized(context, _Stat(l10n.dashCompleted, '${completed.length}')),
              _sized(context,
                  _Stat(l10n.dashEarningsMonth, AppFormatters.formatPkr(month))),
            ],
          ),
          SizedBox(height: spacing.lg),
          SectionHeader(title: l10n.dashFunnel),
          SizedBox(height: spacing.sm),
          _FunnelRow(l10n.funnelRequested, bookings.length),
          _FunnelRow(l10n.funnelAccepted, accepted),
          _FunnelRow(l10n.funnelCompleted, completed.length),
          if (moreBookings)
            AppButton.text(
              label: l10n.loadMoreAction,
              isLoading: loading,
              onPressed: onMoreBookings,
            ),
          Text(
            l10n.dashLoadedNote,
            style: context.textStyles.bodySmall?.copyWith(
              color: context.colors.textMuted,
            ),
          ),
        ],
        SizedBox(height: spacing.xl),
        if (plus && !pro)
          _LockCard(title: l10n.dashLockedPro, message: l10n.planFullAnalytics)
        else if (pro) ...<Widget>[
          SectionHeader(title: l10n.dashSixMonth),
          SizedBox(height: spacing.sm),
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (var i = 0; i < months.length; i++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: spacing.xs,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            '${(sums[i] / 1000).round()}k',
                            style: context.textStyles.bodySmall,
                          ),
                          SizedBox(height: spacing.xs),
                          Container(
                            height: maxSum == 0 ? 2 : 100 * sums[i] / maxSum + 2,
                            decoration: BoxDecoration(
                              color: context.colors.primary,
                              borderRadius: BorderRadius.circular(
                                context.sizes.radius / 3,
                              ),
                            ),
                          ),
                          SizedBox(height: spacing.xs),
                          Text(
                            DateFormat('MMM', 'en_US').format(months[i]),
                            style: context.textStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: spacing.lg),
          _Stat(
            l10n.dashTopMachine,
            topId == null
                ? l10n.dashNoData
                : '${titles[topId]} · ${AppFormatters.formatPkr(byMachine[topId]!)}',
          ),
        ],
      ],
    );
  }

  Widget _sized(BuildContext context, Widget child) {
    final w = (MediaQuery.sizeOf(context).width - context.spacing.lg * 2 -
            context.spacing.md) /
        2;
    return SizedBox(width: w, child: child);
  }
}

class _FunnelRow extends StatelessWidget {
  const _FunnelRow(this.label, this.value);
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: context.spacing.xs),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label)),
          Text('$value', style: context.textStyles.titleSmall),
        ],
      ),
    );
  }
}

class _Earnings extends StatelessWidget {
  const _Earnings({
    required this.bookings,
    required this.loading,
    required this.hasMore,
    required this.onMore,
  });

  final List<Booking> bookings;
  final bool loading;
  final bool hasMore;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    final done =
        bookings.where((b) => b.status == BookingStatus.completed).toList();
    if (done.isEmpty && !hasMore) {
      return EmptyState(
        icon: Icons.payments_outlined,
        message: l10n.earnEmpty,
      );
    }
    final owed = done
        .where((b) => !b.commissionPaid)
        .fold<int>(0, (s, b) => s + b.commissionAmount);
    return ListView(
      padding: EdgeInsetsDirectional.all(spacing.lg),
      children: <Widget>[
        const OfflineBanner(),
        _Stat(l10n.earnTotalOwed, AppFormatters.formatPkr(owed)),
        SizedBox(height: spacing.md),
        for (final b in done)
          Padding(
            padding: EdgeInsetsDirectional.only(bottom: spacing.sm),
            child: AppCard(
              onTap: () => context.push('/bookings/${b.id}'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(b.equipmentTitle, style: context.textStyles.titleSmall),
                  Text(AppFormatters.formatDate(_doneAt(b))),
                  Text(l10n.earnNet(AppFormatters.formatPkr(_net(b)))),
                  if (!b.commissionPaid)
                    Text(
                      l10n.earnCommissionOwed(
                        AppFormatters.formatPkr(b.commissionAmount),
                      ),
                      style: context.textStyles.bodyMedium?.copyWith(
                        color: context.colors.warning,
                      ),
                    ),
                ],
              ),
            ),
          ),
        if (hasMore)
          AppButton.secondary(
            label: l10n.loadMoreAction,
            isLoading: loading,
            onPressed: onMore,
          ),
      ],
    );
  }
}
