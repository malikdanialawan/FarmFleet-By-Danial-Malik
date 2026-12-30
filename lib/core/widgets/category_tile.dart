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

    final effectiveBg = selected ? colors.chipSelectedBg : colors.surface;
    final effectiveFg = selected ? colors.chipSelectedFg : colors.textPrimary;
    final effectiveBorder =
        selected ? colors.chipSelectedBg : colors.borderSubtle;

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: effectiveBorder, width: sizes.borderWidth),
    );

    return SizedBox(
      width: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: context.cardShadow,
        ),
        child: Material(
          color: effectiveBg,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: shape,
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: spacing.sm,
                vertical: spacing.sm,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: selected
                          ? colors.onPrimary.withValues(alpha: 0.16)
                          : context.sageSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SizedBox(
                      width: 34,
                      height: 34,
                      child: Icon(
                        icon,
                        size: sizes.iconMd,
                        color: selected
                            ? colors.chipSelectedFg
                            : colors.primary,
                      ),
                    ),
                  ),
                  SizedBox(height: spacing.xs),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: textStyles.labelSmall?.copyWith(
                      color: effectiveFg,
                      fontWeight: FontWeight.w700,
                    ),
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
