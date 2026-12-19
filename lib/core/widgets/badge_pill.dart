import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

enum BadgePillType {
  verified,
  topLender,
  featured,
  pro,
  plus,
}

class BadgePill extends StatelessWidget {
  const BadgePill({
    required this.type,
    super.key,
  });

  final BadgePillType type;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    final (String label, IconData icon, Color bg, Color border, Color fg) =
        switch (type) {
      BadgePillType.verified => (
          l10n.badgeVerified,
          Icons.verified_outlined,
          colors.successContainer,
          colors.successBorder,
          colors.success,
        ),
      BadgePillType.topLender => (
          l10n.badgeTopLender,
          Icons.workspace_premium_outlined,
          colors.accentContainer,
          colors.accentBorder,
          colors.onAccentContainer,
        ),
      BadgePillType.featured => (
          l10n.badgeFeatured,
          Icons.star_outline_rounded,
          colors.accent,
          colors.accent,
          colors.onAccent,
        ),
      BadgePillType.pro => (
          l10n.badgePro,
          Icons.shield_outlined,
          colors.primaryContainer,
          colors.primary,
          colors.onPrimaryContainer,
        ),
      BadgePillType.plus => (
          l10n.badgePlus,
          Icons.add_circle_outline_rounded,
          colors.infoContainer,
          colors.infoBorder,
          colors.info,
        ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: sizes.pillBorderRadius,
        border: Border.all(color: border, width: sizes.borderWidth),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: spacing.md,
          vertical: spacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: sizes.iconSm, color: fg),
            SizedBox(width: spacing.xs),
            Text(
              label,
              style: textStyles.labelMedium?.copyWith(color: fg),
            ),
          ],
        ),
      ),
    );
  }
}
