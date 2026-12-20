import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/admin/presentation/admin_guard.dart';
import 'package:farmfleet/features/admin/presentation/admin_providers.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AdminListingsScreen extends ConsumerStatefulWidget {
  const AdminListingsScreen({super.key});

  @override
  ConsumerState<AdminListingsScreen> createState() =>
      _AdminListingsScreenState();
}

class _AdminListingsScreenState extends ConsumerState<AdminListingsScreen> {
  final List<Equipment> _items = <Equipment>[];
  Paged<Equipment>? _lastPage;
  EquipmentStatus? _filterStatus = EquipmentStatus.pending;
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
      final page = await ref
          .read(adminRepositoryProvider)
          .listEquipment(status: _filterStatus);
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(page.items);
        _lastPage = page;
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
      final next = await ref.read(adminRepositoryProvider).listEquipment(
        status: _filterStatus,
        previousPage: _lastPage,
      );
      if (!mounted) return;
      setState(() {
        _items.addAll(next.items);
        _lastPage = next;
        _loadingMore = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _approve(Equipment eq) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(adminRepositoryProvider).approveEquipment(eq.id);
      await _loadFirst();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pause(Equipment eq) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    final note = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.adminPauseListingAction),
        content: AppTextField(
          controller: ctrl,
          label: l10n.adminNoteRequiredLabel,
          maxLines: 3,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              final text = ctrl.text.trim();
              if (text.isEmpty) return;
              Navigator.of(ctx).pop(text);
            },
            child: Text(l10n.adminPauseListingAction),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (note == null || note.isEmpty || !mounted) return;

    setState(() => _busy = true);
    try {
      await ref
          .read(adminRepositoryProvider)
          .pauseEquipment(equipmentId: eq.id, note: note);
      await _loadFirst();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _archive(Equipment eq) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(adminRepositoryProvider).archiveEquipment(eq.id);
      await _loadFirst();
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

    final filters = <EquipmentStatus?>[
      null,
      EquipmentStatus.pending,
      EquipmentStatus.active,
      EquipmentStatus.paused,
      EquipmentStatus.archived,
    ];

    return AdminGuard(
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.adminListings)),
        body: Column(
          children: <Widget>[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: spacing.lg,
                vertical: spacing.sm,
              ),
              child: Row(
                children: <Widget>[
                  for (final status in filters) ...<Widget>[
                    ChoiceChip(
                      label: Text(status?.name ?? l10n.adminFilterAll),
                      selected: _filterStatus == status,
                      onSelected: (_) {
                        setState(() => _filterStatus = status);
                        _loadFirst();
                      },
                    ),
                    SizedBox(width: spacing.xs),
                  ],
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? Padding(
                      padding: EdgeInsetsDirectional.all(spacing.lg),
                      child: const SkeletonLoader(itemCount: 3),
                    )
                  : _error != null
                  ? ErrorState(
                      message: l10n.actionFailedError,
                      onRetry: _loadFirst,
                    )
                  : _items.isEmpty
                  ? EmptyState(
                      icon: Icons.agriculture_outlined,
                      message: l10n.adminNoResults,
                    )
                  : RefreshIndicator(
                      onRefresh: _loadFirst,
                      child: ListView.separated(
                        padding: EdgeInsetsDirectional.all(spacing.lg),
                        itemCount:
                            _items.length +
                            (_lastPage?.hasMore == true ? 1 : 0),
                        separatorBuilder: (_, _) =>
                            SizedBox(height: spacing.md),
                        itemBuilder: (context, index) {
                          if (index >= _items.length) {
                            return AppButton.secondary(
                              label: l10n.loadMoreAction,
                              isLoading: _loadingMore,
                              onPressed: _loadMore,
                            );
                          }
                          final eq = _items[index];
                          return AppCard(
                            onTap: () =>
                                context.push('/equipment/${eq.id}', extra: eq),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        eq.title,
                                        style: textStyles.titleMedium,
                                      ),
                                    ),
                                    StatusPill(
                                      label: eq.status.name.toUpperCase(),
                                      variant: eq.status == EquipmentStatus.active
                                          ? StatusPillVariant.success
                                          : eq.status == EquipmentStatus.pending
                                          ? StatusPillVariant.warning
                                          : StatusPillVariant.neutral,
                                    ),
                                  ],
                                ),
                                SizedBox(height: spacing.xs),
                                Text(
                                  '${eq.city} · ${AppFormatters.formatPkr(eq.ratePerDay)} · ${eq.ownerId}',
                                  style: textStyles.bodySmall?.copyWith(
                                    color: colors.textMuted,
                                  ),
                                ),
                                SizedBox(height: spacing.md),
                                Wrap(
                                  spacing: spacing.sm,
                                  runSpacing: spacing.sm,
                                  children: <Widget>[
                                    if (eq.status == EquipmentStatus.pending)
                                      AppButton.primary(
                                        label: l10n.adminApproveAction,
                                        onPressed: _busy
                                            ? null
                                            : () => _approve(eq),
                                      ),
                                    if (eq.status != EquipmentStatus.paused)
                                      AppButton.secondary(
                                        label: l10n.adminPauseListingAction,
                                        onPressed: _busy
                                            ? null
                                            : () => _pause(eq),
                                      ),
                                    if (eq.status != EquipmentStatus.archived)
                                      AppButton.secondary(
                                        label: l10n.adminArchiveAction,
                                        onPressed: _busy
                                            ? null
                                            : () => _archive(eq),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminBookingsScreen extends ConsumerStatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  ConsumerState<AdminBookingsScreen> createState() =>
      _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends ConsumerState<AdminBookingsScreen> {
  final List<Booking> _items = <Booking>[];
  Paged<Booking>? _lastPage;
  BookingStatus? _filterStatus;
  bool _loading = true;
  bool _loadingMore = false;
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
      final page = await ref
          .read(adminRepositoryProvider)
          .listBookings(status: _filterStatus);
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(page.items);
        _lastPage = page;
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
      final next = await ref.read(adminRepositoryProvider).listBookings(
        status: _filterStatus,
        previousPage: _lastPage,
      );
      if (!mounted) return;
      setState(() {
        _items.addAll(next.items);
        _lastPage = next;
        _loadingMore = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    final filters = <BookingStatus?>[
      null,
      ...BookingStatus.values,
    ];

    return AdminGuard(
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.adminBookings)),
        body: Column(
          children: <Widget>[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: spacing.lg,
                vertical: spacing.sm,
              ),
              child: Row(
                children: <Widget>[
                  for (final status in filters) ...<Widget>[
                    ChoiceChip(
                      label: Text(status?.value ?? l10n.adminFilterAll),
                      selected: _filterStatus == status,
                      onSelected: (_) {
                        setState(() => _filterStatus = status);
                        _loadFirst();
                      },
                    ),
                    SizedBox(width: spacing.xs),
                  ],
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? Padding(
                      padding: EdgeInsetsDirectional.all(spacing.lg),
                      child: const SkeletonLoader(itemCount: 3),
                    )
                  : _error != null
                  ? ErrorState(
                      message: l10n.actionFailedError,
                      onRetry: _loadFirst,
                    )
                  : _items.isEmpty
                  ? EmptyState(
                      icon: Icons.calendar_today_outlined,
                      message: l10n.adminNoResults,
                    )
                  : RefreshIndicator(
                      onRefresh: _loadFirst,
                      child: ListView.separated(
                        padding: EdgeInsetsDirectional.all(spacing.lg),
                        itemCount:
                            _items.length +
                            (_lastPage?.hasMore == true ? 1 : 0),
                        separatorBuilder: (_, _) =>
                            SizedBox(height: spacing.md),
                        itemBuilder: (context, index) {
                          if (index >= _items.length) {
                            return AppButton.secondary(
                              label: l10n.loadMoreAction,
                              isLoading: _loadingMore,
                              onPressed: _loadMore,
                            );
                          }
                          final b = _items[index];
                          return AppCard(
                            onTap: () => context.push('/bookings/${b.id}'),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Text(
                                      b.referenceId,
                                      style: textStyles.titleMedium,
                                    ),
                                    StatusPill(
                                      label: b.status.value.toUpperCase(),
                                      variant: b.status == BookingStatus.completed
                                          ? StatusPillVariant.success
                                          : StatusPillVariant.info,
                                    ),
                                  ],
                                ),
                                SizedBox(height: spacing.xs),
                                Text(
                                  b.equipmentTitle,
                                  style: textStyles.bodyMedium,
                                ),
                                Text(
                                  '${b.renterName} -> ${b.ownerName} · ${AppFormatters.formatPkr(b.totalCost)}',
                                  style: textStyles.bodySmall?.copyWith(
                                    color: colors.textMuted,
                                  ),
                                ),
                                if (b.createdAt != null)
                                  Text(
                                    AppFormatters.formatDate(b.createdAt!),
                                    style: textStyles.bodySmall?.copyWith(
                                      color: colors.textMuted,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
