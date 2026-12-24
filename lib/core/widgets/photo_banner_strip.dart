import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/asset_photo.dart';
import 'package:farmfleet/core/widgets/furrow_pattern.dart';
import 'package:farmfleet/features/settings/presentation/settings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Decorative 120dp photo banner strip (Pattern C) with Field Green overlay
/// and automatic Low-data / missing-asset gradient fallback.
class PhotoBannerStrip extends ConsumerWidget {
  const PhotoBannerStrip({
    required this.assetPath,
    this.title,
    this.height = 120,
    super.key,
  });

  final String assetPath;
  final String? title;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final lowData = ref.watch(lowDataModeProvider);

    return ClipRRect(
      borderRadius: sizes.cardBorderRadius,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: <Color>[
                colors.heroGradientStart,
                colors.heroGradientEnd,
              ],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              if (!lowData)
                RepaintBoundary(
                  child: AssetPhoto(
                    assetPath: assetPath,
                    cacheWidth: 960,
                  ),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topCenter,
                    end: AlignmentDirectional.bottomCenter,
                    colors: <Color>[
                      colors.brandGreen.withValues(alpha: 0.56),
                      colors.heroGradientEnd.withValues(alpha: 0.84),
                    ],
                  ),
                ),
              ),
              const FurrowPattern(
                tone: FurrowTone.green,
                lineCount: 4,
                opacity: 0.14,
              ),
              if (title != null && title!.trim().isNotEmpty)
                Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: Padding(
                    padding: EdgeInsetsDirectional.all(spacing.lg),
                    child: Text(
                      title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textStyles.titleLarge?.copyWith(
                        color: colors.heroText,
                        fontWeight: FontWeight.w800,
                      ),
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
