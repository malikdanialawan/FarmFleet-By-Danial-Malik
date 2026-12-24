import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/theme/app_typography.dart';
import 'package:farmfleet/core/widgets/asset_photo.dart';
import 'package:farmfleet/core/widgets/furrow_pattern.dart';
import 'package:farmfleet/core/widgets/highlighted_headline.dart';
import 'package:farmfleet/features/settings/presentation/settings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Photo-backed seasonal card (160dp tall, 16px radius) with Field Green
/// gradient overlay, top-start ochre eyebrow pill, bottom-start 20sp headline
/// with ochre highlight, and bottom-end 40dp circular arrow button.
class SeasonCard extends ConsumerWidget {
  const SeasonCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.width = 280,
    this.height = 160,
    this.backgroundAssetPath,
    this.isActive = false,
    this.nowLabel,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final double width;
  final double height;
  final String? backgroundAssetPath;
  final bool isActive;
  final String? nowLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final lowData = ref.watch(lowDataModeProvider);

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(
        color: isActive ? colors.accent : colors.border,
        width: isActive ? 1.5 : sizes.borderWidth,
      ),
    );

    final asset = backgroundAssetPath ?? 'assets/images/hero_harvest.jpg';

    return SizedBox(
      width: width,
      height: height,
      child: Material(
        color: colors.brandGreen,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              if (!lowData)
                RepaintBoundary(
                  child: AssetPhoto(
                    assetPath: asset,
                    cacheWidth: 640,
                  ),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topCenter,
                    end: AlignmentDirectional.bottomCenter,
                    colors: <Color>[
                      colors.brandGreen.withValues(alpha: lowData ? 0.88 : 0.60),
                      colors.heroGradientEnd
                          .withValues(alpha: lowData ? 0.96 : 0.85),
                    ],
                  ),
                ),
              ),
              if (lowData)
                const FurrowPattern(
                  tone: FurrowTone.green,
                  lineCount: 5,
                  opacity: 0.14,
                ),
              Padding(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Flexible(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.accent,
                              borderRadius: sizes.pillBorderRadius,
                            ),
                            child: Padding(
                              padding: EdgeInsetsDirectional.symmetric(
                                horizontal: spacing.sm + 2,
                                vertical: spacing.xs,
                              ),
                              child: Text(
                                AppTypography.formatEyebrow(context, title),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textStyles.labelSmall?.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: colors.onAccent,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (isActive &&
                            nowLabel != null &&
                            nowLabel!.trim().isNotEmpty) ...<Widget>[
                          SizedBox(width: spacing.sm),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.brandGreen.withValues(alpha: 0.85),
                              borderRadius: sizes.pillBorderRadius,
                              border: Border.all(
                                color: colors.accent,
                                width: sizes.borderWidth,
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsetsDirectional.symmetric(
                                horizontal: spacing.sm,
                                vertical: spacing.xs / 2,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: colors.accent,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const SizedBox(width: 6, height: 6),
                                  ),
                                  SizedBox(width: spacing.xs),
                                  Text(
                                    nowLabel!,
                                    style: textStyles.labelSmall?.copyWith(
                                      color: colors.onBrandGreen,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Expanded(
                          child: HighlightedHeadline(
                            text: subtitle,
                            maxLines: 2,
                            style: textStyles.headlineSmall?.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: colors.onBrandGreen,
                              height: 1.25,
                            ),
                          ),
                        ),
                        SizedBox(width: spacing.md),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.onBrandGreen,
                            shape: BoxShape.circle,
                          ),
                          child: SizedBox(
                            width: 40,
                            height: 40,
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
