import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({
    required this.booking,
    super.key,
  });

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.bookingConfirmationTitle),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsetsDirectional.all(spacing.lg),
          child: Align(
            alignment: AlignmentDirectional.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SizedBox(height: spacing.lg),
                  Align(
                    alignment: AlignmentDirectional.center,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.successContainer,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.successBorder,
                          width: sizes.borderWidth,
                        ),
                      ),
                      child: SizedBox(
                        width: sizes.avatarLg,
                        height: sizes.avatarLg,
                        child: Icon(
                          Icons.check_rounded,
                          size: sizes.iconXl,
                          color: colors.success,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: spacing.lg),
                  Text(
                    l10n.bookingConfirmationTitle,
                    textAlign: TextAlign.center,
                    style: textStyles.headlineSmall,
                  ),
                  SizedBox(height: spacing.sm),
                  Text(
                    l10n.bookingConfirmationMessage,
                    textAlign: TextAlign.center,
                    style: textStyles.bodyMedium?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  SizedBox(height: spacing.xl),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              l10n.referenceIdLabel,
                              style: textStyles.bodyMedium?.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                            Text(
                              booking.referenceId,
                              textDirection: TextDirection.ltr,
                              style: textStyles.titleMedium?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: spacing.md),
                        Text(
                          booking.equipmentTitle,
                          style: textStyles.titleMedium,
                        ),
                        SizedBox(height: spacing.xs),
                        Text(
                          l10n.dateRangeChipLabel(
                            AppFormatters.formatDate(booking.startDate),
                            AppFormatters.formatDate(booking.endDate),
                          ),
                          style: textStyles.bodyMedium?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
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
                            PriceText(amount: booking.totalCost),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: spacing.xl),
                  AppButton.primary(
                    label: l10n.viewBookingAction,
                    isExpanded: true,
                    onPressed: () =>
                        context.pushReplacement('/bookings/${booking.id}'),
                  ),
                  SizedBox(height: spacing.md),
                  AppButton.secondary(
                    label: l10n.backToHomeAction,
                    isExpanded: true,
                    onPressed: () => context.go('/renter'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
