import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

enum BookingTimelineStepState {
  completed,
  current,
  upcoming,
  cancelled,
}

@immutable
class BookingTimelineStep {
  const BookingTimelineStep({
    required this.title,
    required this.state,
    this.subtitle,
  });

  final String title;
  final BookingTimelineStepState state;
  final String? subtitle;
}

/// Vertical booking stepper: green filled dots, ochre current, grey upcoming,
/// thin connecting line.
class BookingTimeline extends StatelessWidget {
  const BookingTimeline({
    required this.steps,
    super.key,
  });

  final List<BookingTimelineStep> steps;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(steps.length, (index) {
        final step = steps[index];
        final isLast = index == steps.length - 1;

        final Color dotColor = switch (step.state) {
          BookingTimelineStepState.completed => colors.success,
          BookingTimelineStepState.current => colors.accent,
          BookingTimelineStepState.upcoming => colors.border,
          BookingTimelineStepState.cancelled => colors.warning,
        };

        final Color lineColor =
            step.state == BookingTimelineStepState.completed
                ? colors.success
                : colors.borderSubtle;

        final bool isFilled = step.state != BookingTimelineStepState.upcoming;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                width: sizes.iconLg,
                child: Column(
                  children: <Widget>[
                    SizedBox(height: spacing.xs),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: isFilled ? dotColor : colors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: dotColor,
                          width: step.state == BookingTimelineStepState.current
                              ? 3
                              : 2,
                        ),
                      ),
                      child: SizedBox(
                        width: step.state == BookingTimelineStepState.current
                            ? 16
                            : 14,
                        height: step.state == BookingTimelineStepState.current
                            ? 16
                            : 14,
                        child: step.state == BookingTimelineStepState.completed
                            ? Icon(
                                Icons.check_rounded,
                                size: 10,
                                color: colors.onSuccess,
                              )
                            : null,
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Center(
                          child: SizedBox(
                            width: 2,
                            child: ColoredBox(color: lineColor),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: spacing.md),
              Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    bottom: isLast ? spacing.zero : spacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        step.title,
                        style: textStyles.titleSmall?.copyWith(
                          color: step.state == BookingTimelineStepState.upcoming
                              ? colors.textMuted
                              : colors.textPrimary,
                        ),
                      ),
                      if (step.subtitle != null &&
                          step.subtitle!.isNotEmpty) ...<Widget>[
                        SizedBox(height: spacing.xs / 2),
                        Text(
                          step.subtitle!,
                          style: textStyles.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
