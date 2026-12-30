import 'package:cached_network_image/cached_network_image.dart';
import 'package:farmfleet/core/theme/app_palette.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/widgets/asset_photo.dart';
import 'package:farmfleet/core/widgets/highlighted_headline.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/settings/presentation/settings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Clean sweeping curve at the bottom of the Home hero header.
class SweepingHeroClipper extends CustomClipper<Path> {
  const SweepingHeroClipper();

  @override
  Path getClip(Size size) {
    return Path()
      ..lineTo(0, size.height - 28)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height + 12,
        size.width,
        size.height - 28,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// Subtle curved field-furrow contour lines for the deep forest hero wash.
class HomeHeroCanvasPainter extends CustomPainter {
  const HomeHeroCanvasPainter({required this.lineColor});

  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15;

    for (var i = 0; i < 5; i++) {
      final y = size.height * 0.24 + (i * 26.0);
      final path = Path()
        ..moveTo(-24, y + 18)
        ..quadraticBezierTo(
          size.width * 0.48,
          y - 28,
          size.width + 24,
          y + 10,
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant HomeHeroCanvasPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor;
}

/// Subtle organic contour lines tucked in the corner of the dark AI card.
class BentoContourPainter extends CustomPainter {
  const BentoContourPainter({required this.lineColor});

  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (var i = 0; i < 3; i++) {
      final inset = 22.0 + i * 22.0;
      final path = Path()
        ..moveTo(size.width * 0.45, size.height)
        ..quadraticBezierTo(
          size.width * 0.72,
          size.height - inset - 16,
          size.width,
          size.height - inset,
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant BentoContourPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor;
}

/// Clean 20px-radius snapping season card with distinct tonal/photo treatment
/// and a strong dark-green/ink bottom scrim for crisp typography.
class SeasonSnapCard extends ConsumerWidget {
  const SeasonSnapCard({
    required this.title,
    required this.subtitle,
    required this.assetPath,
    required this.isActive,
    required this.nowLabel,
    required this.onTap,
    this.toneIndex = 0,
    super.key,
  });

  final String title;
  final String subtitle;
  final String assetPath;
  final bool isActive;
  final String nowLabel;
  final VoidCallback onTap;
  final int toneIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final lowData = ref.watch(lowDataModeProvider);

    final (Color startTone, Color endTone) = switch (toneIndex % 3) {
      0 => (AppPalette.fieldGreenDeep, AppPalette.ink),
      1 => (AppPalette.fieldGreen, AppPalette.fieldGreenDeep),
      _ => (AppPalette.fieldGreenDarker, AppPalette.ink),
    };

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: context.cardShadow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: <Color>[startTone, endTone],
                  ),
                ),
              ),
              if (!lowData)
                RepaintBoundary(
                  child: ColorFiltered(
                    colorFilter: ColorFilter.mode(
                      AppPalette.fieldGreenDeep.withValues(alpha: 0.32),
                      BlendMode.srcATop,
                    ),
                    child: AssetPhoto(
                      assetPath: assetPath,
                      cacheWidth: 720,
                    ),
                  ),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      AppPalette.fieldGreenDeep.withValues(alpha: 0.18),
                      AppPalette.ink.withValues(alpha: 0.88),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: isActive
                            ? colors.accent
                            : AppPalette.bone.withValues(alpha: 0.18),
                        borderRadius: sizes.pillBorderRadius,
                      ),
                      child: Padding(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: spacing.md,
                          vertical: 4,
                        ),
                        child: Text(
                          isActive ? nowLabel : title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textStyles.labelSmall?.copyWith(
                            color: isActive ? colors.onAccent : colors.heroText,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Expanded(
                          child: HighlightedHeadline(
                            text: subtitle,
                            maxLines: 2,
                            style: textStyles.titleMedium?.copyWith(
                              color: colors.heroText,
                              fontWeight: FontWeight.w800,
                              height: 1.25,
                            ),
                          ),
                        ),
                        SizedBox(width: spacing.sm),
                        Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            color: AppPalette.bone,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: AppPalette.ink,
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

/// Clean 20px-radius Featured Machine carousel card with 16:10 photo,
/// strong bottom scrim, high-contrast Featured micro-badge, aligned ochre
/// price capsule, and crisp info panel below.
class FeaturedMachineCarouselCard extends ConsumerStatefulWidget {
  const FeaturedMachineCarouselCard({
    required this.equipment,
    required this.cityLabel,
    required this.perDayLabel,
    required this.featuredLabel,
    required this.operatorLabel,
    required this.onTap,
    super.key,
  });

  final Equipment equipment;
  final String cityLabel;
  final String perDayLabel;
  final String featuredLabel;
  final String operatorLabel;
  final VoidCallback onTap;

  @override
  ConsumerState<FeaturedMachineCarouselCard> createState() =>
      _FeaturedMachineCarouselCardState();
}

class _FeaturedMachineCarouselCardState
    extends ConsumerState<FeaturedMachineCarouselCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final lowData = ref.watch(lowDataModeProvider);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final eq = widget.equipment;
    final hasPhoto = !lowData && eq.photos.isNotEmpty;

    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: (_pressed && !disableAnimations) ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            widget.onTap();
          },
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: colors.borderSubtle,
                width: sizes.borderWidth,
              ),
              boxShadow: context.cardShadow,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        Hero(
                          tag: 'equipment-photo-${eq.id}',
                          child: hasPhoto
                              ? CachedNetworkImage(
                                  imageUrl: eq.photos.first,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, _, _) =>
                                      _fallbackPhotoBox(colors),
                                )
                              : _fallbackPhotoBox(colors),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: <Color>[
                                Colors.transparent,
                                AppPalette.ink.withValues(alpha: 0.72),
                              ],
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          top: spacing.sm + 2,
                          end: spacing.sm + 2,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.accentContainer,
                              borderRadius: sizes.pillBorderRadius,
                            ),
                            child: Padding(
                              padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              child: Text(
                                widget.featuredLabel,
                                style: textStyles.labelSmall?.copyWith(
                                  color: AppPalette.ink,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          start: spacing.md,
                          bottom: spacing.sm + 2,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.accent,
                              borderRadius: sizes.pillBorderRadius,
                            ),
                            child: Padding(
                              padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              child: Text(
                                '${AppFormatters.formatPkr(eq.ratePerDay)} ${widget.perDayLabel}',
                                style: textStyles.labelSmall?.copyWith(
                                  color: AppPalette.ink,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsetsDirectional.all(spacing.md),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                eq.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textStyles.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.location_on_outlined,
                                    size: 14,
                                    color: colors.textMuted,
                                  ),
                                  const SizedBox(width: 2),
                                  Flexible(
                                    child: Text(
                                      eq.operatorAvailable
                                          ? '${widget.cityLabel} · ${widget.operatorLabel}'
                                          : widget.cityLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textStyles.labelSmall?.copyWith(
                                        color: colors.textMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: spacing.sm),
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: colors.onPrimary,
                          ),
                        ),
                      ],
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

  Widget _fallbackPhotoBox(AppColorTokens colors) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppPalette.fieldGreen, AppPalette.fieldGreenDeep],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.agriculture_rounded,
          size: 46,
          color: colors.heroText.withValues(alpha: 0.45),
        ),
      ),
    );
  }
}

/// Balanced 60/40 Bento block: dark-ink AI Copilot card + stacked Active Season
/// and clean Sage browse tile (zero broken notches, zero giant yellow cards).
class HomeBentoBlock extends StatelessWidget {
  const HomeBentoBlock({
    required this.aiTitle,
    required this.aiSubtitle,
    required this.aiCta,
    required this.seasonTitle,
    required this.seasonSubtitle,
    required this.requestTitle,
    required this.onAiTap,
    required this.onSeasonTap,
    required this.onRequestTap,
    super.key,
  });

  final String aiTitle;
  final String aiSubtitle;
  final String aiCta;
  final String seasonTitle;
  final String seasonSubtitle;
  final String requestTitle;
  final VoidCallback onAiTap;
  final VoidCallback onSeasonTap;
  final VoidCallback onRequestTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Left (~60%): Deep Ink / Forest AI Copilot card
          Expanded(
            flex: 3,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                onAiTap();
              },
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.capsuleDarkBg,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: context.cardShadow,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    children: <Widget>[
                      Positioned.fill(
                        child: CustomPaint(
                          painter: BentoContourPainter(
                            lineColor: colors.heroText.withValues(alpha: 0.08),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.all(spacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: colors.accent.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.auto_awesome_rounded,
                                color: colors.accent,
                                size: sizes.iconMd,
                              ),
                            ),
                            SizedBox(height: spacing.md),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  aiTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textStyles.titleMedium?.copyWith(
                                    color: context.onCapsuleDark,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  aiSubtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textStyles.labelSmall?.copyWith(
                                    color: context.onCapsuleDark
                                        .withValues(alpha: 0.72),
                                  ),
                                ),
                                SizedBox(height: spacing.sm + 2),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: colors.accent,
                                    borderRadius: sizes.pillBorderRadius,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsetsDirectional.symmetric(
                                      horizontal: 12,
                                      vertical: 5,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Text(
                                          aiCta,
                                          style: textStyles.labelSmall?.copyWith(
                                            color: AppPalette.ink,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 13,
                                          color: AppPalette.ink,
                                        ),
                                      ],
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
            ),
          ),
          const SizedBox(width: 12),

          // Right (~40%): Stacked white Season tile + Sage browse tile
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      onSeasonTap();
                    },
                    child: Container(
                      padding: EdgeInsetsDirectional.all(spacing.md),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: colors.borderSubtle,
                          width: sizes.borderWidth,
                        ),
                        boxShadow: context.cardShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Icon(
                            Icons.wb_sunny_outlined,
                            size: sizes.iconMd,
                            color: colors.primary,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                seasonTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textStyles.labelMedium?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                seasonSubtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textStyles.labelSmall?.copyWith(
                                  color: colors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      onRequestTap();
                    },
                    child: Container(
                      padding: EdgeInsetsDirectional.all(spacing.md),
                      decoration: BoxDecoration(
                        color: context.sageSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: colors.primary.withValues(alpha: 0.16),
                          width: sizes.borderWidth,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Icon(
                            Icons.explore_outlined,
                            size: sizes.iconMd,
                            color: colors.primary,
                          ),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  requestTitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textStyles.labelSmall?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w800,
                                    height: 1.15,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 15,
                                color: colors.primary,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact, balanced horizontal Near You card (~108dp tall):
/// 90dp rounded photo + concise info + prominent price + trailing arrow button.
class HomeShowcaseMachineCard extends ConsumerStatefulWidget {
  const HomeShowcaseMachineCard({
    required this.equipment,
    required this.categoryLabel,
    required this.cityLabel,
    required this.perDayLabel,
    required this.availableLabel,
    required this.onTap,
    super.key,
  });

  final Equipment equipment;
  final String categoryLabel;
  final String cityLabel;
  final String perDayLabel;
  final String availableLabel;
  final VoidCallback onTap;

  @override
  ConsumerState<HomeShowcaseMachineCard> createState() =>
      _HomeShowcaseMachineCardState();
}

class _HomeShowcaseMachineCardState
    extends ConsumerState<HomeShowcaseMachineCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final lowData = ref.watch(lowDataModeProvider);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final eq = widget.equipment;
    final hasPhoto = !lowData && eq.photos.isNotEmpty;

    final metaParts = <String>[
      widget.cityLabel,
      if (eq.specs.hp != null && eq.specs.hp! > 0) '${eq.specs.hp} HP',
      if (eq.specs.modelYear != null && eq.specs.modelYear! > 0)
        '${eq.specs.modelYear}',
    ];

    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: (_pressed && !disableAnimations) ? 0.985 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            widget.onTap();
          },
          child: Container(
            padding: const EdgeInsetsDirectional.all(12),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: colors.borderSubtle,
                width: sizes.borderWidth,
              ),
              boxShadow: context.cardShadow,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 88,
                    height: 88,
                    child: hasPhoto
                        ? CachedNetworkImage(
                            imageUrl: eq.photos.first,
                            fit: BoxFit.cover,
                            errorWidget: (_, _, _) => _photoFallback(colors),
                          )
                        : _photoFallback(colors),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        eq.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textStyles.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        metaParts.join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textStyles.labelSmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: <Widget>[
                          Text(
                            AppFormatters.formatPkr(eq.ratePerDay),
                            style: textStyles.titleSmall?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.perDayLabel,
                            style: textStyles.labelSmall?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: context.sageSurface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _photoFallback(AppColorTokens colors) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppPalette.fieldGreen, AppPalette.fieldGreenDeep],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.agriculture_rounded,
          size: 30,
          color: colors.heroText.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}

/// Clean 20px-radius skeleton matching the Home carousel card geometry.
class HomeCarouselSkeleton extends StatelessWidget {
  const HomeCarouselSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      height: 224,
      child: Row(
        children: <Widget>[
          Expanded(
            flex: 5,
            child: Container(
              decoration: BoxDecoration(
                color: colors.skeletonBase,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 1,
            child: Container(
              decoration: BoxDecoration(
                color: colors.skeletonBase,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
