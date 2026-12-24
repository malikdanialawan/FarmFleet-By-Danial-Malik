import 'package:farmfleet/features/bookings/presentation/booking_payment_section.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/data/auth_repository.dart';
import 'package:farmfleet/features/auth/domain/auth_validators.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

abstract final class BookingUiHelpers {
  static String statusLabel(BookingStatus status, AppLocalizations l10n) {
    return switch (status) {
      BookingStatus.requested => l10n.bookingStatusRequested,
      BookingStatus.accepted => l10n.bookingStatusAccepted,
      BookingStatus.ongoing => l10n.bookingStatusOngoing,
      BookingStatus.returnedPending => l10n.bookingStatusReturnedPending,
      BookingStatus.completed => l10n.bookingStatusCompleted,
      BookingStatus.rejected => l10n.bookingStatusRejected,
      BookingStatus.cancelled => l10n.bookingStatusCancelled,
    };
  }

  static StatusPillVariant statusVariant(BookingStatus status) {
    return switch (status) {
      BookingStatus.requested => StatusPillVariant.ochre,
      BookingStatus.accepted => StatusPillVariant.info,
      BookingStatus.ongoing => StatusPillVariant.info,
      BookingStatus.returnedPending => StatusPillVariant.warning,
      BookingStatus.completed => StatusPillVariant.success,
      BookingStatus.rejected || BookingStatus.cancelled =>
        StatusPillVariant.neutral,
    };
  }

  /// True when `now` is past the end of `booking.endDate` and the booking is
  /// still active (not completed, rejected, or cancelled).
  static bool isLate(Booking booking, [DateTime? now]) {
    if (booking.status == BookingStatus.completed ||
        booking.status == BookingStatus.rejected ||
        booking.status == BookingStatus.cancelled) {
      return false;
    }
    final endOfEndDate = DateTime(
      booking.endDate.year,
      booking.endDate.month,
      booking.endDate.day,
      23,
      59,
      59,
    );
    return (now ?? DateTime.now()).isAfter(endOfEndDate);
  }

  static Future<bool> launchPhoneCall(String rawPhone) async {
    final digits = rawPhone.replaceAll(RegExp(r'[^\d+]'), '');
    if (digits.isEmpty) return false;
    final uri = Uri(scheme: 'tel', path: digits);
    try {
      return await launchUrl(uri);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> launchWhatsAppChat(String rawPhone) async {
    var digits = rawPhone.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return false;
    if (digits.startsWith('03') && digits.length == 11) {
      digits = '92${digits.substring(1)}';
    } else if (digits.startsWith('0092')) {
      digits = digits.substring(2);
    }
    final uri = Uri.https('wa.me', '/$digits');
    try {
      final externalOk = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (externalOk) return true;
      return await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (_) {
      return false;
    }
  }

  static Future<String?> promptReasonSheet({
    required BuildContext context,
    required String title,
    required String label,
    required String hint,
    required String confirmLabel,
    required bool isRequired,
  }) async {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    final ctrl = TextEditingController();
    String? errorText;

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(sizes.radius)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: EdgeInsetsDirectional.only(
                start: spacing.lg,
                end: spacing.lg,
                top: spacing.lg,
                bottom:
                    MediaQuery.viewInsetsOf(sheetContext).bottom + spacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(title, style: textStyles.titleLarge),
                  SizedBox(height: spacing.md),
                  AppTextField(
                    label: label,
                    controller: ctrl,
                    hintText: hint,
                    maxLines: 3,
                    errorText: errorText,
                  ),
                  SizedBox(height: spacing.lg),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: AppButton.secondary(
                          label: l10n.cancelAction,
                          onPressed: () => Navigator.of(sheetContext).pop(),
                        ),
                      ),
                      SizedBox(width: spacing.sm),
                      Expanded(
                        child: AppButton.primary(
                          label: confirmLabel,
                          onPressed: () {
                            final trimmed = ctrl.text.trim();
                            if (isRequired && trimmed.isEmpty) {
                              setSheetState(() {
                                errorText = l10n.reasonRequiredError;
                              });
                              return;
                            }
                            Navigator.of(sheetContext).pop(trimmed);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    ctrl.dispose();
    return result;
  }

  /// Resolves user's private contact phone; if already saved, returns it directly,
  /// otherwise prompts the user to enter & confirm their Pakistani mobile number.
  static Future<String?> resolveOrPromptPhone({
    required BuildContext context,
    required AuthRepository authRepository,
    required String uid,
  }) async {
    try {
      final existing = await authRepository.getPrivateContact(uid);
      final savedPhone = existing?.phone?.trim();
      if (savedPhone != null && savedPhone.isNotEmpty) {
        return savedPhone;
      }
    } catch (_) {}

    if (!context.mounted) return null;
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    final ctrl = TextEditingController();
    String? errorText;

    final entered = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(sizes.radius)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: EdgeInsetsDirectional.only(
                start: spacing.lg,
                end: spacing.lg,
                top: spacing.lg,
                bottom:
                    MediaQuery.viewInsetsOf(sheetContext).bottom + spacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    l10n.acceptPhonePromptTitle,
                    style: textStyles.titleLarge,
                  ),
                  SizedBox(height: spacing.xs),
                  Text(
                    l10n.acceptPhonePromptSubtitle,
                    style: textStyles.bodyMedium?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  SizedBox(height: spacing.md),
                  AppTextField(
                    label: l10n.phoneLabel,
                    controller: ctrl,
                    hintText: l10n.phoneHint,
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    errorText: errorText,
                  ),
                  SizedBox(height: spacing.lg),
                  AppButton.primary(
                    label: l10n.continueAction,
                    isExpanded: true,
                    onPressed: () {
                      final normalized =
                          AuthValidators.normalizePakistaniPhone(ctrl.text);
                      if (normalized == null) {
                        setSheetState(() {
                          errorText = l10n.phoneError;
                        });
                        return;
                      }
                      Navigator.of(sheetContext).pop(normalized);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    ctrl.dispose();
    if (entered != null && entered.isNotEmpty) {
      try {
        await authRepository.updatePrivateContact(uid: uid, phone: entered);
      } catch (_) {}
    }
    return entered;
  }
}

class BookingListCard extends StatelessWidget {
  const BookingListCard({
    required this.booking,
    required this.isOwnerView,
    required this.onTap,
    this.onAccept,
    this.onReject,
    this.isBusy = false,
    super.key,
  });

  final Booking booking;
  final bool isOwnerView;
  final VoidCallback onTap;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    final late = BookingUiHelpers.isLate(booking);
    final counterpartyLabel = isOwnerView
        ? '${l10n.renterLabel}: ${booking.renterName}'
        : '${l10n.ownerLabel}: ${booking.ownerName}';

    final edgeTone = late
        ? AccentEdgeTone.alert
        : switch (booking.status) {
            BookingStatus.requested => AccentEdgeTone.featured,
            BookingStatus.accepted || BookingStatus.ongoing => AccentEdgeTone.info,
            BookingStatus.returnedPending => AccentEdgeTone.alert,
            BookingStatus.completed => AccentEdgeTone.normal,
            BookingStatus.rejected || BookingStatus.cancelled =>
              AccentEdgeTone.neutral,
          };

    return AccentEdge(
      tone: edgeTone,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ClipRRect(
                borderRadius: sizes.cardBorderRadius,
                child: ColoredBox(
                  color: colors.surfaceSubtle,
                  child: SizedBox(
                    width: 64,
                    height: 64,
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
                      crossAxisAlignment: WrapCrossAlignment.center,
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
                        if (booking.paymentStatus != PaymentStatus.unpaid ||
                            booking.status == BookingStatus.accepted ||
                            booking.status == BookingStatus.ongoing ||
                            booking.status == BookingStatus.returnedPending ||
                            booking.status == BookingStatus.completed)
                          PaymentStatusPill(status: booking.paymentStatus),
                        if (late)
                          StatusPill(
                            label: l10n.bookingLatePill,
                            variant: StatusPillVariant.ochre,
                            icon: Icons.schedule_rounded,
                          ),
                        Text(
                          booking.referenceId,
                          textDirection: TextDirection.ltr,
                          style: textStyles.labelMedium?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: spacing.xs),
                    Text(
                      booking.equipmentTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textStyles.titleMedium,
                    ),
                    SizedBox(height: spacing.xs),
                    Text(
                      counterpartyLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textStyles.bodySmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: spacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.dateRangeChipLabel(
                    AppFormatters.formatDate(booking.startDate),
                    AppFormatters.formatDate(booking.endDate),
                  ),
                  style: textStyles.bodyMedium?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ),
              PriceText(amount: booking.totalCost),
            ],
          ),
          if (onAccept != null && onReject != null) ...<Widget>[
            SizedBox(height: spacing.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton.secondary(
                    label: l10n.rejectAction,
                    isLoading: isBusy,
                    onPressed: onReject,
                  ),
                ),
                SizedBox(width: spacing.sm),
                Expanded(
                  child: AppButton.primary(
                    label: l10n.acceptAction,
                    isLoading: isBusy,
                    onPressed: onAccept,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
