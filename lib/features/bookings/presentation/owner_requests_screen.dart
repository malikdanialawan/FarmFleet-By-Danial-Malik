import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/services/local_notification_service.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:farmfleet/features/bookings/presentation/booking_ui_helpers.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class OwnerRequestsScreen extends ConsumerWidget {
  const OwnerRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final l10n = AppLocalizations.of(context);
    final uid = ref.watch(authStateProvider).value?.uid;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.navRequests),
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(sizes.minTapTarget),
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
                indicatorColor: colors.primary,
                tabs: <Widget>[
                  Tab(text: l10n.tabPendingRequests),
                  Tab(text: l10n.tabActive),
                  Tab(text: l10n.tabHistory),
                ],
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  spacing.lg,
                  spacing.sm,
                  spacing.lg,
                  spacing.zero,
                ),
                child: const OfflineBanner(),
              ),
              Expanded(
                child: uid == null
                    ? const SizedBox.shrink()
                    : TabBarView(
                        children: <Widget>[
                          _OwnerBookingsTabList(
                            ownerId: uid,
                            statuses: const <BookingStatus>[
                              BookingStatus.requested,
                            ],
                            enableQuickActions: true,
                          ),
                          _OwnerBookingsTabList(
                            ownerId: uid,
                            statuses: const <BookingStatus>[
                              BookingStatus.accepted,
                              BookingStatus.ongoing,
                              BookingStatus.returnedPending,
                            ],
                            enableQuickActions: false,
                          ),
                          _OwnerBookingsTabList(
                            ownerId: uid,
                            statuses: const <BookingStatus>[
                              BookingStatus.completed,
                              BookingStatus.cancelled,
                              BookingStatus.rejected,
                            ],
                            enableQuickActions: false,
                          ),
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

class _OwnerBookingsTabList extends ConsumerStatefulWidget {
  const _OwnerBookingsTabList({
    required this.ownerId,
    required this.statuses,
    required this.enableQuickActions,
  });

  final String ownerId;
  final List<BookingStatus> statuses;
  final bool enableQuickActions;

  @override
  ConsumerState<_OwnerBookingsTabList> createState() =>
      _OwnerBookingsTabListState();
}

class _OwnerBookingsTabListState extends ConsumerState<_OwnerBookingsTabList> {
  Paged<Booking> _paged = const Paged<Booking>.empty();
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasError = false;
  String? _busyBookingId;

  @override
  void initState() {
    super.initState();
    _loadFirst();
  }

  Future<void> _loadFirst() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final page = await ref.read(bookingRepositoryProvider).listForOwner(
        ownerId: widget.ownerId,
        statuses: widget.statuses,
      );
      if (!mounted) return;
      setState(() {
        _paged = page;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || !_paged.hasMore) return;
    setState(() {
      _isLoadingMore = true;
    });
    try {
      final next = await ref.read(bookingRepositoryProvider).listForOwner(
        ownerId: widget.ownerId,
        statuses: widget.statuses,
        previousPage: _paged,
      );
      if (!mounted) return;
      setState(() {
        _paged = next;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _handleAccept(Booking booking) async {
    final l10n = AppLocalizations.of(context);
    final ownerUser = ref.read(currentUserDocProvider).value;
    final phone = await BookingUiHelpers.resolveOrPromptPhone(
      context: context,
      authRepository: ref.read(authRepositoryProvider),
      uid: widget.ownerId,
    );
    if (phone == null || !mounted) return;

    setState(() {
      _busyBookingId = booking.id;
    });
    try {
      await ref.read(bookingRepositoryProvider).acceptByOwner(
        bookingId: booking.id,
        ownerId: booking.ownerId,
        renterId: booking.renterId,
        equipmentId: booking.equipmentId,
        startDate: booking.startDate,
        endDate: booking.endDate,
        ownerPhone: phone,
        notificationTitle: l10n.notifTitleBookingAccepted,
        notificationBody: l10n.notifBodyBookingAccepted(
          ownerUser?.name ?? booking.ownerName,
          booking.equipmentTitle,
          booking.referenceId,
        ),
      );

      // Schedule local reminder 24h before startDate on accept.
      await ref.read(localNotificationServiceProvider).schedule24hBeforeStart(
        bookingId: booking.id,
        startDate: booking.startDate,
        title: l10n.reminderStartTomorrowTitle,
        body: l10n.reminderStartTomorrowBody(
          booking.equipmentTitle,
          booking.referenceId,
          AppFormatters.formatDate(booking.startDate),
        ),
        prefs: ref.read(sharedPreferencesProvider),
      );

      if (mounted) {
        await _loadFirst();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.actionFailedError)),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _busyBookingId = null;
        });
      }
    }
  }

  Future<void> _handleReject(Booking booking) async {
    final l10n = AppLocalizations.of(context);
    final reason = await BookingUiHelpers.promptReasonSheet(
      context: context,
      title: l10n.rejectReasonTitle,
      label: l10n.rejectReasonLabel,
      hint: l10n.rejectReasonHint,
      confirmLabel: l10n.rejectAction,
      isRequired: true,
    );
    if (reason == null || reason.isEmpty || !mounted) return;

    setState(() {
      _busyBookingId = booking.id;
    });
    try {
      await ref.read(bookingRepositoryProvider).rejectByOwner(
        bookingId: booking.id,
        ownerId: booking.ownerId,
        renterId: booking.renterId,
        rejectReason: reason,
        notificationTitle: l10n.notifTitleBookingRejected,
        notificationBody: l10n.notifBodyBookingRejected(
          booking.equipmentTitle,
          reason,
        ),
      );
      if (mounted) {
        await _loadFirst();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.actionFailedError)),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _busyBookingId = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final l10n = AppLocalizations.of(context);

    if (_isLoading) {
      return SingleChildScrollView(
        padding: EdgeInsetsDirectional.all(spacing.lg),
        child: const SkeletonLoader(itemCount: 3),
      );
    }
    if (_hasError) {
      return ErrorState(
        message: l10n.actionFailedError,
        onRetry: _loadFirst,
      );
    }
    if (_paged.items.isEmpty) {
      return EmptyState(
        icon: Icons.assignment_outlined,
        title: widget.enableQuickActions
            ? l10n.emptyRequestsTitle
            : l10n.emptyBookingsTitle,
        message: widget.enableQuickActions
            ? l10n.emptyRequestsMessage
            : l10n.emptyBookingsMessage,
      );
    }

    return RefreshIndicator(
      color: colors.primary,
      onRefresh: _loadFirst,
      child: ListView.separated(
        padding: EdgeInsetsDirectional.all(spacing.lg),
        itemCount: _paged.items.length + (_paged.hasMore ? 1 : 0),
        separatorBuilder: (_, _) => SizedBox(height: spacing.md),
        itemBuilder: (context, index) {
          if (index >= _paged.items.length) {
            return AppButton.secondary(
              label: l10n.loadMoreAction,
              isLoading: _isLoadingMore,
              onPressed: _loadMore,
            );
          }
          final b = _paged.items[index];
          final showQuick =
              widget.enableQuickActions && b.status == BookingStatus.requested;

          return BookingListCard(
            booking: b,
            isOwnerView: true,
            isBusy: _busyBookingId == b.id,
            onAccept: showQuick ? () => _handleAccept(b) : null,
            onReject: showQuick ? () => _handleReject(b) : null,
            onTap: () async {
              await context.push('/bookings/${b.id}');
              if (mounted) {
                _loadFirst();
              }
            },
          );
        },
      ),
    );
  }
}
