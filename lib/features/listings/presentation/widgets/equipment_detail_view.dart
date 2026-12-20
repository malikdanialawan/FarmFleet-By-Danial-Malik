import 'package:cached_network_image/cached_network_image.dart';
import 'package:farmfleet/core/config/cities.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/listings/domain/equipment_category_helper.dart';
import 'package:farmfleet/features/settings/domain/config_models.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EquipmentDetailView extends ConsumerStatefulWidget {
  const EquipmentDetailView({
    required this.equipment,
    this.categories,
    this.ownerPhotoUrl,
    super.key,
  });

  final Equipment equipment;
  final List<CategoryConfigItem>? categories;
  final String? ownerPhotoUrl;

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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final eq = widget.equipment;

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Photo gallery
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
                            return CachedNetworkImage(
                              imageUrl: photos[index],
                              fit: BoxFit.cover,
                              placeholder: (context, _) => ColoredBox(
                                color: colors.skeletonBase,
                                child: Align(
                                  alignment: AlignmentDirectional.center,
                                  child: SizedBox(
                                    width: sizes.progressSize,
                                    height: sizes.progressSize,
                                    child: CircularProgressIndicator(
                                      strokeWidth: sizes.progressStroke,
                                      color: colors.primary,
                                    ),
                                  ),
                                ),
                              ),
                              errorWidget: (context, _, _) => ColoredBox(
                                color: colors.surfaceSubtle,
                                child: Icon(
                                  Icons.broken_image_outlined,
                                  size: sizes.iconXl,
                                  color: colors.textMuted,
                                ),
                              ),
                            );
                          },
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

        // Pricing & operator card
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l10n.detailRatesHeading,
                style: textStyles.titleMedium,
              ),
              SizedBox(height: spacing.md),
              PriceText(
                amount: eq.ratePerDay,
                unitLabel: l10n.perDay,
                style: textStyles.headlineSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
                unitStyle: textStyles.bodyMedium?.copyWith(
                  color: colors.textMuted,
                ),
              ),
              if (eq.ratePerAcre != null && eq.ratePerAcre! > 0) ...<Widget>[
                SizedBox(height: spacing.sm),
                PriceText(
                  amount: eq.ratePerAcre!,
                  unitLabel: l10n.perAcre,
                ),
              ],
              if (eq.ratePerHour != null && eq.ratePerHour! > 0) ...<Widget>[
                SizedBox(height: spacing.sm),
                PriceText(
                  amount: eq.ratePerHour!,
                  unitLabel: l10n.perHour,
                ),
              ],
              SizedBox(height: spacing.md),
              Divider(
                height: spacing.lg,
                thickness: sizes.borderWidth,
                color: colors.borderSubtle,
              ),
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
              if (eq.depositAmount > 0) ...<Widget>[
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
                        Text(
                          l10n.depositDisplayLabel(
                            AppFormatters.formatPkr(eq.depositAmount),
                          ),
                          style: textStyles.titleSmall,
                        ),
                        SizedBox(height: spacing.xs),
                        Text(
                          l10n.depositAgreementNote,
                          style: textStyles.bodySmall?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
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
        SizedBox(height: spacing.lg),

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

        if (eq.blockedRanges.isNotEmpty) ...<Widget>[
          SizedBox(height: spacing.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.blockedDatesSectionTitle,
                  style: textStyles.titleMedium,
                ),
                SizedBox(height: spacing.sm),
                Wrap(
                  spacing: spacing.sm,
                  runSpacing: spacing.sm,
                  children: eq.blockedRanges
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

        if (eq.ownerName.trim().isNotEmpty) ...<Widget>[
          SizedBox(height: spacing.lg),
          AppCard(
            child: Row(
              children: <Widget>[
                AppAvatar(
                  name: eq.ownerName,
                  imageUrl: widget.ownerPhotoUrl,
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
                        eq.ownerName.trim(),
                        style: textStyles.titleMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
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
