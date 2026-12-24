import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:farmfleet/features/bookings/presentation/booking_ui_helpers.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class RenterBookingsScreen extends ConsumerWidget {
  const RenterBookingsScreen({super.key});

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
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            HeroHeader(
              compact: true,
              height: 180,
              title: l10n.myBookingsTitle,
              backgroundAssetPath: 'assets/images/welcome_2.jpg',
            ),
            DecoratedBox(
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
                  Tab(text: l10n.tabActive),
                  Tab(text: l10n.tabCompleted),
                  Tab(text: l10n.tabCancelled),
                ],
              ),
            ),
            Expanded(
              child: SafeArea(
                top: false,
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
                          _RenterBookingsTabList(
                            renterId: uid,
                            statuses: const <BookingStatus>[
                              BookingStatus.requested,
                              BookingStatus.accepted,
                              BookingStatus.ongoing,
                              BookingStatus.returnedPending,
                            ],
                          ),
                          _RenterBookingsTabList(
                            renterId: uid,
                            statuses: const <BookingStatus>[
                              BookingStatus.completed,
                            ],
                          ),
                          _RenterBookingsTabList(
                            renterId: uid,
                            statuses: const <BookingStatus>[
                              BookingStatus.cancelled,
                              BookingStatus.rejected,
                            ],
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
      ),
    );
  }
}

class _RenterBookingsTabList extends ConsumerStatefulWidget {
  const _RenterBookingsTabList({
    required this.renterId,
    required this.statuses,
  });

  final String renterId;
  final List<BookingStatus> statuses;

  @override
  ConsumerState<_RenterBookingsTabList> createState() =>
      _RenterBookingsTabListState();
}

class _RenterBookingsTabListState
    extends ConsumerState<_RenterBookingsTabList> {
  Paged<Booking> _paged = const Paged<Booking>.empty();
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasError = false;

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
      final page = await ref.read(bookingRepositoryProvider).listForRenter(
        renterId: widget.renterId,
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
      final next = await ref.read(bookingRepositoryProvider).listForRenter(
        renterId: widget.renterId,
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
        icon: Icons.calendar_today_rounded,
        title: l10n.emptyBookingsTitle,
        message: l10n.emptyBookingsFriendly,
      );
    }

    return FurrowRefreshIndicator(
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
          return BookingListCard(
            booking: b,
            isOwnerView: false,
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
