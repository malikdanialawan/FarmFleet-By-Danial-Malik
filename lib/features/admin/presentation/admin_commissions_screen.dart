import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/admin/data/admin_repository.dart';
import 'package:farmfleet/features/admin/presentation/admin_guard.dart';
import 'package:farmfleet/features/admin/presentation/admin_providers.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdminCommissionsScreen extends ConsumerStatefulWidget {
  const AdminCommissionsScreen({super.key});

  @override
  ConsumerState<AdminCommissionsScreen> createState() =>
      _AdminCommissionsScreenState();
}

class _AdminCommissionsScreenState
    extends ConsumerState<AdminCommissionsScreen> {
  final List<Booking> _bookings = <Booking>[];
  Paged<Booking>? _lastPage;
  AdminMonthlyRevenue? _revenue;
  bool _loading = true;
  bool _loadingMore = false;
  bool _busy = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _loadFirst();
  }

  Future<void> _loadFirst() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(adminRepositoryProvider);
      final results = await Future.wait<Object>(<Future<Object>>[
        repo.listUnpaidCompletedBookings(),
        repo.fetchMonthlyRevenueEstimate(),
      ]);
      if (!mounted) return;
      final page = results[0] as Paged<Booking>;
      final rev = results[1] as AdminMonthlyRevenue;
      setState(() {
        _bookings
          ..clear()
          ..addAll(page.items);
        _lastPage = page;
        _revenue = rev;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _lastPage == null || !_lastPage!.hasMore) return;
    setState(() => _loadingMore = true);
    try {
      final next = await ref
          .read(adminRepositoryProvider)
          .listUnpaidCompletedBookings(previousPage: _lastPage);
      if (!mounted) return;
      setState(() {
        _bookings.addAll(next.items);
        _lastPage = next;
        _loadingMore = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _markPaid(List<Booking> ownerBookings) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final ids = ownerBookings.map((b) => b.id).toList(growable: false);
      await ref.read(adminRepositoryProvider).markCommissionsPaid(ids);
      await _loadFirst();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.adminSavedMessage)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.actionFailedError)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    // Group unpaid completed bookings by ownerId on the client.
    final grouped = <String, List<Booking>>{};
    for (final b in _bookings) {
      grouped.putIfAbsent(b.ownerId, () => <Booking>[]).add(b);
    }
    final ownerEntries = grouped.entries.toList(growable: false);

    return AdminGuard(
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.adminCommissions)),
        body: _loading
            ? Padding(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                child: const SkeletonLoader(itemCount: 3),
              )
            : _error != null
            ? ErrorState(message: l10n.actionFailedError, onRetry: _loadFirst)
            : RefreshIndicator(
                onRefresh: _loadFirst,
                child: ListView(
                  padding: EdgeInsetsDirectional.all(spacing.lg),
                  children: <Widget>[
                    if (_revenue != null) ...<Widget>[
                      AppCard(
                        backgroundColor: colors.primaryContainer,
                        borderColor: colors.primary,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.adminMonthlyRevenueTitle,
                              style: textStyles.titleMedium?.copyWith(
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                            SizedBox(height: spacing.xs),
                            Text(
                              AppFormatters.formatPkr(_revenue!.total),
                              style: textStyles.headlineSmall?.copyWith(
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                            SizedBox(height: spacing.xs),
                            Text(
                              l10n.adminMonthlyRevenueBreakdown(
                                AppFormatters.formatPkr(
                                  _revenue!.approvedPlansTotal,
                                ),
                                AppFormatters.formatPkr(
                                  _revenue!.paidCommissionsTotal,
                                ),
                              ),
                              style: textStyles.bodySmall?.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: spacing.lg),
                    ],
                    if (ownerEntries.isEmpty)
                      EmptyState(
                        icon: Icons.check_circle_outline_rounded,
                        message: l10n.adminNoUnpaidCommissions,
                      )
                    else
                      for (final entry in ownerEntries) ...<Widget>[
                        Builder(
                          builder: (context) {
                            final list = entry.value;
                            final ownerName = list.first.ownerName.isEmpty
                                ? entry.key
                                : list.first.ownerName;
                            final totalOwed = list.fold<int>(
                              0,
                              (acc, b) => acc + b.commissionAmount,
                            );
                            return AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          ownerName,
                                          style: textStyles.titleMedium,
                                        ),
                                      ),
                                      Text(
                                        AppFormatters.formatPkr(totalOwed),
                                        style: textStyles.titleMedium?.copyWith(
                                          color: colors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: spacing.xs),
                                  Text(
                                    '${list.length} ${l10n.adminBookings} · ${entry.key}',
                                    style: textStyles.bodySmall?.copyWith(
                                      color: colors.textMuted,
                                    ),
                                  ),
                                  SizedBox(height: spacing.md),
                                  AppButton.primary(
                                    label: l10n.adminMarkPaidAction,
                                    isExpanded: true,
                                    isLoading: _busy,
                                    onPressed: () => _markPaid(list),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        SizedBox(height: spacing.md),
                      ],
                    if (_lastPage?.hasMore == true)
                      AppButton.secondary(
                        label: l10n.loadMoreAction,
                        isLoading: _loadingMore,
                        onPressed: _loadMore,
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
