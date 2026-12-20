import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Safe asset photo with [cacheWidth], [errorBuilder], and a tonal Field Green
/// gradient fallback so a missing asset never crashes.
class AssetPhoto extends StatelessWidget {
  const AssetPhoto({
    required this.assetPath,
    this.cacheWidth = 960,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    super.key,
  });

  final String assetPath;
  final int cacheWidth;
  final BoxFit fit;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Image.asset(
      assetPath,
      fit: fit,
      alignment: alignment,
      cacheWidth: cacheWidth,
      gaplessPlayback: true,
      errorBuilder: (context, _, _) => DecoratedBox(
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
      ),
    );
  }
}
