import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/furrow_pattern.dart';
import 'package:flutter/material.dart';

/// Wide Harvest Ochre card for seasonal machinery collections.
class SeasonCard extends StatelessWidget {
  const SeasonCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.width = 272,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final shape = RoundedRectangleBorder(
      borderRadius: sizes.cardBorderRadius,
      side: BorderSide(color: colors.accentBorder, width: sizes.borderWidth),
    );

    return SizedBox(
      width: width,
      child: Material(
        color: colors.accent,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: FurrowPattern(
                  tone: FurrowTone.green,
                  lineCount: 5,
                  opacity: 0.14,
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                child: Row(
                  children: <Widget>[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.brandGreen,
                        borderRadius: BorderRadius.circular(sizes.buttonRadius),
                      ),
                      child: SizedBox(
                        width: sizes.avatarMd,
                        height: sizes.avatarMd,
                        child: Align(
                          alignment: AlignmentDirectional.center,
                          child: Icon(
                            icon,
                            size: sizes.iconLg,
                            color: colors.accent,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: spacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textStyles.titleLarge?.copyWith(
                              color: colors.onAccent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: spacing.xs / 2),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textStyles.labelMedium?.copyWith(
                              color: colors.onAccent.withValues(alpha: 0.85),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: spacing.sm),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.onAccent.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox(
                        width: sizes.avatarSm,
                        height: sizes.avatarSm,
                        child: Align(
                          alignment: AlignmentDirectional.center,
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: sizes.iconMd,
                            color: colors.onAccent,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
