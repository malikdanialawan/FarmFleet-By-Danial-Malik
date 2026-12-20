import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class BookingConfirmationScreen extends StatefulWidget {
  const BookingConfirmationScreen({
    required this.booking,
    super.key,
  });

  final Booking booking;

  @override
  State<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else if (!_controller.isAnimating && _controller.value == 0.0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);
    final booking = widget.booking;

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
                        width: 84,
                        height: 84,
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) {
                            return RepaintBoundary(
                              child: CustomPaint(
                                painter: _GrowingSproutPainter(
                                  progress: Curves.easeOutCubic.transform(
                                    _controller.value,
                                  ),
                                  stemColor: colors.success,
                                  leafColor: colors.success,
                                  seedColor: colors.accent,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: spacing.lg),
                  FadeTransition(
                    opacity: CurvedAnimation(
                      parent: _controller,
                      curve: const Interval(0.35, 1.0, curve: Curves.easeOut),
                    ),
                    child: Text(
                      l10n.bookingConfirmationTitle,
                      textAlign: TextAlign.center,
                      style: textStyles.headlineSmall,
                    ),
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

class _GrowingSproutPainter extends CustomPainter {
  const _GrowingSproutPainter({
    required this.progress,
    required this.stemColor,
    required this.leafColor,
    required this.seedColor,
  });

  final double progress;
  final Color stemColor;
  final Color leafColor;
  final Color seedColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Seed / soil mound at bottom
    final seedPaint = Paint()
      ..color = seedColor
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.76),
        width: w * 0.28,
        height: h * 0.1,
      ),
      seedPaint,
    );

    final stemProgress = (progress / 0.55).clamp(0.0, 1.0);
    final leafProgress = ((progress - 0.4) / 0.6).clamp(0.0, 1.0);

    final stemPaint = Paint()
      ..color = stemColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    final base = Offset(w * 0.5, h * 0.74);
    final tip = Offset(w * 0.5, h * 0.74 - (h * 0.4 * stemProgress));
    if (stemProgress > 0) {
      canvas.drawLine(base, tip, stemPaint);
    }

    if (leafProgress > 0) {
      final leafPaint = Paint()
        ..color = leafColor
        ..style = PaintingStyle.fill;

      // Left leaf
      final leftLeaf = Path()
        ..moveTo(w * 0.5, h * 0.48)
        ..quadraticBezierTo(
          w * (0.5 - 0.26 * leafProgress),
          h * (0.48 - 0.22 * leafProgress),
          w * (0.5 - 0.24 * leafProgress),
          h * (0.48 - 0.04 * leafProgress),
        )
        ..quadraticBezierTo(
          w * (0.5 - 0.12 * leafProgress),
          h * (0.48 + 0.04 * leafProgress),
          w * 0.5,
          h * 0.48,
        );
      canvas.drawPath(leftLeaf, leafPaint);

      // Right leaf
      final rightLeaf = Path()
        ..moveTo(w * 0.5, h * 0.4)
        ..quadraticBezierTo(
          w * (0.5 + 0.26 * leafProgress),
          h * (0.4 - 0.22 * leafProgress),
          w * (0.5 + 0.24 * leafProgress),
          h * (0.4 - 0.04 * leafProgress),
        )
        ..quadraticBezierTo(
          w * (0.5 + 0.12 * leafProgress),
          h * (0.4 + 0.04 * leafProgress),
          w * 0.5,
          h * 0.4,
        );
      canvas.drawPath(rightLeaf, leafPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GrowingSproutPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.stemColor != stemColor ||
        oldDelegate.leafColor != leafColor ||
        oldDelegate.seedColor != seedColor;
  }
}
