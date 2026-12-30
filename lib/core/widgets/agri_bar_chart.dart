import 'package:farmfleet/core/theme/app_palette.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

@immutable
class AgriBarDatum {
  const AgriBarDatum({
    required this.label,
    required this.value,
    this.formattedValue,
  });

  final String label;
  final double value;
  final String? formattedValue;
}

/// Interactive rounded vertical bar chart (AgriFlow + RunMate aesthetic).
/// Tapping any bar selects it with haptic feedback and shows its value pill.
class AgriBarChart extends StatefulWidget {
  const AgriBarChart({
    required this.data,
    this.title,
    this.subtitle,
    this.height = 148,
    super.key,
  });

  final List<AgriBarDatum> data;
  final String? title;
  final String? subtitle;
  final double height;

  @override
  State<AgriBarChart> createState() => _AgriBarChartState();
}

class _AgriBarChartState extends State<AgriBarChart> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) return const SizedBox.shrink();

    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final maxVal = widget.data
        .map((d) => d.value)
        .fold<double>(0.0, (a, b) => a > b ? a : b);
    final safeMax = maxVal <= 0 ? 1.0 : maxVal;

    final activeIdx = (_selectedIndex != null &&
            _selectedIndex! >= 0 &&
            _selectedIndex! < widget.data.length)
        ? _selectedIndex!
        : widget.data.length - 1;
    final activeDatum = widget.data[activeIdx];
    final activeText = activeDatum.formattedValue ??
        activeDatum.value.round().toString();

    return Container(
      padding: EdgeInsetsDirectional.all(spacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: sizes.cardBorderRadius,
        border: Border.all(color: colors.borderSubtle, width: sizes.borderWidth),
        boxShadow: context.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (widget.title != null && widget.title!.isNotEmpty)
                      Text(
                        widget.title!,
                        style: textStyles.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    if (widget.subtitle != null && widget.subtitle!.isNotEmpty)
                      Text(
                        widget.subtitle!,
                        style: textStyles.labelSmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: context.capsuleDarkBg,
                  borderRadius: sizes.pillBorderRadius,
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: spacing.md,
                    vertical: spacing.xs,
                  ),
                  child: Text(
                    '${activeDatum.label} · $activeText',
                    style: textStyles.labelSmall?.copyWith(
                      color: context.onCapsuleDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: spacing.lg),
          SizedBox(
            height: widget.height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List<Widget>.generate(widget.data.length, (i) {
                final datum = widget.data[i];
                final isSelected = i == activeIdx;
                final targetFrac = (datum.value / safeMax).clamp(0.08, 1.0);

                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedIndex = i);
                    },
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: <Widget>[
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: TweenAnimationBuilder<double>(
                                tween: Tween<double>(
                                  begin: disableAnimations ? targetFrac : 0.08,
                                  end: targetFrac,
                                ),
                                duration: disableAnimations
                                    ? Duration.zero
                                    : Duration(milliseconds: 420 + (i * 55)),
                                curve: Curves.easeOutCubic,
                                builder: (context, frac, _) {
                                  return FractionallySizedBox(
                                    heightFactor: frac,
                                    widthFactor: 0.72,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(999),
                                        gradient: isSelected
                                            ? LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: <Color>[
                                                  colors.primary,
                                                  AppPalette.fieldGreenDeep,
                                                ],
                                              )
                                            : LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: <Color>[
                                                  AppPalette.sageChart
                                                      .withValues(alpha: 0.65),
                                                  context.sageSurface,
                                                ],
                                              ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          SizedBox(height: spacing.xs + 2),
                          Text(
                            datum.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textStyles.labelSmall?.copyWith(
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: isSelected
                                  ? colors.textPrimary
                                  : colors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
