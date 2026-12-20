import 'package:cached_network_image/cached_network_image.dart';
import 'package:farmfleet/core/config/cities.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/listings/domain/equipment_category_helper.dart';
import 'package:farmfleet/features/settings/domain/config_models.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Resolves trust & plan badges for an owner (`Top Lender` when avg >= 4.5 and
/// completed >= 20, `Plus`/`Pro` from effective plan, and `Verified`).
List<BadgePillType> buildOwnerBadgeTypes(AppUser owner) {
  final badges = <BadgePillType>[];
  if (owner.verified) {
    badges.add(BadgePillType.verified);
  }
  final avg = owner.averageRating ?? 0.0;
  if (avg >= 4.5 && owner.completedRentals >= 20) {
    badges.add(BadgePillType.topLender);
  }
  final effPlan = owner.effectivePlan();
  if (effPlan == UserPlan.pro) {
    badges.add(BadgePillType.pro);
  } else if (effPlan == UserPlan.plus) {
    badges.add(BadgePillType.plus);
  }
  return badges;
}

class EquipmentDetailView extends ConsumerStatefulWidget {
  const EquipmentDetailView({
    required this.equipment,
    this.categories,
    this.ownerPhotoUrl,
    this.owner,
    this.onOwnerTap,
    this.enableGalleryZoom = true,
    this.showGallery = true,
    super.key,
  });

  final Equipment equipment;
  final List<CategoryConfigItem>? categories;
  final String? ownerPhotoUrl;
  final AppUser? owner;
  final VoidCallback? onOwnerTap;
  final bool enableGalleryZoom;
  final bool showGallery;

  @override
  ConsumerState<EquipmentDetailView> createState() =>
      _EquipmentDetailViewState();
}

class _EquipmentDetailViewState extends ConsumerState<EquipmentDetailView> {
  int _currentPhotoIndex = 0;

  String _localizedFuel(String rawFuel, AppLocalizations l10n) {
    return switch (rawFuel.trim().toLowerCase()) {
      'diesel' => l10n.fuelDiesel,
      'petrol' => l10n.fuelPetrol,
      'electric' => l10n.fuelElectric,
      'none' => l10n.fuelNone,
      _ => rawFuel,
    };
  }

  void _openZoomGallery(List<String> photos, int initialIndex) {
    if (!widget.enableGalleryZoom || photos.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _ZoomableGalleryModal(
          photos: photos,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final eq = widget.equipment;
    final owner = widget.owner;

    final photos = eq.photos;
    final safeIndex = photos.isEmpty
        ? 0
        : _currentPhotoIndex.clamp(0, photos.length - 1);

    final cityLabel =
        findSupportedCity(eq.city)?.localizedName(locale) ?? eq.city;
    final categoryLabel = EquipmentCategoryHelper.localizedLabel(
      eq.category,
      locale: locale,
      l10n: l10n,
      categories: widget.categories,
    );
    final categoryIcon = EquipmentCategoryHelper.iconForCategory(eq.category);
    final displayTitle = eq.title.trim().isEmpty
        ? l10n.untitledDraftLabel
        : eq.title.trim();

    final String operatorText;
    if (eq.operatorAvailable) {
      if (eq.operatorFeePerDay > 0) {
        operatorText = l10n.operatorWithFeeNote(
          AppFormatters.formatPkr(eq.operatorFeePerDay),
        );
      } else {
        operatorText = l10n.operatorIncludedNote;
      }
    } else {
      operatorText = l10n.operatorNotIncludedNote;
    }

    final specsChips = <Widget>[
      _SpecChip(
        icon: categoryIcon,
        label: categoryLabel,
      ),
      if (eq.specs.hp != null && eq.specs.hp! > 0)
        _SpecChip(
          icon: Icons.bolt_outlined,
          label: l10n.specChipHp(eq.specs.hp!),
        ),
      if (eq.specs.modelYear != null && eq.specs.modelYear! > 0)
        _SpecChip(
          icon: Icons.calendar_today_outlined,
          label: l10n.specChipYear(eq.specs.modelYear!),
        ),
      if (eq.specs.fuel != null && eq.specs.fuel!.trim().isNotEmpty)
        _SpecChip(
          icon: Icons.local_gas_station_outlined,
          label: _localizedFuel(eq.specs.fuel!, l10n),
        ),
    ];

    final unavailableRanges = <({DateTime start, DateTime end})>[
      ...eq.blockedRanges.map((r) => (start: r.start, end: r.end)),
      ...eq.bookedRanges.map((r) => (start: r.start, end: r.end)),
    ];

    final resolvedOwnerName =
        (owner != null && owner.name.trim().isNotEmpty)
        ? owner.name.trim()
        : eq.ownerName.trim();
    final resolvedOwnerPhoto =
        (owner != null && owner.photoUrl.trim().isNotEmpty)
        ? owner.photoUrl.trim()
        : widget.ownerPhotoUrl;
    final ownerBadges = owner != null
        ? buildOwnerBadgeTypes(owner)
        : const <BadgePillType>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Photo gallery (tap to zoom)
        if (widget.showGallery) ...<Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceSubtle,
              borderRadius: sizes.cardBorderRadius,
              border: Border.all(
                color: colors.border,
                width: sizes.borderWidth,
              ),
            ),
            child: ClipRRect(
              borderRadius: sizes.cardBorderRadius,
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: photos.isEmpty
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            categoryIcon,
                            size: sizes.iconXl,
                            color: colors.textMuted,
                          ),
                          SizedBox(height: spacing.sm),
                          Text(
                            l10n.noPhotosPlaceholder,
                            style: textStyles.bodyMedium?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                        ],
                      )
                    : Stack(
                        fit: StackFit.expand,
                        children: <Widget>[
                          PageView.builder(
                            itemCount: photos.length,
                            onPageChanged: (idx) {
                              setState(() {
                                _currentPhotoIndex = idx;
                              });
                            },
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                onTap: widget.enableGalleryZoom
                                    ? () => _openZoomGallery(photos, index)
                                    : null,
                                child: index == 0
                                    ? Hero(
                                        tag: 'equip-photo-${eq.id}',
                                        child: CachedNetworkImage(
                                          imageUrl: photos[index],
                                          fit: BoxFit.cover,
                                          placeholder: (context, _) =>
                                              ColoredBox(
                                            color: colors.skeletonBase,
                                            child: Align(
                                              alignment:
                                                  AlignmentDirectional.center,
                                              child: SizedBox(
                                                width: sizes.progressSize,
                                                height: sizes.progressSize,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth:
                                                      sizes.progressStroke,
                                                  color: colors.primary,
                                                ),
                                              ),
                                            ),
                                          ),
                                          errorWidget: (context, _, _) =>
                                              ColoredBox(
                                            color: colors.surfaceSubtle,
                                            child: Icon(
                                              Icons.broken_image_outlined,
                                              size: sizes.iconXl,
                                              color: colors.textMuted,
                                            ),
                                          ),
                                        ),
                                      )
                                    : CachedNetworkImage(
                                        imageUrl: photos[index],
                                        fit: BoxFit.cover,
                                        placeholder: (context, _) => ColoredBox(
                                          color: colors.skeletonBase,
                                          child: Align(
                                            alignment:
                                                AlignmentDirectional.center,
                                            child: SizedBox(
                                              width: sizes.progressSize,
                                              height: sizes.progressSize,
                                              child: CircularProgressIndicator(
                                                strokeWidth:
                                                    sizes.progressStroke,
                                                color: colors.primary,
                                              ),
                                            ),
                                          ),
                                        ),
                                        errorWidget: (context, _, _) =>
                                            ColoredBox(
                                          color: colors.surfaceSubtle,
                                          child: Icon(
                                            Icons.broken_image_outlined,
                                            size: sizes.iconXl,
                                            color: colors.textMuted,
                                          ),
                                        ),
                                      ),
                              );
                            },
                          ),
                          if (widget.enableGalleryZoom)
                            PositionedDirectional(
                              top: spacing.md,
                              end: spacing.md,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: colors.surface,
                                  borderRadius: sizes.pillBorderRadius,
                                  border: Border.all(
                                    color: colors.border,
                                    width: sizes.borderWidth,
                                  ),
                                ),
                                child: IconButton(
                                  tooltip: l10n.zoomPhotoHint,
                                  onPressed: () =>
                                      _openZoomGallery(photos, safeIndex),
                                  icon: Icon(
                                    Icons.zoom_out_map_rounded,
                                    size: sizes.iconMd,
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          PositionedDirectional(
                            bottom: spacing.md,
                            end: spacing.md,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: sizes.pillBorderRadius,
                                border: Border.all(
                                  color: colors.border,
                                  width: sizes.borderWidth,
                                ),
                              ),
                              child: Padding(
                                padding: EdgeInsetsDirectional.symmetric(
                                  horizontal: spacing.md,
                                  vertical: spacing.xs,
                                ),
                                child: Text(
                                  l10n.galleryCounter(
                                    safeIndex + 1,
                                    photos.length,
                                  ),
                                  textDirection: TextDirection.ltr,
                                  style: textStyles.labelMedium?.copyWith(
                                    color: colors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          SizedBox(height: spacing.lg),
        ],

        // Title, badges & city
        Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            if (eq.isFeatured) const BadgePill(type: BadgePillType.featured),
            StatusPill(
              label: eq.isAvailable ? l10n.availableLabel : l10n.statusPaused,
              variant: eq.isAvailable
                  ? StatusPillVariant.success
                  : StatusPillVariant.neutral,
            ),
          ],
        ),
        SizedBox(height: spacing.sm),
        Text(
          displayTitle,
          style: textStyles.headlineSmall,
        ),
        if (cityLabel.trim().isNotEmpty) ...<Widget>[
          SizedBox(height: spacing.xs),
          Row(
            children: <Widget>[
              Icon(
                Icons.location_on_outlined,
                size: sizes.iconMd,
                color: colors.textMuted,
              ),
              SizedBox(width: spacing.xs),
              Expanded(
                child: Text(
                  cityLabel,
                  style: textStyles.bodyMedium?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
        SizedBox(height: spacing.lg),

        // Green price band with ochre price + operator & deposit
        AppCard(
          padding: EdgeInsetsDirectional.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.brandGreen,
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.all(spacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.detailRatesHeading,
                        style: textStyles.labelMedium?.copyWith(
                          color: colors.heroTextMuted,
                        ),
                      ),
                      SizedBox(height: spacing.xs),
                      CountUpNumber(
                        target: eq.ratePerDay.round(),
                        builder: (context, animatedRate) => PriceText(
                          amount: animatedRate,
                          unitLabel: l10n.perDay,
                          style: textStyles.displayMedium?.copyWith(
                            color: colors.accent,
                            fontWeight: FontWeight.w800,
                          ),
                          unitStyle: textStyles.bodyMedium?.copyWith(
                            color: colors.heroTextMuted,
                          ),
                        ),
                      ),
                      if ((eq.ratePerAcre != null && eq.ratePerAcre! > 0) ||
                          (eq.ratePerHour != null && eq.ratePerHour! > 0)) ...<Widget>[
                        SizedBox(height: spacing.sm),
                        Wrap(
                          spacing: spacing.md,
                          runSpacing: spacing.xs,
                          children: <Widget>[
                            if (eq.ratePerAcre != null && eq.ratePerAcre! > 0)
                              PriceText(
                                amount: eq.ratePerAcre!,
                                unitLabel: l10n.perAcre,
                                style: textStyles.titleSmall?.copyWith(
                                  color: colors.onBrandGreen,
                                ),
                                unitStyle: textStyles.bodySmall?.copyWith(
                                  color: colors.heroTextMuted,
                                ),
                              ),
                            if (eq.ratePerHour != null && eq.ratePerHour! > 0)
                              PriceText(
                                amount: eq.ratePerHour!,
                                unitLabel: l10n.perHour,
                                style: textStyles.titleSmall?.copyWith(
                                  color: colors.onBrandGreen,
                                ),
                                unitStyle: textStyles.bodySmall?.copyWith(
                                  color: colors.heroTextMuted,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          eq.operatorAvailable
                              ? Icons.person_pin_outlined
                              : Icons.person_off_outlined,
                          size: sizes.iconMd,
                          color: eq.operatorAvailable
                              ? colors.primary
                              : colors.textMuted,
                        ),
                        SizedBox(width: spacing.sm),
                        Expanded(
                          child: Text(
                            operatorText,
                            style: textStyles.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: spacing.md),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.surfaceSubtle,
                        borderRadius: sizes.cardBorderRadius,
                        border: Border.all(
                          color: colors.borderSubtle,
                          width: sizes.borderWidth,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsetsDirectional.all(spacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            if (eq.depositAmount > 0) ...<Widget>[
                              Text(
                                l10n.depositDisplayLabel(
                                  AppFormatters.formatPkr(eq.depositAmount),
                                ),
                                style: textStyles.titleSmall,
                              ),
                              SizedBox(height: spacing.xs),
                            ],
                            Text(
                              l10n.depositShortNote,
                              style: textStyles.bodySmall?.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: spacing.lg),

        // Specifications chips
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.detailSpecsHeading,
                style: textStyles.titleMedium,
              ),
              SizedBox(height: spacing.md),
              Wrap(
                spacing: spacing.sm,
                runSpacing: spacing.sm,
                children: specsChips,
              ),
            ],
          ),
        ),
        SizedBox(height: spacing.md),
        FurrowDivider(verticalPadding: spacing.xs),
        SizedBox(height: spacing.md),

        // Description
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.detailDescriptionHeading,
                style: textStyles.titleMedium,
              ),
              SizedBox(height: spacing.sm),
              Text(
                eq.description.trim().isNotEmpty
                    ? eq.description.trim()
                    : l10n.noDescriptionProvided,
                style: textStyles.bodyMedium?.copyWith(
                  color: eq.description.trim().isNotEmpty
                      ? colors.textPrimary
                      : colors.textMuted,
                ),
              ),
            ],
          ),
        ),

        // Unavailable dates (blocked + booked)
        if (unavailableRanges.isNotEmpty) ...<Widget>[
          SizedBox(height: spacing.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.unavailableDatesHeading,
                  style: textStyles.titleMedium,
                ),
                SizedBox(height: spacing.sm),
                Wrap(
                  spacing: spacing.sm,
                  runSpacing: spacing.sm,
                  children: unavailableRanges
                      .map((range) {
                        return _SpecChip(
                          icon: Icons.event_busy_outlined,
                          label: l10n.dateRangeChipLabel(
                            AppFormatters.formatDate(range.start),
                            AppFormatters.formatDate(range.end),
                          ),
                        );
                      })
                      .toList(growable: false),
                ),
              ],
            ),
          ),
        ],

        // Owner card with AccentEdge
        if (resolvedOwnerName.isNotEmpty || owner != null) ...<Widget>[
          SizedBox(height: spacing.lg),
          AccentEdge(
            tone: AccentEdgeTone.featured,
            onTap: widget.onOwnerTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    AppAvatar(
                      name: resolvedOwnerName,
                      imageUrl: resolvedOwnerPhoto,
                      size: sizes.avatarMd,
                    ),
                    SizedBox(width: spacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.listedByHeading,
                            style: textStyles.bodySmall?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                          Text(
                            resolvedOwnerName,
                            style: textStyles.titleMedium,
                          ),
                          if (owner != null) ...<Widget>[
                            SizedBox(height: spacing.xs),
                            Wrap(
                              spacing: spacing.sm,
                              runSpacing: spacing.xs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: <Widget>[
                                RatingStars.fromCounts(
                                  ratingSum: owner.ratingSum,
                                  ratingCount: owner.ratingCount,
                                  starSize: sizes.iconSm,
                                ),
                                Text(
                                  '· ${l10n.completedRentalsCount(owner.completedRentals)}',
                                  style: textStyles.bodySmall?.copyWith(
                                    color: colors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                      if (owner != null) ...<Widget>[
                        SizedBox(width: spacing.sm),
                        TrustRing(
                          ratingSum: owner.ratingSum,
                          ratingCount: owner.ratingCount,
                          newLabel: l10n.ratingNew,
                          size: 48,
                        ),
                      ],
                      if (widget.onOwnerTap != null)
                        Icon(
                          Icons.chevron_right_rounded,
                          size: sizes.iconLg,
                          color: colors.textMuted,
                        ),
                    ],
                  ),
                if (ownerBadges.isNotEmpty) ...<Widget>[
                  SizedBox(height: spacing.md),
                  Wrap(
                    spacing: spacing.xs,
                    runSpacing: spacing.xs,
                    children: ownerBadges.map((type) {
                      final (TrustBadgeKind kind, String label) = switch (type) {
                        BadgePillType.verified => (
                            TrustBadgeKind.verified,
                            l10n.badgeVerified,
                          ),
                        BadgePillType.topLender => (
                            TrustBadgeKind.topLender,
                            l10n.badgeTopLender,
                          ),
                        BadgePillType.plus => (
                            TrustBadgeKind.plus,
                            l10n.badgePlus,
                          ),
                        BadgePillType.pro => (
                            TrustBadgeKind.pro,
                            l10n.badgePro,
                          ),
                        BadgePillType.featured => (
                            TrustBadgeKind.verified,
                            l10n.badgeFeatured,
                          ),
                      };
                      return TrustBadge(kind: kind, label: label);
                    }).toList(growable: false),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ZoomableGalleryModal extends StatefulWidget {
  const _ZoomableGalleryModal({
    required this.photos,
    required this.initialIndex,
  });

  final List<String> photos;
  final int initialIndex;

  @override
  State<_ZoomableGalleryModal> createState() => _ZoomableGalleryModalState();
}

class _ZoomableGalleryModalState extends State<_ZoomableGalleryModal> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, widget.photos.length - 1);
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(
          l10n.galleryCounter(_currentIndex + 1, widget.photos.length),
        ),
        leading: IconButton(
          tooltip: l10n.closeAction,
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
        ),
      ),
      body: SafeArea(
        child: PageView.builder(
          controller: _pageController,
          itemCount: widget.photos.length,
          onPageChanged: (idx) {
            setState(() {
              _currentIndex = idx;
            });
          },
          itemBuilder: (context, index) {
            return InteractiveViewer(
              minScale: 1.0,
              maxScale: 4.0,
              child: Padding(
                padding: EdgeInsetsDirectional.all(spacing.md),
                child: Align(
                  alignment: AlignmentDirectional.center,
                  child: CachedNetworkImage(
                    imageUrl: widget.photos[index],
                    fit: BoxFit.contain,
                    errorWidget: (_, _, _) => Icon(
                      Icons.broken_image_outlined,
                      size: sizes.iconXl,
                      color: colors.textMuted,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SpecChip extends StatelessWidget {
  const _SpecChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: sizes.cardBorderRadius,
        border: Border.all(
          color: colors.border,
          width: sizes.borderWidth,
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: spacing.md,
          vertical: spacing.sm,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: sizes.iconSm, color: colors.primary),
            SizedBox(width: spacing.xs),
            Text(
              label,
              style: textStyles.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
