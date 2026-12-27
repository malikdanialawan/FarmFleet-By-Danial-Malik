import 'dart:ui';

import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

@immutable
class AppBottomNavItem {
  const AppBottomNavItem({
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.badgeCount = 0,
    this.showDotBadge = false,
  });

  final IconData icon;
  final IconData? selectedIcon;
  final String label;
  final int badgeCount;
  final bool showDotBadge;
}

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    super.key,
  }) : assert(items.length >= 2, 'At least two destinations are required.');

  final List<AppBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: 0.86),
            border: BorderDirectional(
              top: BorderSide(
                color: colors.border.withValues(alpha: 0.7),
                width: sizes.borderWidth,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Material(
              color: colors.transparent,
              child: Row(
                children: List<Widget>.generate(items.length, (index) {
                  final item = items[index];
                  final isSelected = index == currentIndex;
                  final foreground =
                      isSelected ? colors.primary : colors.textMuted;
                  final hasCountBadge = item.badgeCount > 0;
                  final badgeLabel =
                      item.badgeCount > 99 ? '99+' : '${item.badgeCount}';
                  final semanticLabel = hasCountBadge
                      ? '${item.label}, ${l10n.unreadNotificationsCount(item.badgeCount)}'
                      : item.label;

                  return Expanded(
                    child: Semantics(
                      button: true,
                      selected: isSelected,
                      label: semanticLabel,
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onTap(index);
                        },
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: sizes.minTapTarget,
                            minHeight: sizes.bottomNavHeight,
                          ),
                          child: Padding(
                            padding: EdgeInsetsDirectional.symmetric(
                              horizontal: spacing.xs,
                              vertical: spacing.sm,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                AnimatedContainer(
                                  duration: disableAnimations
                                      ? Duration.zero
                                      : const Duration(milliseconds: 200),
                                  curve: Curves.easeOutCubic,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? colors.navSelectedPill
                                        : colors.transparent,
                                    borderRadius: sizes.pillBorderRadius,
                                  ),
                                  child: Padding(
                                    padding: EdgeInsetsDirectional.symmetric(
                                      horizontal: spacing.lg,
                                      vertical: spacing.xs,
                                    ),
                                    child: AnimatedScale(
                                      scale: isSelected ? 1.06 : 1.0,
                                      duration: disableAnimations
                                          ? Duration.zero
                                          : const Duration(milliseconds: 180),
                                      curve: Curves.easeOutBack,
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: <Widget>[
                                          Icon(
                                            isSelected
                                                ? (item.selectedIcon ?? item.icon)
                                                : item.icon,
                                            size: sizes.iconLg,
                                            color: foreground,
                                          ),
                                          if (hasCountBadge)
                                            PositionedDirectional(
                                              top: -spacing.xs,
                                              end: -spacing.md,
                                              child: _NavBadge(label: badgeLabel),
                                            )
                                          else if (item.showDotBadge)
                                            PositionedDirectional(
                                              top: -spacing.xs / 2,
                                              end: -spacing.xs,
                                              child: const _NavDotBadge(),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: spacing.xs),
                                Text(
                                  item.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: textStyles.labelMedium?.copyWith(
                                    color: foreground,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBadge extends StatelessWidget {
  const _NavBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.accent,
        borderRadius: sizes.pillBorderRadius,
        border: Border.all(
          color: colors.surface,
          width: sizes.borderWidth,
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: spacing.lg + spacing.xs,
          minHeight: spacing.lg + spacing.xs,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: spacing.xs,
          ),
          child: Align(
            alignment: AlignmentDirectional.center,
            child: Text(
              label,
              textDirection: TextDirection.ltr,
              style: textStyles.labelSmall?.copyWith(
                color: colors.onAccent,
                fontWeight: FontWeight.w700,
                height: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavDotBadge extends StatelessWidget {
  const _NavDotBadge();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.accent,
        shape: BoxShape.circle,
        border: Border.all(
          color: colors.surface,
          width: sizes.borderWidth,
        ),
      ),
      child: SizedBox(
        width: spacing.sm + spacing.xs / 2,
        height: spacing.sm + spacing.xs / 2,
      ),
    );
  }
}
