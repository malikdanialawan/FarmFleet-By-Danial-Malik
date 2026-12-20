import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/utils/booking_pricing.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/auth/presentation/widgets/inline_alert_banner.dart';
import 'package:farmfleet/features/bookings/data/booking_draft_storage.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:farmfleet/features/bookings/presentation/booking_confirmation_screen.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BookingFormScreen extends ConsumerStatefulWidget {
  const BookingFormScreen({
    required this.equipmentId,
    this.initialEquipment,
    super.key,
  });

  final String equipmentId;
  final Equipment? initialEquipment;

  @override
  ConsumerState<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends ConsumerState<BookingFormScreen> {
  final TextEditingController _quantityCtrl = TextEditingController(text: '1');
  final TextEditingController _transportCtrl = TextEditingController(text: '0');
  final TextEditingController _advanceCtrl = TextEditingController(text: '0');
  final TextEditingController _noteCtrl = TextEditingController();

  Equipment? _equipment;
  AppUser? _owner;
  bool _isLoading = true;
  bool _isUnavailable = false;
  bool _hasLoadError = false;
  bool _draftRestored = false;
  bool _isSubmitting = false;

  DateTime? _startDate;
  DateTime? _endDate;
  RateBasis _rateBasis = RateBasis.day;
  bool _withOperator = false;
  PaymentMethod _paymentMethod = PaymentMethod.cash;

  String? _dateError;
  String? _quantityError;
  String? _transportError;
  String? _advanceError;
  String? _noteError;
  String? _submitError;

  Booking? _confirmedBooking;

  @override
  void initState() {
    super.initState();
    _equipment = widget.initialEquipment;
    _restoreDraft();
    _loadData();
  }

  @override
  void dispose() {
    _quantityCtrl.dispose();
    _transportCtrl.dispose();
    _advanceCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  static DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static bool _isDayInRanges(DateTime day, Equipment eq) {
    final target = _dateOnly(day);
    for (final r in eq.blockedRanges) {
      final s = _dateOnly(r.start);
      final e = _dateOnly(r.end);
      if (!target.isBefore(s) && !target.isAfter(e)) {
        return true;
      }
    }
    for (final r in eq.bookedRanges) {
      final s = _dateOnly(r.start);
      final e = _dateOnly(r.end);
      if (!target.isBefore(s) && !target.isAfter(e)) {
        return true;
      }
    }
    return false;
  }

  static bool _hasRangeOverlap(
    DateTime start,
    DateTime end,
    Equipment eq, {
    bool checkBookedOnly = false,
  }) {
    final s = _dateOnly(start);
    final e = _dateOnly(end);
    if (!checkBookedOnly) {
      for (final r in eq.blockedRanges) {
        final rs = _dateOnly(r.start);
        final re = _dateOnly(r.end);
        if (!e.isBefore(rs) && !s.isAfter(re)) {
          return true;
        }
      }
    }
    for (final r in eq.bookedRanges) {
      final rs = _dateOnly(r.start);
      final re = _dateOnly(r.end);
      if (!e.isBefore(rs) && !s.isAfter(re)) {
        return true;
      }
    }
    return false;
  }

  void _restoreDraft() {
    final draft = ref.read(bookingDraftStorageProvider).load(widget.equipmentId);
    if (draft == null) return;
    final today = _dateOnly(DateTime.now());
    final s = draft.startDate != null ? _dateOnly(draft.startDate!) : null;
    final e = draft.endDate != null ? _dateOnly(draft.endDate!) : null;
    if (s != null && !s.isBefore(today)) {
      _startDate = s;
      if (e != null && !e.isBefore(s)) {
        _endDate = e;
      } else {
        _endDate = s;
      }
    }
    _rateBasis = draft.rateBasis;
    if (draft.quantityText.isNotEmpty) {
      _quantityCtrl.text = draft.quantityText;
    }
    _withOperator = draft.withOperator;
    if (draft.transportCostText.isNotEmpty) {
      _transportCtrl.text = draft.transportCostText;
    }
    if (draft.advanceAmountText.isNotEmpty) {
      _advanceCtrl.text = draft.advanceAmountText;
    }
    _paymentMethod = draft.paymentMethod;
    _noteCtrl.text = draft.pickupNote;
    _draftRestored = true;
  }

  void _saveDraft() {
    ref.read(bookingDraftStorageProvider).save(
      widget.equipmentId,
      BookingFormDraft(
        startDateMs: _startDate?.millisecondsSinceEpoch,
        endDateMs: _endDate?.millisecondsSinceEpoch,
        rateBasis: _rateBasis,
        quantityText: _quantityCtrl.text.trim(),
        withOperator: _withOperator,
        transportCostText: _transportCtrl.text.trim(),
        advanceAmountText: _advanceCtrl.text.trim(),
        paymentMethod: _paymentMethod,
        pickupNote: _noteCtrl.text,
      ),
    );
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _hasLoadError = false;
      _isUnavailable = false;
    });
    try {
      final eq = await ref
          .read(equipmentRepositoryProvider)
          .getById(widget.equipmentId);
      if (!mounted) return;
      if (eq == null ||
          eq.status != EquipmentStatus.active ||
          !eq.isAvailable) {
        setState(() {
          _isLoading = false;
          _isUnavailable = true;
        });
        return;
      }
      final owner = await ref
          .read(authRepositoryProvider)
          .getUserById(eq.ownerId);
      if (!mounted) return;
      if (owner == null) {
        setState(() {
          _isLoading = false;
          _hasLoadError = true;
        });
        return;
      }

      // Reconcile restored draft options against equipment capabilities.
      var basis = _rateBasis;
      if (basis == RateBasis.acre &&
          (eq.ratePerAcre == null || eq.ratePerAcre! <= 0)) {
        basis = RateBasis.day;
      } else if (basis == RateBasis.hour &&
          (eq.ratePerHour == null || eq.ratePerHour! <= 0)) {
        basis = RateBasis.day;
      }

      setState(() {
        _equipment = eq;
        _owner = owner;
        _rateBasis = basis;
        if (!eq.operatorAvailable) {
          _withOperator = false;
        }
        _isLoading = false;
      });
    } on FirebaseException catch (e) {
      if (!mounted) return;
      if (e.code == 'permission-denied' || e.code == 'not-found') {
        setState(() {
          _isLoading = false;
          _isUnavailable = true;
        });
        return;
      }
      setState(() {
        _isLoading = false;
        _hasLoadError = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasLoadError = true;
      });
    }
  }

  int get _days {
    if (_startDate == null || _endDate == null) return 1;
    final diff = _dateOnly(_endDate!).difference(_dateOnly(_startDate!)).inDays;
    return (diff + 1).clamp(1, 90);
  }

  num get _effectiveQuantity {
    if (_rateBasis == RateBasis.day) {
      return _days;
    }
    final parsed = num.tryParse(_quantityCtrl.text.trim());
    return (parsed != null && parsed > 0) ? parsed : 0;
  }

  int get _transportCost {
    final parsed = int.tryParse(_transportCtrl.text.trim());
    return (parsed != null && parsed >= 0) ? parsed : 0;
  }

  int get _advanceAmount {
    final parsed = int.tryParse(_advanceCtrl.text.trim());
    return (parsed != null && parsed >= 0) ? parsed : 0;
  }

  int _computePreviewTotal(Equipment eq) {
    final qty = _effectiveQuantity;
    if (qty <= 0) return 0;
    final safeTransport = _transportCost.clamp(0, 100000);
    return computeBookingTotal(
      rateBasis: _rateBasis,
      ratePerDay: eq.ratePerDay,
      ratePerAcre: eq.ratePerAcre,
      ratePerHour: eq.ratePerHour,
      quantity: qty,
      days: _days,
      transportCost: safeTransport,
      withOperator: eq.operatorAvailable && _withOperator,
      operatorFeePerDay: eq.operatorFeePerDay,
    );
  }

  DateTime? _findFirstAvailableFrom(DateTime from, DateTime max, Equipment eq) {
    var cursor = _dateOnly(from);
    final limit = _dateOnly(max);
    while (!cursor.isAfter(limit)) {
      if (!_isDayInRanges(cursor, eq)) {
        return cursor;
      }
      cursor = cursor.add(const Duration(days: 1));
    }
    return null;
  }

  Future<void> _pickDates(Equipment eq) async {
    final l10n = AppLocalizations.of(context);
    final today = _dateOnly(DateTime.now());
    final horizon = today.add(const Duration(days: 365));

    final initialStartCandidate =
        (_startDate != null &&
            !_startDate!.isBefore(today) &&
            !_isDayInRanges(_startDate!, eq))
        ? _startDate!
        : _findFirstAvailableFrom(today, horizon, eq);

    if (initialStartCandidate == null) {
      setState(() {
        _dateError = l10n.datesUnavailableOverlapError;
      });
      return;
    }

    final pickedStart = await showDatePicker(
      context: context,
      initialDate: initialStartCandidate,
      firstDate: today,
      lastDate: horizon,
      selectableDayPredicate: (day) => !_isDayInRanges(day, eq),
    );
    if (pickedStart == null || !mounted) return;

    final normalizedStart = _dateOnly(pickedStart);
    // Cap end date before the next blocked/booked day so ranges never cross unavailable dates.
    var maxAllowedEnd = normalizedStart.add(const Duration(days: 89));
    if (maxAllowedEnd.isAfter(horizon)) {
      maxAllowedEnd = horizon;
    }
    var scan = normalizedStart.add(const Duration(days: 1));
    while (!scan.isAfter(maxAllowedEnd)) {
      if (_isDayInRanges(scan, eq)) {
        maxAllowedEnd = scan.subtract(const Duration(days: 1));
        break;
      }
      scan = scan.add(const Duration(days: 1));
    }

    final initialEnd =
        (_endDate != null &&
            !_endDate!.isBefore(normalizedStart) &&
            !_endDate!.isAfter(maxAllowedEnd))
        ? _dateOnly(_endDate!)
        : normalizedStart;

    final pickedEnd = await showDatePicker(
      context: context,
      initialDate: initialEnd,
      firstDate: normalizedStart,
      lastDate: maxAllowedEnd,
      selectableDayPredicate: (day) => !_isDayInRanges(day, eq),
    );
    if (!mounted) return;

    final normalizedEnd = pickedEnd != null
        ? _dateOnly(pickedEnd)
        : normalizedStart;

    setState(() {
      _startDate = normalizedStart;
      _endDate = normalizedEnd;
      _dateError = null;
      _submitError = null;
    });
    _saveDraft();
  }

  Future<void> _handleSubmit() async {
    final l10n = AppLocalizations.of(context);
    final eq = _equipment;
    final currentUser = ref.read(currentUserDocProvider).value;
    if (eq == null || currentUser == null || _isSubmitting) return;

    String? dateErr;
    String? qtyErr;
    String? transportErr;
    String? advanceErr;
    String? noteErr;

    if (_startDate == null || _endDate == null) {
      dateErr = l10n.datesRequiredError;
    } else {
      final daysCount =
          _dateOnly(_endDate!).difference(_dateOnly(_startDate!)).inDays + 1;
      if (daysCount < 1 || daysCount > 90) {
        dateErr = l10n.datesMaxDaysError;
      } else if (_hasRangeOverlap(_startDate!, _endDate!, eq)) {
        dateErr = l10n.datesUnavailableOverlapError;
      }
    }

    if (_rateBasis != RateBasis.day && _effectiveQuantity <= 0) {
      qtyErr = l10n.quantityError;
    }

    final rawTransport = _transportCtrl.text.trim();
    final parsedTransport = rawTransport.isEmpty
        ? 0
        : int.tryParse(rawTransport);
    if (parsedTransport == null ||
        parsedTransport < 0 ||
        parsedTransport > 100000) {
      transportErr = l10n.transportCostError;
    }

    final totalPreview = _computePreviewTotal(eq);
    final maxAdvance = (totalPreview * 0.5).floor();
    final rawAdvance = _advanceCtrl.text.trim();
    final parsedAdvance = rawAdvance.isEmpty ? 0 : int.tryParse(rawAdvance);
    if (parsedAdvance == null ||
        parsedAdvance < 0 ||
        parsedAdvance > totalPreview * 0.5) {
      advanceErr = l10n.advanceAmountError(AppFormatters.formatPkr(maxAdvance));
    }

    if (_noteCtrl.text.trim().length > 200) {
      noteErr = l10n.pickupNoteError;
    }

    setState(() {
      _dateError = dateErr;
      _quantityError = qtyErr;
      _transportError = transportErr;
      _advanceError = advanceErr;
      _noteError = noteErr;
      _submitError = null;
    });

    if (dateErr != null ||
        qtyErr != null ||
        transportErr != null ||
        advanceErr != null ||
        noteErr != null) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Fresh read of equipment & owner right before submit for overlap and commission check.
      final freshEq = await ref
          .read(equipmentRepositoryProvider)
          .getById(eq.id);
      if (freshEq == null ||
          freshEq.status != EquipmentStatus.active ||
          !freshEq.isAvailable) {
        if (!mounted) return;
        setState(() {
          _isSubmitting = false;
          _isUnavailable = true;
        });
        return;
      }

      if (_hasRangeOverlap(_startDate!, _endDate!, freshEq)) {
        if (!mounted) return;
        setState(() {
          _equipment = freshEq;
          _isSubmitting = false;
          _dateError = l10n.datesUnavailableOverlapError;
        });
        return;
      }

      final freshOwner =
          await ref.read(authRepositoryProvider).getUserById(freshEq.ownerId) ??
          _owner;
      if (freshOwner == null) {
        throw StateError('Owner document unavailable');
      }

      final bookingRepo = ref.read(bookingRepositoryProvider);
      final refId = bookingRepo.generateReferenceId();
      final booking = await bookingRepo.create(
        equipment: freshEq,
        owner: freshOwner,
        renterId: currentUser.uid,
        renterName: currentUser.name,
        startDate: _dateOnly(_startDate!),
        endDate: _dateOnly(_endDate!),
        days: _days,
        rateBasis: _rateBasis,
        quantity: _effectiveQuantity,
        withOperator: freshEq.operatorAvailable && _withOperator,
        transportCost: parsedTransport!,
        advanceAmount: parsedAdvance!,
        paymentMethod: _paymentMethod,
        pickupNote: _noteCtrl.text.trim(),
        referenceId: refId,
        notificationTitle: l10n.notifTitleBookingRequest,
        notificationBody: l10n.notifBodyBookingRequest(
          currentUser.name,
          freshEq.title,
          refId,
        ),
      );

      try {
        await ref.read(firebaseAnalyticsProvider).logEvent(
          name: 'booking_requested',
          parameters: <String, Object>{
            'booking_id': booking.id,
            'equipment_id': freshEq.id,
            'rate_basis': _rateBasis.name,
            'days': _days,
            'total_cost': booking.totalCost,
          },
        );
      } catch (_) {}

      await ref.read(bookingDraftStorageProvider).clear(widget.equipmentId);

      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _confirmedBooking = booking;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submitError = l10n.actionFailedError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_confirmedBooking != null) {
      return BookingConfirmationScreen(booking: _confirmedBooking!);
    }

    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    final eq = _equipment;
    final owner = _owner;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.bookMachineTitle),
      ),
      body: SafeArea(
        child: _isLoading
            ? SingleChildScrollView(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                child: const SkeletonLoader(itemCount: 2),
              )
            : _isUnavailable
            ? EmptyState(
                icon: Icons.inventory_2_outlined,
                title: l10n.listingUnavailableTitle,
                message: l10n.listingUnavailableMessage,
              )
            : _hasLoadError || eq == null || owner == null
            ? ErrorState(
                message: l10n.actionFailedError,
                onRetry: _loadData,
              )
            : SingleChildScrollView(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                child: Align(
                  alignment: AlignmentDirectional.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Builder(
                      builder: (context) {
                        final unitRate = resolveUnitRate(
                          rateBasis: _rateBasis,
                          ratePerDay: eq.ratePerDay,
                          ratePerAcre: eq.ratePerAcre,
                          ratePerHour: eq.ratePerHour,
                        );
                        final baseAmount = (unitRate * _effectiveQuantity)
                            .round();
                        final opAmount =
                            (eq.operatorAvailable && _withOperator)
                            ? eq.operatorFeePerDay * _days
                            : 0;
                        final totalCost = _computePreviewTotal(eq);
                        final commission = computeCommission(
                          totalCost: totalCost,
                          ownerPlan: owner.plan,
                          ownerPlanExpiry: owner.planExpiry,
                        );
                        final unavailableRanges =
                            <({DateTime start, DateTime end})>[
                              ...eq.blockedRanges.map(
                                (r) => (start: r.start, end: r.end),
                              ),
                              ...eq.bookedRanges.map(
                                (r) => (start: r.start, end: r.end),
                              ),
                            ];

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            const OfflineBanner(),
                            if (_draftRestored) ...<Widget>[
                              InlineAlertBanner(
                                message: l10n.bookingDraftRestored,
                                tone: InlineAlertTone.info,
                              ),
                              SizedBox(height: spacing.md),
                            ],
                            if (_submitError != null) ...<Widget>[
                              InlineAlertBanner(message: _submitError!),
                              SizedBox(height: spacing.md),
                            ],

                            // Equipment header summary
                            AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    eq.title,
                                    style: textStyles.titleLarge,
                                  ),
                                  SizedBox(height: spacing.xs),
                                  PriceText(
                                    amount: eq.ratePerDay,
                                    unitLabel: l10n.perDay,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: spacing.lg),

                            // Dates selector
                            Text(
                              l10n.bookingDatesLabel,
                              style: textStyles.titleSmall,
                            ),
                            SizedBox(height: spacing.sm),
                            if (unavailableRanges.isNotEmpty) ...<Widget>[
                              Wrap(
                                spacing: spacing.xs,
                                runSpacing: spacing.xs,
                                children: unavailableRanges
                                    .take(6)
                                    .map(
                                      (r) => StatusPill(
                                        label: l10n.dateRangeChipLabel(
                                          AppFormatters.formatDate(r.start),
                                          AppFormatters.formatDate(r.end),
                                        ),
                                        variant: StatusPillVariant.neutral,
                                        icon: Icons.event_busy_outlined,
                                      ),
                                    )
                                    .toList(growable: false),
                              ),
                              SizedBox(height: spacing.sm),
                            ],
                            AppCard(
                              borderColor: _dateError != null
                                  ? colors.error
                                  : colors.border,
                              onTap: () => _pickDates(eq),
                              child: Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.calendar_today_outlined,
                                    size: sizes.iconMd,
                                    color: colors.primary,
                                  ),
                                  SizedBox(width: spacing.md),
                                  Expanded(
                                    child: Text(
                                      (_startDate != null && _endDate != null)
                                          ? '${AppFormatters.formatDate(_startDate!)} – ${AppFormatters.formatDate(_endDate!)} (${l10n.bookingDaysCount(_days)})'
                                          : l10n.selectDatesAction,
                                      style: textStyles.bodyLarge,
                                    ),
                                  ),
                                  Icon(
                                    Icons.edit_calendar_outlined,
                                    size: sizes.iconMd,
                                    color: colors.textMuted,
                                  ),
                                ],
                              ),
                            ),
                            if (_dateError != null) ...<Widget>[
                              SizedBox(height: spacing.xs),
                              Text(
                                _dateError!,
                                style: textStyles.bodySmall?.copyWith(
                                  color: colors.error,
                                ),
                              ),
                            ],
                            SizedBox(height: spacing.lg),

                            // Rate basis selector
                            Text(
                              l10n.rateBasisLabel,
                              style: textStyles.titleSmall,
                            ),
                            SizedBox(height: spacing.sm),
                            Wrap(
                              spacing: spacing.sm,
                              runSpacing: spacing.sm,
                              children: <Widget>[
                                _BasisChoiceChip(
                                  label:
                                      '${l10n.rateBasisDay} (${AppFormatters.formatPkr(eq.ratePerDay)})',
                                  selected: _rateBasis == RateBasis.day,
                                  onSelected: () {
                                    setState(() {
                                      _rateBasis = RateBasis.day;
                                      _quantityError = null;
                                    });
                                    _saveDraft();
                                  },
                                ),
                                if (eq.ratePerAcre != null &&
                                    eq.ratePerAcre! > 0)
                                  _BasisChoiceChip(
                                    label:
                                        '${l10n.rateBasisAcre} (${AppFormatters.formatPkr(eq.ratePerAcre!)})',
                                    selected: _rateBasis == RateBasis.acre,
                                    onSelected: () {
                                      setState(() {
                                        _rateBasis = RateBasis.acre;
                                      });
                                      _saveDraft();
                                    },
                                  ),
                                if (eq.ratePerHour != null &&
                                    eq.ratePerHour! > 0)
                                  _BasisChoiceChip(
                                    label:
                                        '${l10n.rateBasisHour} (${AppFormatters.formatPkr(eq.ratePerHour!)})',
                                    selected: _rateBasis == RateBasis.hour,
                                    onSelected: () {
                                      setState(() {
                                        _rateBasis = RateBasis.hour;
                                      });
                                      _saveDraft();
                                    },
                                  ),
                              ],
                            ),

                            // Quantity field when acre/hour
                            if (_rateBasis != RateBasis.day) ...<Widget>[
                              SizedBox(height: spacing.lg),
                              AppTextField(
                                label: _rateBasis == RateBasis.acre
                                    ? l10n.quantityAcresLabel
                                    : l10n.quantityHoursLabel,
                                controller: _quantityCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                errorText: _quantityError,
                                onChanged: (_) {
                                  setState(() {
                                    _quantityError = null;
                                  });
                                  _saveDraft();
                                },
                              ),
                            ],

                            // Operator switch (if offered)
                            if (eq.operatorAvailable) ...<Widget>[
                              SizedBox(height: spacing.lg),
                              AppCard(
                                padding: EdgeInsetsDirectional.symmetric(
                                  horizontal: spacing.md,
                                  vertical: spacing.xs,
                                ),
                                child: SwitchListTile.adaptive(
                                  contentPadding: EdgeInsetsDirectional.zero,
                                  title: Text(
                                    l10n.includeOperatorLabel,
                                    style: textStyles.bodyLarge,
                                  ),
                                  subtitle: Text(
                                    eq.operatorFeePerDay > 0
                                        ? '+${AppFormatters.formatPkr(eq.operatorFeePerDay)} ${l10n.perDay}'
                                        : l10n.operatorIncludedNote,
                                    style: textStyles.bodySmall?.copyWith(
                                      color: colors.textMuted,
                                    ),
                                  ),
                                  value: _withOperator,
                                  activeTrackColor: colors.primary,
                                  onChanged: (val) {
                                    setState(() {
                                      _withOperator = val;
                                    });
                                    _saveDraft();
                                  },
                                ),
                              ),
                            ],
                            SizedBox(height: spacing.lg),

                            // Transport cost
                            AppTextField(
                              label: l10n.transportCostLabel,
                              controller: _transportCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: <TextInputFormatter>[
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              errorText: _transportError,
                              onChanged: (_) {
                                setState(() {
                                  _transportError = null;
                                });
                                _saveDraft();
                              },
                            ),
                            SizedBox(height: spacing.lg),

                            // Advance amount (max 50% of total)
                            AppTextField(
                              label: l10n.advanceAmountLabel,
                              controller: _advanceCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: <TextInputFormatter>[
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              errorText:
                                  _advanceError ??
                                  (_advanceAmount > totalCost * 0.5
                                      ? l10n.advanceAmountError(
                                          AppFormatters.formatPkr(
                                            (totalCost * 0.5).floor(),
                                          ),
                                        )
                                      : null),
                              onChanged: (_) {
                                setState(() {
                                  _advanceError = null;
                                });
                                _saveDraft();
                              },
                            ),
                            SizedBox(height: spacing.lg),

                            // Payment method
                            Text(
                              l10n.paymentMethodLabel,
                              style: textStyles.titleSmall,
                            ),
                            SizedBox(height: spacing.sm),
                            Wrap(
                              spacing: spacing.sm,
                              runSpacing: spacing.sm,
                              children: PaymentMethod.values
                                  .map((method) {
                                    final label = switch (method) {
                                      PaymentMethod.cash => l10n.paymentCash,
                                      PaymentMethod.jazzcash =>
                                        l10n.paymentJazzCash,
                                      PaymentMethod.easypaisa =>
                                        l10n.paymentEasypaisa,
                                      PaymentMethod.bank => l10n.paymentBank,
                                    };
                                    return _BasisChoiceChip(
                                      label: label,
                                      selected: _paymentMethod == method,
                                      onSelected: () {
                                        setState(() {
                                          _paymentMethod = method;
                                        });
                                        _saveDraft();
                                      },
                                    );
                                  })
                                  .toList(growable: false),
                            ),
                            SizedBox(height: spacing.lg),

                            // Pickup note (max 200)
                            AppTextField(
                              label: l10n.pickupNoteLabel,
                              controller: _noteCtrl,
                              hintText: l10n.pickupNoteHint,
                              maxLines: 3,
                              errorText:
                                  _noteError ??
                                  (_noteCtrl.text.trim().length > 200
                                      ? l10n.pickupNoteError
                                      : null),
                              onChanged: (_) {
                                setState(() {
                                  _noteError = null;
                                });
                                _saveDraft();
                              },
                            ),
                            SizedBox(height: spacing.xs),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: Text(
                                l10n.charCounter(
                                  _noteCtrl.text.trim().length,
                                  200,
                                ),
                                style: textStyles.bodySmall?.copyWith(
                                  color: colors.textMuted,
                                ),
                              ),
                            ),
                            SizedBox(height: spacing.lg),

                            // Live total summary card
                            AppCard(
                              backgroundColor: colors.surfaceSubtle,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  Text(
                                    l10n.priceBreakdownHeading,
                                    style: textStyles.titleMedium,
                                  ),
                                  SizedBox(height: spacing.md),
                                  _SummaryRow(
                                    label: l10n.baseRentalRow,
                                    value: AppFormatters.formatPkr(baseAmount),
                                  ),
                                  if (opAmount > 0) ...<Widget>[
                                    SizedBox(height: spacing.xs),
                                    _SummaryRow(
                                      label: l10n.operatorFeeRow,
                                      value: AppFormatters.formatPkr(opAmount),
                                    ),
                                  ],
                                  if (_transportCost > 0) ...<Widget>[
                                    SizedBox(height: spacing.xs),
                                    _SummaryRow(
                                      label: l10n.transportCostRow,
                                      value: AppFormatters.formatPkr(
                                        _transportCost.clamp(0, 100000),
                                      ),
                                    ),
                                  ],
                                  SizedBox(height: spacing.sm),
                                  Divider(
                                    height: sizes.borderWidth,
                                    color: colors.border,
                                  ),
                                  SizedBox(height: spacing.sm),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Text(
                                        l10n.totalCostRow,
                                        style: textStyles.titleMedium,
                                      ),
                                      PriceText(
                                        amount: totalCost,
                                        style: textStyles.titleLarge?.copyWith(
                                          color: colors.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (_advanceAmount > 0) ...<Widget>[
                                    SizedBox(height: spacing.xs),
                                    _SummaryRow(
                                      label: l10n.advanceDueRow,
                                      value: AppFormatters.formatPkr(
                                        _advanceAmount,
                                      ),
                                    ),
                                  ],
                                  SizedBox(height: spacing.sm),
                                  Text(
                                    l10n.ownerCommissionNote(
                                      (commission.commissionRate * 100)
                                          .toStringAsFixed(0),
                                      AppFormatters.formatPkr(
                                        commission.commissionAmount,
                                      ),
                                    ),
                                    style: textStyles.bodySmall?.copyWith(
                                      color: colors.textMuted,
                                    ),
                                  ),
                                  SizedBox(height: spacing.xs),
                                  Text(
                                    l10n.depositShortNote,
                                    style: textStyles.bodySmall?.copyWith(
                                      color: colors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: spacing.xl),

                            AppButton.primary(
                              label: l10n.submitBookingAction,
                              isExpanded: true,
                              isLoading: _isSubmitting,
                              onPressed: _handleSubmit,
                            ),
                            SizedBox(height: spacing.xl),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _BasisChoiceChip extends StatelessWidget {
  const _BasisChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    return ChoiceChip(
      label: Text(
        label,
        style: textStyles.labelLarge?.copyWith(
          color: selected ? colors.onPrimary : colors.textPrimary,
        ),
      ),
      selected: selected,
      selectedColor: colors.primary,
      backgroundColor: colors.surface,
      side: BorderSide(
        color: selected ? colors.primary : colors.border,
        width: sizes.borderWidth,
      ),
      showCheckmark: false,
      onSelected: (_) => onSelected(),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textStyles = context.textStyles;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          label,
          style: textStyles.bodyMedium?.copyWith(color: colors.textMuted),
        ),
        Text(
          value,
          textDirection: TextDirection.ltr,
          style: textStyles.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
