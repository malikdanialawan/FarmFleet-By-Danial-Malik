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
/// thin connecting line with animated fill to the current step and subtle pulse.
class BookingTimeline extends StatefulWidget {
  const BookingTimeline({
    required this.steps,
    super.key,
  });

  final List<BookingTimelineStep> steps;

  @override
  State<BookingTimeline> createState() => _BookingTimelineState();
}

class _BookingTimelineState extends State<BookingTimeline>
    with TickerProviderStateMixin {
  late final AnimationController _fillController;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _fillController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _fillController.value = 1.0;
      _pulseController.stop();
    } else {
      if (_fillController.value == 0.0 && !_fillController.isAnimating) {
        _fillController.forward();
      }
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    _fillController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final steps = widget.steps;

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

        final bool isCompletedLine =
            step.state == BookingTimelineStepState.completed;
        final bool isCurrent = step.state == BookingTimelineStepState.current;
        final bool isFilled = step.state != BookingTimelineStepState.upcoming;

        final dotWidget = DecoratedBox(
          decoration: BoxDecoration(
            color: isFilled ? dotColor : colors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: dotColor,
              width: isCurrent ? 3 : 2,
            ),
          ),
          child: SizedBox(
            width: isCurrent ? 16 : 14,
            height: isCurrent ? 16 : 14,
            child: step.state == BookingTimelineStepState.completed
                ? Icon(
                    Icons.check_rounded,
                    size: 10,
                    color: colors.onSuccess,
                  )
                : null,
          ),
        );

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                width: sizes.iconLg,
                child: Column(
                  children: <Widget>[
                    SizedBox(height: spacing.xs),
                    if (isCurrent && !disableAnimations)
                      AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          final scale = 1.0 + (_pulseController.value * 0.14);
                          return Transform.scale(scale: scale, child: child);
                        },
                        child: dotWidget,
                      )
                    else
                      dotWidget,
                    if (!isLast)
                      Expanded(
                        child: Center(
                          child: SizedBox(
                            width: 2,
                            child: isCompletedLine
                                ? Stack(
                                    fit: StackFit.expand,
                                    children: <Widget>[
                                      ColoredBox(color: colors.borderSubtle),
                                      AnimatedBuilder(
                                        animation: _fillController,
                                        builder: (context, child) {
                                          final t = Curves.easeOutCubic
                                              .transform(_fillController.value);
                                          return FractionallySizedBox(
                                            alignment: Alignment.topCenter,
                                            heightFactor: t,
                                            child: child,
                                          );
                                        },
                                        child: ColoredBox(color: colors.success),
                                      ),
                                    ],
                                  )
                                : ColoredBox(color: colors.borderSubtle),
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
