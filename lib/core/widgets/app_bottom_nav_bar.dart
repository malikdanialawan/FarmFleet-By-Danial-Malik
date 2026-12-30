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
    this.centerActionIcon,
    this.centerActionLabel,
    this.onCenterAction,
    super.key,
  }) : assert(items.length >= 2, 'At least two destinations are required.');

  final List<AppBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final IconData? centerActionIcon;
  final String? centerActionLabel;
  final VoidCallback? onCenterAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final hasCenterAction = centerActionIcon != null && onCenterAction != null;
    final splitIndex = items.length ~/ 2;

    Widget buildNavItem(int index) {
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
            borderRadius: sizes.pillBorderRadius,
            onTap: () {
              HapticFeedback.selectionClick();
              onTap(index);
            },
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: sizes.minTapTarget,
                minHeight: sizes.bottomNavHeight - 8,
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 2,
                  vertical: 6,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    AnimatedContainer(
                      duration: disableAnimations
                          ? Duration.zero
                          : const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? context.sageSurface
                            : colors.transparent,
                        borderRadius: sizes.pillBorderRadius,
                      ),
                      child: Padding(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: spacing.md,
                          vertical: 4,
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
                                size: sizes.iconMd + 2,
                                color: foreground,
                              ),
                              if (hasCountBadge)
                                PositionedDirectional(
                                  top: -spacing.xs,
                                  end: -spacing.sm - 2,
                                  child: _NavBadge(label: badgeLabel),
                                )
                              else if (item.showDotBadge)
                                PositionedDirectional(
                                  top: -2,
                                  end: -3,
                                  child: const _NavDotBadge(),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: textStyles.labelSmall?.copyWith(
                        fontSize: 10.5,
                        color: foreground,
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w500,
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

    final rowChildren = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (hasCenterAction && i == splitIndex) {
        rowChildren.add(
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
            child: Semantics(
              button: true,
              label: centerActionLabel ?? l10n.homeAskAiButton,
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  onCenterAction!();
                },
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: context.capsuleDarkBg,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.accent.withValues(alpha: 0.75),
                      width: 2,
                    ),
                    boxShadow: context.cardShadow,
                  ),
                  child: Icon(
                    centerActionIcon,
                    color: colors.accent,
                    size: sizes.iconLg,
                  ),
                ),
              ),
            ),
          ),
        );
      }
      rowChildren.add(buildNavItem(i));
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          spacing.md,
          spacing.xs,
          spacing.md,
          spacing.sm,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: sizes.pillBorderRadius,
            border: Border.all(
              color: colors.borderSubtle,
              width: sizes.borderWidth,
            ),
            boxShadow: context.cardShadow,
          ),
          child: Material(
            color: colors.transparent,
            borderRadius: sizes.pillBorderRadius,
            clipBehavior: Clip.antiAlias,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: rowChildren,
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
