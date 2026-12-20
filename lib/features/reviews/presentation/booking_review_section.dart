import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/admin/domain/report.dart';
import 'package:farmfleet/features/auth/presentation/widgets/inline_alert_banner.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:farmfleet/features/reviews/domain/review.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Nag banner + review form for completed bookings, and the received review
/// (with a report flag).
class BookingReviewSection extends ConsumerStatefulWidget {
  const BookingReviewSection({
    required this.booking,
    required this.uid,
    super.key,
  });

  final Booking booking;
  final String uid;

  @override
  ConsumerState<BookingReviewSection> createState() =>
      _BookingReviewSectionState();
}

class _BookingReviewSectionState extends ConsumerState<BookingReviewSection> {
  Review? _mine;
  Review? _theirs;
  bool _loaded = false;
  bool _failedLoad = false;
  bool _reported = false;

  bool get _isOwner => widget.uid == widget.booking.ownerId;
  String get _otherId =>
      _isOwner ? widget.booking.renterId : widget.booking.ownerId;
  String get _otherName =>
      _isOwner ? widget.booking.renterName : widget.booking.ownerName;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(reviewRepositoryProvider);
    try {
      final mine = await repo.getByBookingAndReviewer(
        bookingId: widget.booking.id,
        fromUserId: widget.uid,
      );
      final theirs = await repo.getByBookingAndReviewer(
        bookingId: widget.booking.id,
        fromUserId: _otherId,
      );
      if (!mounted) return;
      setState(() {
        _mine = mine;
        _theirs = (theirs != null && !theirs.hidden) ? theirs : null;
        _loaded = true;
        _failedLoad = false;
      });
    } catch (_) {
      if (mounted) setState(() => _failedLoad = true);
    }
  }

  Future<void> _openForm() async {
    final done = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ReviewForm(
        booking: widget.booking,
        uid: widget.uid,
        toUserId: _otherId,
        toName: _otherName,
      ),
    );
    if (done == true) {
      await _load();
    }
  }

  Future<void> _report() async {
    try {
      await ref
          .read(reportRepositoryProvider)
          .create(
            type: ReportType.review,
            targetId: _theirs!.id,
            reporterId: widget.uid,
            reason: 'flagged',
          );
      if (mounted) setState(() => _reported = true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).actionFailedError)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.booking.status != BookingStatus.completed) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    if (_failedLoad) {
      return Padding(
        padding: EdgeInsetsDirectional.only(bottom: spacing.lg),
        child: ErrorState(message: l10n.actionFailedError, onRetry: _load),
      );
    }
    if (!_loaded) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (_mine == null)
          Padding(
            padding: EdgeInsetsDirectional.only(bottom: spacing.lg),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(l10n.reviewNagTitle, style: textStyles.titleMedium),
                  SizedBox(height: spacing.xs),
                  Text(l10n.reviewNagBody),
                  SizedBox(height: spacing.md),
                  AppButton.primary(
                    label: l10n.reviewNagAction,
                    icon: Icons.star_outline_rounded,
                    isExpanded: true,
                    onPressed: _openForm,
                  ),
                ],
              ),
            ),
          ),
        if (_theirs != null)
          Padding(
            padding: EdgeInsetsDirectional.only(bottom: spacing.lg),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(l10n.reviewReceivedHeading,
                      style: textStyles.titleMedium),
                  SizedBox(height: spacing.xs),
                  RatingStars.readOnly(rating: _theirs!.rating.toDouble()),
                  if ((_theirs!.comment ?? '').isNotEmpty) ...<Widget>[
                    SizedBox(height: spacing.xs),
                    Text(_theirs!.comment!),
                  ],
                  SizedBox(height: spacing.xs),
                  AppButton.text(
                    label: _reported
                        ? l10n.reviewReportDone
                        : l10n.reviewReportAction,
                    icon: Icons.flag_outlined,
                    onPressed: _reported ? null : _report,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ReviewForm extends ConsumerStatefulWidget {
  const _ReviewForm({
    required this.booking,
    required this.uid,
    required this.toUserId,
    required this.toName,
  });

  final Booking booking;
  final String uid;
  final String toUserId;
  final String toName;

  @override
  ConsumerState<_ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends ConsumerState<_ReviewForm> {
  final _ctrl = TextEditingController();
  int _rating = 0;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_rating < 1) {
      setState(() => _error = l10n.reviewSelectRating);
      return;
    }
    if (_ctrl.text.trim().length > 300) {
      setState(() => _error = l10n.reviewCommentLabel);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final me = widget.uid == widget.booking.ownerId
          ? widget.booking.ownerName
          : widget.booking.renterName;
      await ref
          .read(reviewRepositoryProvider)
          .createReview(
            bookingId: widget.booking.id,
            equipmentId: widget.booking.equipmentId,
            fromUserId: widget.uid,
            toUserId: widget.toUserId,
            rating: _rating,
            comment: _ctrl.text,
            notificationTitle: l10n.reviewNotifTitle,
            notificationBody: l10n.reviewNotifBody(me, _rating),
          );
      await ref
          .read(firebaseAnalyticsProvider)
          .logEvent(name: 'review_submitted');
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = l10n.actionFailedError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: spacing.lg,
        end: spacing.lg,
        top: spacing.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + spacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.reviewRateTitle(widget.toName),
            style: context.textStyles.titleMedium,
          ),
          SizedBox(height: spacing.md),
          Center(
            child: RatingStars.input(
              rating: _rating,
              onRatingChanged: (v) => setState(() => _rating = v),
            ),
          ),
          SizedBox(height: spacing.md),
          AppTextField(
            label: l10n.reviewCommentLabel,
            controller: _ctrl,
            maxLines: 3,
          ),
          if (_error != null) ...<Widget>[
            SizedBox(height: spacing.sm),
            InlineAlertBanner(message: _error!),
          ],
          SizedBox(height: spacing.lg),
          AppButton.primary(
            label: l10n.reviewSubmitAction,
            isExpanded: true,
            isLoading: _busy,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
