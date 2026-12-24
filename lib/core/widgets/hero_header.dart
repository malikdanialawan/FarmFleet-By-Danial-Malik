import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/asset_photo.dart';
import 'package:farmfleet/core/widgets/furrow_pattern.dart';
import 'package:farmfleet/features/settings/presentation/settings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bold tonal Field Green hero header with optional photo background,
/// furrow-line motif, and curved bottom. Automatically falls back to tonal
/// gradient when Low-data mode is enabled.
class HeroHeader extends ConsumerWidget {
  const HeroHeader({
    this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.child,
    this.darker = false,
    this.compact = false,
    this.bottomPadding,
    this.height,
    this.furrowTone = FurrowTone.green,
    this.backgroundAssetPath,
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
  final double? height;
  final FurrowTone furrowTone;
  final String? backgroundAssetPath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final lowDataMode = ref.watch(lowDataModeProvider);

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
        child: SizedBox(
          height: height,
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
                if (!lowDataMode &&
                    backgroundAssetPath != null &&
                    backgroundAssetPath!.trim().isNotEmpty) ...<Widget>[
                Positioned.fill(
                  child: RepaintBoundary(
                    child: AssetPhoto(
                      assetPath: backgroundAssetPath!,
                      cacheWidth: 1080,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.topCenter,
                        end: AlignmentDirectional.bottomCenter,
                        colors: <Color>[
                          (darker ? colors.adminHeroGradientStart : colors.brandGreen)
                              .withValues(alpha: 0.58),
                          (darker ? colors.adminHeroGradientEnd : colors.heroGradientEnd)
                              .withValues(alpha: 0.86),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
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
      ),
    );
  }
}
