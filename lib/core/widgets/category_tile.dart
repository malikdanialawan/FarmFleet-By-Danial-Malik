import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Square category tile with tinted background, large line icon, and label.
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    required this.label,
    required this.icon,
    required this.onTap,
    this.tintIndex = 0,
    this.selected = false,
    this.size = 96,
    this.backgroundAssetPath,
    super.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final int tintIndex;
  final bool selected;
  final double size;
  final String? backgroundAssetPath;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final (Color bg, Color fg, Color border) = switch (tintIndex % 4) {
      0 => (colors.primaryContainer, colors.onPrimaryContainer, colors.border),
      1 => (colors.accentContainer, colors.onAccentContainer, colors.accentBorder),
      2 => (colors.infoContainer, colors.info, colors.infoBorder),
      _ => (colors.warningContainer, colors.warning, colors.warningBorder),
    };

    final effectiveBg = selected ? colors.chipSelectedBg : bg;
    final effectiveFg = selected ? colors.chipSelectedFg : fg;
    final effectiveBorder = selected ? colors.chipSelectedBg : border;

    final shape = RoundedRectangleBorder(
      borderRadius: sizes.cardBorderRadius,
      side: BorderSide(color: effectiveBorder, width: sizes.borderWidth),
    );

    return SizedBox(
      width: size,
      height: size,
      child: Material(
        color: effectiveBg,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: Padding(
            padding: EdgeInsetsDirectional.all(spacing.sm),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(icon, size: sizes.iconXl, color: effectiveFg),
                SizedBox(height: spacing.xs),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: textStyles.labelMedium?.copyWith(
                    color: effectiveFg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
