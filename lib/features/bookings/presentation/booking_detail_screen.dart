import 'package:cached_network_image/cached_network_image.dart';
import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/services/local_notification_service.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/auth/presentation/widgets/inline_alert_banner.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:farmfleet/features/bookings/presentation/booking_payment_section.dart';
import 'package:farmfleet/features/bookings/presentation/booking_ui_helpers.dart';
import 'package:farmfleet/features/bookings/presentation/dispute_form_sheet.dart';
import 'package:farmfleet/features/reviews/presentation/booking_review_section.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Allowed real-time listener on the currently open booking detail document (Rule 4).
final bookingDetailStreamProvider = StreamProvider.autoDispose
    .family<Booking?, String>((ref, bookingId) {
      return ref.watch(bookingRepositoryProvider).watchBooking(bookingId);
    });

class BookingDetailScreen extends ConsumerStatefulWidget {
  const BookingDetailScreen({
    required this.bookingId,
    super.key,
  });

  final String bookingId;

  @override
  ConsumerState<BookingDetailScreen> createState() =>
      _BookingDetailScreenState();
}

class _BookingDetailScreenState extends ConsumerState<BookingDetailScreen> {
  bool _isBusy = false;
  String? _errorBanner;

  Future<void> _runAction(Future<void> Function() fn) async {
    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _errorBanner = null;
    });
    try {
      await fn();
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorBanner = AppLocalizations.of(context).actionFailedError;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  Future<void> _acceptByOwner(Booking b) async {
    final l10n = AppLocalizations.of(context);
    final ownerUser = ref.read(currentUserDocProvider).value;
    final phone = await BookingUiHelpers.resolveOrPromptPhone(
      context: context,
      authRepository: ref.read(authRepositoryProvider),
      uid: b.ownerId,
    );
    if (phone == null || !mounted) return;

    await _runAction(() async {
      await ref.read(bookingRepositoryProvider).acceptByOwner(
        bookingId: b.id,
        ownerId: b.ownerId,
        renterId: b.renterId,
        equipmentId: b.equipmentId,
        startDate: b.startDate,
        endDate: b.endDate,
        ownerPhone: phone,
        notificationTitle: l10n.notifTitleBookingAccepted,
        notificationBody: l10n.notifBodyBookingAccepted(
          ownerUser?.name ?? b.ownerName,
          b.equipmentTitle,
          b.referenceId,
        ),
      );
      await ref.read(localNotificationServiceProvider).schedule24hBeforeStart(
        bookingId: b.id,
        startDate: b.startDate,
        title: l10n.reminderStartTomorrowTitle,
        body: l10n.reminderStartTomorrowBody(
          b.equipmentTitle,
          b.referenceId,
          AppFormatters.formatDate(b.startDate),
        ),
        prefs: ref.read(sharedPreferencesProvider),
      );
    });
  }

  Future<void> _rejectByOwner(Booking b) async {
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

    await _runAction(() async {
      await ref.read(bookingRepositoryProvider).rejectByOwner(
        bookingId: b.id,
        ownerId: b.ownerId,
        renterId: b.renterId,
        rejectReason: reason,
        notificationTitle: l10n.notifTitleBookingRejected,
        notificationBody: l10n.notifBodyBookingRejected(
          b.equipmentTitle,
          reason,
        ),
      );
    });
  }

  Future<void> _cancelByRenter(Booking b) async {
    final l10n = AppLocalizations.of(context);
    final reason = await BookingUiHelpers.promptReasonSheet(
      context: context,
      title: l10n.cancelReasonTitle,
      label: l10n.cancelReasonOptionalLabel,
      hint: '',
      confirmLabel: l10n.cancelBookingAction,
      isRequired: false,
    );
    if (reason == null || !mounted) return;

    await _runAction(() async {
      await ref.read(bookingRepositoryProvider).cancelByRenter(
        bookingId: b.id,
        renterId: b.renterId,
        ownerId: b.ownerId,
        cancelReason: reason,
        notificationTitle: l10n.notifTitleBookingCancelled,
        notificationBody: l10n.notifBodyBookingCancelled(
          b.referenceId,
          b.equipmentTitle,
        ),
      );
    });
  }

  Future<void> _cancelByOwner(Booking b) async {
    final l10n = AppLocalizations.of(context);
    final reason = await BookingUiHelpers.promptReasonSheet(
      context: context,
      title: l10n.cancelReasonTitle,
      label: l10n.rejectReasonLabel,
      hint: l10n.rejectReasonHint,
      confirmLabel: l10n.cancelBookingAction,
      isRequired: true,
    );
    if (reason == null || reason.isEmpty || !mounted) return;

    await _runAction(() async {
      await ref.read(bookingRepositoryProvider).cancelByOwner(
        bookingId: b.id,
        ownerId: b.ownerId,
        renterId: b.renterId,
        cancelReason: reason,
        notificationTitle: l10n.notifTitleBookingCancelled,
        notificationBody: l10n.notifBodyBookingCancelled(
          b.referenceId,
          b.equipmentTitle,
        ),
      );
    });
  }

  Future<void> _startByOwner(Booking b) async {
    final l10n = AppLocalizations.of(context);
    await _runAction(() async {
      await ref.read(bookingRepositoryProvider).startByOwner(
        bookingId: b.id,
        ownerId: b.ownerId,
        renterId: b.renterId,
        notificationTitle: l10n.notifTitleBookingStarted,
        notificationBody: l10n.notifBodyBookingStarted(
          b.referenceId,
          b.equipmentTitle,
        ),
      );
    });
  }

  Future<void> _markReturnedByOwner(Booking b) async {
    final l10n = AppLocalizations.of(context);
    await _runAction(() async {
      await ref.read(bookingRepositoryProvider).markReturnedByOwner(
        bookingId: b.id,
        ownerId: b.ownerId,
        renterId: b.renterId,
        notificationTitle: l10n.notifTitleBookingReturned,
        notificationBody: l10n.notifBodyBookingReturned(
          b.equipmentTitle,
          b.referenceId,
        ),
      );
    });
  }

  Future<void> _completeByRenter(Booking b) async {
    final l10n = AppLocalizations.of(context);
    await _runAction(() async {
      await ref.read(bookingRepositoryProvider).completeByRenter(
        bookingId: b.id,
        renterId: b.renterId,
        ownerId: b.ownerId,
        notificationTitle: l10n.notifTitleBookingCompleted,
        notificationBody: l10n.notifBodyBookingCompleted(
          b.equipmentTitle,
          b.referenceId,
        ),
      );
    });
  }

  Future<void> _shareRenterPhone(Booking b) async {
    final phone = await BookingUiHelpers.resolveOrPromptPhone(
      context: context,
      authRepository: ref.read(authRepositoryProvider),
      uid: b.renterId,
    );
    if (phone == null || !mounted) return;

    await _runAction(() async {
      await ref.read(bookingRepositoryProvider).shareRenterPhone(
        bookingId: b.id,
        renterPhone: phone,
      );
    });
  }

  String _paymentMethodLabel(PaymentMethod m, AppLocalizations l10n) {
    return switch (m) {
      PaymentMethod.cash => l10n.paymentCash,
      PaymentMethod.jazzcash => l10n.paymentJazzCash,
      PaymentMethod.easypaisa => l10n.paymentEasypaisa,
      PaymentMethod.bank => l10n.paymentBank,
    };
  }

  String _rateBasisLabel(RateBasis r, AppLocalizations l10n) {
    return switch (r) {
      RateBasis.day => l10n.rateBasisDay,
      RateBasis.acre => l10n.rateBasisAcre,
      RateBasis.hour => l10n.rateBasisHour,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    final currentUid = ref.watch(authStateProvider).value?.uid;
    final bookingAsync = ref.watch(
      bookingDetailStreamProvider(widget.bookingId),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.bookingDetailTitle),
      ),
      body: SafeArea(
        child: bookingAsync.when(
          loading: () => SingleChildScrollView(
            padding: EdgeInsetsDirectional.all(spacing.lg),
            child: const SkeletonLoader(itemCount: 3),
          ),
          error: (_, _) => ErrorState(
            message: l10n.actionFailedError,
            onRetry: () => ref.invalidate(
              bookingDetailStreamProvider(widget.bookingId),
            ),
          ),
          data: (booking) {
            if (booking == null) {
              return EmptyState(
                icon: Icons.assignment_late_outlined,
                title: l10n.bookingNotFoundTitle,
                message: l10n.emptyBookingsMessage,
              );
            }

            final isOwner = currentUid == booking.ownerId;
            final isRenter = currentUid == booking.renterId;
            final late = BookingUiHelpers.isLate(booking);
            final isPostAccept =
                booking.status == BookingStatus.accepted ||
                booking.status == BookingStatus.ongoing ||
                booking.status == BookingStatus.returnedPending ||
                booking.status == BookingStatus.completed;

            return SingleChildScrollView(
              padding: EdgeInsetsDirectional.all(spacing.lg),
              child: Align(
                alignment: AlignmentDirectional.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const OfflineBanner(),
                      if (_errorBanner != null) ...<Widget>[
                        InlineAlertBanner(message: _errorBanner!),
                        SizedBox(height: spacing.md),
                      ],

                      // Machine & Status summary card
                      AccentEdge(
                        tone: late
                            ? AccentEdgeTone.alert
                            : switch (booking.status) {
                                BookingStatus.requested =>
                                  AccentEdgeTone.featured,
                                BookingStatus.accepted ||
                                BookingStatus.ongoing =>
                                  AccentEdgeTone.info,
                                BookingStatus.returnedPending =>
                                  AccentEdgeTone.alert,
                                BookingStatus.completed =>
                                  AccentEdgeTone.normal,
                                BookingStatus.rejected ||
                                BookingStatus.cancelled =>
                                  AccentEdgeTone.neutral,
                              },
                        onTap: booking.equipmentId.isNotEmpty
                            ? () => context.push(
                                '/equipment/${booking.equipmentId}',
                              )
                            : null,
                        child: Row(
                          children: <Widget>[
                            ClipRRect(
                              borderRadius: sizes.cardBorderRadius,
                              child: ColoredBox(
                                color: colors.surfaceSubtle,
                                child: SizedBox(
                                  width: 72,
                                  height: 72,
                                  child: booking.equipmentPhoto.isNotEmpty
                                      ? CachedNetworkImage(
                                          imageUrl: booking.equipmentPhoto,
                                          fit: BoxFit.cover,
                                          errorWidget: (_, _, _) => Icon(
                                            Icons.agriculture_rounded,
                                            size: sizes.iconLg,
                                            color: colors.textMuted,
                                          ),
                                        )
                                      : Icon(
                                          Icons.agriculture_rounded,
                                          size: sizes.iconLg,
                                          color: colors.textMuted,
                                        ),
                                ),
                              ),
                            ),
                            SizedBox(width: spacing.md),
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
                                        label: BookingUiHelpers.statusLabel(
                                          booking.status,
                                          l10n,
                                        ),
                                        variant: BookingUiHelpers.statusVariant(
                                          booking.status,
                                        ),
                                      ),
                                      PaymentStatusPill(
                                        status: booking.paymentStatus,
                                      ),
                                      if (late)
                                        StatusPill(
                                          label: l10n.bookingLatePill,
                                          variant: StatusPillVariant.ochre,
                                          icon: Icons.schedule_rounded,
                                        ),
                                    ],
                                  ),
                                  SizedBox(height: spacing.xs),
                                  Text(
                                    booking.equipmentTitle,
                                    style: textStyles.titleMedium,
                                  ),
                                  SizedBox(height: spacing.xs),
                                  Text(
                                    '${l10n.referenceIdLabel}: ${booking.referenceId}',
                                    textDirection: TextDirection.ltr,
                                    style: textStyles.bodySmall?.copyWith(
                                      color: colors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: sizes.iconLg,
                              color: colors.textMuted,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: spacing.lg),

                      // Vertical timeline card
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.bookingTimelineHeading,
                              style: textStyles.titleMedium,
                            ),
                            SizedBox(height: spacing.md),
                            _BookingVerticalTimeline(booking: booking),
                          ],
                        ),
                      ),
                      SizedBox(height: spacing.lg),

                      // Contact card (post-acceptance phone sharing + Call/WhatsApp)
                      if (isPostAccept) ...<Widget>[
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Text(
                                l10n.contactPartyHeading,
                                style: textStyles.titleMedium,
                              ),
                              SizedBox(height: spacing.md),
                              if (booking.ownerPhone != null &&
                                  booking.ownerPhone!.trim().isNotEmpty) ...<
                                Widget
                              >[
                                _ContactPhoneRow(
                                  label:
                                      '${l10n.ownerContactLabel} (${booking.ownerName})',
                                  phone: booking.ownerPhone!.trim(),
                                ),
                                SizedBox(height: spacing.md),
                              ],
                              if (booking.renterPhone != null &&
                                  booking.renterPhone!.trim().isNotEmpty)
                                _ContactPhoneRow(
                                  label:
                                      '${l10n.renterContactLabel} (${booking.renterName})',
                                  phone: booking.renterPhone!.trim(),
                                )
                              else if (isRenter &&
                                  (booking.status == BookingStatus.accepted ||
                                      booking.status == BookingStatus.ongoing))
                                AppButton.secondary(
                                  label: l10n.shareMyPhoneAction,
                                  icon: Icons.phone_outlined,
                                  isLoading: _isBusy,
                                  onPressed: () => _shareRenterPhone(booking),
                                )
                              else if (isOwner)
                                Text(
                                  l10n.renterPhoneNotSharedYet,
                                  style: textStyles.bodyMedium?.copyWith(
                                    color: colors.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        SizedBox(height: spacing.lg),
                      ],

                      BookingPaymentSection(
                        booking: booking,
                        isOwner: isOwner,
                        isRenter: isRenter,
                      ),
                      if (currentUid != null && (isOwner || isRenter))
                        BookingReviewSection(
                          key: ValueKey<String>('rv_${booking.status.name}'),
                          booking: booking,
                          uid: currentUid,
                        ),

                      // Details & pricing summary card
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              l10n.priceBreakdownHeading,
                              style: textStyles.titleMedium,
                            ),
                            SizedBox(height: spacing.md),
                            _DetailKeyValue(
                              label: l10n.bookingDatesLabel,
                              value:
                                  '${AppFormatters.formatDate(booking.startDate)} – ${AppFormatters.formatDate(booking.endDate)} (${l10n.bookingDaysCount(booking.days)})',
                            ),
                            SizedBox(height: spacing.xs),
                            _DetailKeyValue(
                              label: isOwner
                                  ? l10n.renterLabel
                                  : l10n.ownerLabel,
                              value: isOwner
                                  ? booking.renterName
                                  : booking.ownerName,
                            ),
                            SizedBox(height: spacing.xs),
                            _DetailKeyValue(
                              label: l10n.rateBasisLabel,
                              value:
                                  '${_rateBasisLabel(booking.rateBasis, l10n)} × ${booking.quantity}',
                            ),
                            if (booking.withOperator) ...<Widget>[
                              SizedBox(height: spacing.xs),
                              _DetailKeyValue(
                                label: l10n.includeOperatorLabel,
                                value: l10n.availableLabel,
                              ),
                            ],
                            if (booking.transportCost > 0) ...<Widget>[
                              SizedBox(height: spacing.xs),
                              _DetailKeyValue(
                                label: l10n.transportCostRow,
                                value: AppFormatters.formatPkr(
                                  booking.transportCost,
                                ),
                              ),
                            ],
                            if (booking.advanceAmount > 0) ...<Widget>[
                              SizedBox(height: spacing.xs),
                              _DetailKeyValue(
                                label: l10n.advanceDueRow,
                                value: AppFormatters.formatPkr(
                                  booking.advanceAmount,
                                ),
                              ),
                            ],
                            SizedBox(height: spacing.xs),
                            _DetailKeyValue(
                              label: l10n.paymentMethodLabel,
                              value: _paymentMethodLabel(
                                booking.paymentMethod,
                                l10n,
                              ),
                            ),
                            if (booking.pickupNote.trim().isNotEmpty) ...<
                              Widget
                            >[
                              SizedBox(height: spacing.xs),
                              _DetailKeyValue(
                                label: l10n.pickupNoteLabel,
                                value: booking.pickupNote.trim(),
                              ),
                            ],
                            SizedBox(height: spacing.md),
                            Divider(
                              height: sizes.borderWidth,
                              color: colors.borderSubtle,
                            ),
                            SizedBox(height: spacing.md),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(
                                  l10n.totalCostRow,
                                  style: textStyles.titleMedium,
                                ),
                                PriceText(
                                  amount: booking.totalCost,
                                  style: textStyles.titleLarge?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: spacing.xl),

                      // Role-appropriate state machine action buttons
                      ..._buildStateActions(
                        booking: booking,
                        isOwner: isOwner,
                        isRenter: isRenter,
                        l10n: l10n,
                        spacing: spacing,
                      ),
                      if (isOwner || isRenter) ...<Widget>[
                        SizedBox(height: spacing.md),
                        AppButton.secondary(
                          label: l10n.somethingsWrongAction,
                          icon: Icons.report_problem_outlined,
                          isExpanded: true,
                          onPressed: () => showDisputeFormSheet(
                            context: context,
                            bookingId: booking.id,
                          ),
                        ),
                      ],
                      SizedBox(height: spacing.xl),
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

  List<Widget> _buildStateActions({
    required Booking booking,
    required bool isOwner,
    required bool isRenter,
    required AppLocalizations l10n,
    required AppSpacingTokens spacing,
  }) {
    switch (booking.status) {
      case BookingStatus.requested:
        if (isOwner) {
          return <Widget>[
            AccentButton(
              label: l10n.acceptAction,
              isLoading: _isBusy,
              onPressed: () => _acceptByOwner(booking),
            ),
            SizedBox(height: spacing.sm),
            AppButton.secondary(
              label: l10n.rejectAction,
              isExpanded: true,
              isLoading: _isBusy,
              onPressed: () => _rejectByOwner(booking),
            ),
          ];
        }
        if (isRenter) {
          return <Widget>[
            AppButton.secondary(
              label: l10n.cancelBookingAction,
              isExpanded: true,
              isLoading: _isBusy,
              onPressed: () => _cancelByRenter(booking),
            ),
          ];
        }
        return const <Widget>[];

      case BookingStatus.accepted:
        if (isOwner) {
          return <Widget>[
            AccentButton(
              label: l10n.startRentalAction,
              isLoading: _isBusy,
              onPressed: () => _startByOwner(booking),
            ),
            SizedBox(height: spacing.sm),
            AppButton.secondary(
              label: l10n.cancelBookingAction,
              isExpanded: true,
              isLoading: _isBusy,
              onPressed: () => _cancelByOwner(booking),
            ),
          ];
        }
        return const <Widget>[];

      case BookingStatus.ongoing:
        if (isOwner) {
          return <Widget>[
            AccentButton(
              label: l10n.markReturnedAction,
              isLoading: _isBusy,
              onPressed: () => _markReturnedByOwner(booking),
            ),
          ];
        }
        return const <Widget>[];

      case BookingStatus.returnedPending:
        if (isRenter) {
          return <Widget>[
            AccentButton(
              label: l10n.confirmCompleteAction,
              isLoading: _isBusy,
              onPressed: () => _completeByRenter(booking),
            ),
          ];
        }
        if (isOwner) {
          return <Widget>[
            InlineAlertBanner(
              message: l10n.waitingRenterConfirmNote,
              tone: InlineAlertTone.info,
            ),
          ];
        }
        return const <Widget>[];

      case BookingStatus.completed:
      case BookingStatus.rejected:
      case BookingStatus.cancelled:
        return const <Widget>[];
    }
  }
}

class _BookingVerticalTimeline extends StatelessWidget {
  const _BookingVerticalTimeline({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final steps = <({
      String title,
      DateTime? timestamp,
      String? note,
      bool reached,
      bool isNegative,
    })>[
      (
        title: l10n.bookingStatusRequested,
        timestamp: booking.createdAt,
        note: null,
        reached: true,
        isNegative: false,
      ),
    ];

    if (booking.status == BookingStatus.rejected) {
      steps.add((
        title: l10n.bookingStatusRejected,
        timestamp: booking.rejectedAt,
        note: booking.rejectReason,
        reached: true,
        isNegative: true,
      ));
    } else if (booking.status == BookingStatus.cancelled) {
      if (booking.acceptedAt != null) {
        steps.add((
          title: l10n.bookingStatusAccepted,
          timestamp: booking.acceptedAt,
          note: null,
          reached: true,
          isNegative: false,
        ));
      }
      steps.add((
        title: l10n.bookingStatusCancelled,
        timestamp: booking.cancelledAt,
        note: booking.cancelReason,
        reached: true,
        isNegative: true,
      ));
    } else {
      final rank = switch (booking.status) {
        BookingStatus.requested => 0,
        BookingStatus.accepted => 1,
        BookingStatus.ongoing => 2,
        BookingStatus.returnedPending => 3,
        BookingStatus.completed => 4,
        _ => 0,
      };
      steps.addAll(<({
        String title,
        DateTime? timestamp,
        String? note,
        bool reached,
        bool isNegative,
      })>[
        (
          title: l10n.bookingStatusAccepted,
          timestamp: booking.acceptedAt,
          note: null,
          reached: rank >= 1,
          isNegative: false,
        ),
        (
          title: l10n.bookingStatusOngoing,
          timestamp: booking.startedAt,
          note: null,
          reached: rank >= 2,
          isNegative: false,
        ),
        (
          title: l10n.bookingStatusReturnedPending,
          timestamp: booking.returnedAt,
          note: null,
          reached: rank >= 3,
          isNegative: false,
        ),
        (
          title: l10n.bookingStatusCompleted,
          timestamp: booking.completedAt,
          note: null,
          reached: rank >= 4,
          isNegative: false,
        ),
      ]);
    }

    final timelineSteps = <BookingTimelineStep>[];
    final currentIndex = steps.lastIndexWhere((s) => s.reached);
    for (var i = 0; i < steps.length; i++) {
      final s = steps[i];
      final BookingTimelineStepState state;
      if (s.isNegative) {
        state = BookingTimelineStepState.cancelled;
      } else if (!s.reached) {
        state = BookingTimelineStepState.upcoming;
      } else if (i == currentIndex &&
          booking.status != BookingStatus.completed) {
        state = BookingTimelineStepState.current;
      } else {
        state = BookingTimelineStepState.completed;
      }
      final parts = <String>[
        if (s.timestamp != null) AppFormatters.formatDate(s.timestamp!),
        if (s.note != null && s.note!.trim().isNotEmpty) s.note!.trim(),
      ];
      timelineSteps.add(
        BookingTimelineStep(
          title: s.title,
          state: state,
          subtitle: parts.isEmpty ? null : parts.join(' · '),
        ),
      );
    }

    return BookingTimeline(steps: timelineSteps);
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.title,
    required this.timestamp,
    required this.note,
    required this.reached,
    required this.isNegative,
    required this.showConnector,
  });

  final String title;
  final DateTime? timestamp;
  final String? note;
  final bool reached;
  final bool isNegative;
  final bool showConnector;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final dotColor = isNegative
        ? colors.warning
        : (reached ? colors.primary : colors.border);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Column(
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: reached ? dotColor : colors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: dotColor,
                    width: sizes.focusedBorderWidth,
                  ),
                ),
                child: SizedBox(
                  width: sizes.iconMd,
                  height: sizes.iconMd,
                  child: reached
                      ? Icon(
                          isNegative
                              ? Icons.close_rounded
                              : Icons.check_rounded,
                          size: 12,
                          color: colors.onPrimary,
                        )
                      : null,
                ),
              ),
              if (showConnector)
                Expanded(
                  child: ColoredBox(
                    color: reached ? colors.primary : colors.border,
                    child: const SizedBox(width: 2),
                  ),
                ),
            ],
          ),
          SizedBox(width: spacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                bottom: showConnector ? spacing.lg : spacing.zero,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          title,
                          style: textStyles.titleSmall?.copyWith(
                            color: reached
                                ? colors.textPrimary
                                : colors.textMuted,
                          ),
                        ),
                      ),
                      if (timestamp != null)
                        Text(
                          AppFormatters.formatDate(timestamp!),
                          style: textStyles.bodySmall?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                    ],
                  ),
                  if (note != null && note!.trim().isNotEmpty) ...<Widget>[
                    SizedBox(height: spacing.xs),
                    Text(
                      note!.trim(),
                      style: textStyles.bodyMedium?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactPhoneRow extends StatelessWidget {
  const _ContactPhoneRow({
    required this.label,
    required this.phone,
  });

  final String label;
  final String phone;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final textStyles = context.textStyles;
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: textStyles.bodySmall?.copyWith(color: colors.textMuted),
        ),
        SizedBox(height: spacing.xs),
        Text(
          phone,
          textDirection: TextDirection.ltr,
          style: textStyles.titleMedium,
        ),
        SizedBox(height: spacing.sm),
        Row(
          children: <Widget>[
            Expanded(
              child: AppButton.secondary(
                label: l10n.callAction,
                icon: Icons.call_outlined,
                onPressed: () async {
                  final ok = await BookingUiHelpers.launchPhoneCall(phone);
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.launchDialerError)),
                    );
                  }
                },
              ),
            ),
            SizedBox(width: spacing.sm),
            Expanded(
              child: AppButton.primary(
                label: l10n.whatsAppAction,
                icon: Icons.chat_outlined,
                onPressed: () async {
                  final ok = await BookingUiHelpers.launchWhatsAppChat(phone);
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.whatsappLaunchError)),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DetailKeyValue extends StatelessWidget {
  const _DetailKeyValue({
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

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: textStyles.bodyMedium?.copyWith(color: colors.textMuted),
          ),
        ),
        SizedBox(width: spacing.sm),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: textStyles.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
