import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:flutter/material.dart';

class PriceText extends StatelessWidget {
  const PriceText({
    required this.amount,
    this.unitLabel,
    this.style,
    this.unitStyle,
    super.key,
  });

  final num amount;
  final String? unitLabel;
  final TextStyle? style;
  final TextStyle? unitStyle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    final formattedPrice = AppFormatters.formatPkr(amount);
    final effectivePriceStyle = style ??
        textStyles.titleMedium?.copyWith(
          color: colors.primary,
          fontWeight: FontWeight.w700,
        );
    final effectiveUnitStyle = unitStyle ??
        textStyles.bodySmall?.copyWith(
          color: colors.textMuted,
        );

    if (unitLabel == null || unitLabel!.trim().isEmpty) {
      return Text(
        formattedPrice,
        textDirection: TextDirection.ltr,
        style: effectivePriceStyle,
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: <Widget>[
        Text(
          formattedPrice,
          textDirection: TextDirection.ltr,
          style: effectivePriceStyle,
        ),
        SizedBox(width: spacing.xs),
        Flexible(
          child: Text(
            unitLabel!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: effectiveUnitStyle,
          ),
        ),
      ],
    );
  }
}
