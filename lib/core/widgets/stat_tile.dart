import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/app_card.dart';
import 'package:farmfleet/core/widgets/count_up_text.dart';
import 'package:flutter/material.dart';

/// Compact KPI tile: big number + small label + line icon in an ochre circle.
class StatTile extends StatelessWidget {
  const StatTile({
    required this.value,
    required this.label,
    required this.icon,
    this.onTap,
    this.onHero = false,
    super.key,
  });

  final String value;
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: onHero ? colors.accent : colors.accentContainer,
                shape: BoxShape.circle,
              ),
              child: SizedBox(
                width: sizes.avatarSm,
                height: sizes.avatarSm,
                child: Align(
                  alignment: AlignmentDirectional.center,
                  child: Icon(
                    icon,
                    size: sizes.iconMd,
                    color: onHero ? colors.onAccent : colors.onAccentContainer,
                  ),
                ),
              ),
            ),
            const Spacer(),
          ],
        ),
        SizedBox(height: spacing.sm),
        Builder(
          builder: (context) {
            final parsed = int.tryParse(value.replaceAll(',', '').trim());
            final valueStyle = textStyles.displaySmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: onHero ? colors.heroText : colors.textPrimary,
            );
            if (parsed != null && parsed >= 0) {
              return CountUpNumber(
                target: parsed,
                builder: (context, animatedVal) => Text(
                  '$animatedVal',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: valueStyle,
                ),
              );
            }
            return Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: valueStyle,
            );
          },
        ),
        SizedBox(height: spacing.xs / 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textStyles.labelMedium?.copyWith(
            color: onHero ? colors.heroTextMuted : colors.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );

    if (onHero) {
      return AppCard(
        onTap: onTap,
        padding: EdgeInsetsDirectional.all(spacing.md),
        backgroundColor: colors.heroText.withValues(alpha: 0.08),
        borderColor: colors.heroText.withValues(alpha: 0.16),
        child: content,
      );
    }

    return AppCard(
      onTap: onTap,
      padding: EdgeInsetsDirectional.all(spacing.md),
      child: content,
    );
  }
}
