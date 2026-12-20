import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class RatingStars extends StatelessWidget {
  const RatingStars.readOnly({
    required this.rating,
    this.maxStars = 5,
    this.starSize,
    this.showValue = false,
    super.key,
  })  : onRatingChanged = null,
        isUnrated = false;

  /// Displays `ratingSum / ratingCount`, or localized `"New"` when [ratingCount] is 0.
  const RatingStars.fromCounts({
    required int ratingSum,
    required int ratingCount,
    this.maxStars = 5,
    this.starSize,
    this.showValue = true,
    super.key,
  })  : rating = ratingCount > 0 ? ratingSum / ratingCount : 0.0,
        onRatingChanged = null,
        isUnrated = ratingCount <= 0;

  const RatingStars.input({
    required int rating,
    required ValueChanged<int> this.onRatingChanged,
    this.maxStars = 5,
    this.starSize,
    super.key,
  })  : rating = rating * 1.0,
        showValue = false,
        isUnrated = false;

  final double rating;
  final int maxStars;
  final double? starSize;
  final bool showValue;
  final bool isUnrated;
  final ValueChanged<int>? onRatingChanged;

  bool get isInteractive => onRatingChanged != null;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final textDirection = Directionality.of(context);

    if (isInteractive) {
      final l10n = AppLocalizations.of(context);
      final effectiveSize = starSize ?? sizes.iconXl;
      final selectedCount = rating.round();

      return Row(
        mainAxisSize: MainAxisSize.min,
        children: List<Widget>.generate(maxStars, (index) {
          final starValue = index + 1;
          final isFilled = starValue <= selectedCount;
          return Semantics(
            button: true,
            selected: starValue == selectedCount,
            label: l10n.ratingStarSemantic(starValue),
            child: InkWell(
              borderRadius: sizes.cardBorderRadius,
              onTap: () => onRatingChanged!(starValue),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: sizes.minTapTarget,
                  minHeight: sizes.minTapTarget,
                ),
                child: Align(
                  alignment: AlignmentDirectional.center,
                  child: Icon(
                    isFilled ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: effectiveSize,
                    color: isFilled ? colors.accent : colors.textMuted,
                  ),
                ),
              ),
            ),
          );
        }),
      );
    }

    final effectiveSize = starSize ?? sizes.iconMd;
    final clamped = rating.clamp(0.0, maxStars.toDouble());

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ...List<Widget>.generate(maxStars, (index) {
          final diff = clamped - index;
          if (diff >= 0.75) {
            return Icon(
              Icons.star_rounded,
              size: effectiveSize,
              color: colors.accent,
            );
          }
          if (diff >= 0.25) {
            return SizedBox(
              width: effectiveSize,
              height: effectiveSize,
              child: Stack(
                children: <Widget>[
                  Icon(
                    Icons.star_outline_rounded,
                    size: effectiveSize,
                    color: colors.textMuted,
                  ),
                  ClipRect(
                    clipper: _DirectionalHalfClipper(textDirection),
                    child: Icon(
                      Icons.star_rounded,
                      size: effectiveSize,
                      color: colors.accent,
                    ),
                  ),
                ],
              ),
            );
          }
          return Icon(
            Icons.star_outline_rounded,
            size: effectiveSize,
            color: colors.textMuted,
          );
        }),
        if (showValue) ...<Widget>[
          SizedBox(width: spacing.xs),
          if (isUnrated)
            Text(
              AppLocalizations.of(context).ratingNew,
              style: textStyles.titleSmall?.copyWith(color: colors.textMuted),
            )
          else
            Text(
              clamped.toStringAsFixed(1),
              textDirection: TextDirection.ltr,
              style: textStyles.titleSmall,
            ),
        ],
      ],
    );
  }
}

class _DirectionalHalfClipper extends CustomClipper<Rect> {
  const _DirectionalHalfClipper(this.textDirection);

  final TextDirection textDirection;

  @override
  Rect getClip(Size size) {
    final halfWidth = size.width / 2;
    if (textDirection == TextDirection.rtl) {
      return Rect.fromLTWH(halfWidth, 0, halfWidth, size.height);
    }
    return Rect.fromLTWH(0, 0, halfWidth, size.height);
  }

  @override
  bool shouldReclip(_DirectionalHalfClipper oldClipper) {
    return oldClipper.textDirection != textDirection;
  }
}
