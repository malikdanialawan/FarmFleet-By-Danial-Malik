import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/furrow_pattern.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Bold tonal Field Green hero header with furrow-line motif and curved bottom.
class HeroHeader extends StatelessWidget {
  const HeroHeader({
    this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.child,
    this.darker = false,
    this.compact = false,
    this.bottomPadding,
    this.furrowTone = FurrowTone.green,
    super.key,
  });

  final String? title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final Widget? child;
  final bool darker;
  final bool compact;
  final double? bottomPadding;
  final FurrowTone furrowTone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final startColor =
        darker ? colors.adminHeroGradientStart : colors.heroGradientStart;
    final endColor =
        darker ? colors.adminHeroGradientEnd : colors.heroGradientEnd;

    final effectiveBottom = bottomPadding ?? (compact ? spacing.lg : spacing.xl);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(sizes.heroCurveRadius),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: <Color>[startColor, endColor],
            ),
          ),
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: FurrowPattern(
                  tone: furrowTone,
                  lineCount: compact ? 5 : 7,
                  opacity: furrowTone == FurrowTone.ochre ? 0.14 : 0.18,
                ),
              ),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    spacing.lg,
                    compact ? spacing.md : spacing.lg,
                    spacing.lg,
                    effectiveBottom,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (leading != null ||
                          title != null ||
                          trailing != null)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            if (leading != null) ...<Widget>[
                              leading!,
                              SizedBox(width: spacing.sm),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  if (title != null && title!.isNotEmpty)
                                    Text(
                                      title!,
                                      style: (compact
                                              ? textStyles.headlineSmall
                                              : textStyles.headlineMedium)
                                          ?.copyWith(color: colors.heroText),
                                    ),
                                  if (subtitle != null &&
                                      subtitle!.isNotEmpty) ...<Widget>[
                                    SizedBox(height: spacing.xs),
                                    Text(
                                      subtitle!,
                                      style: textStyles.bodyMedium?.copyWith(
                                        color: colors.heroTextMuted,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (trailing != null) ...<Widget>[
                              SizedBox(width: spacing.sm),
                              trailing!,
                            ],
                          ],
                        ),
                      if (child != null) ...<Widget>[
                        if (leading != null ||
                            title != null ||
                            trailing != null)
                          SizedBox(height: compact ? spacing.md : spacing.lg),
                        child!,
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
