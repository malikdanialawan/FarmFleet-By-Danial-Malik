import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:farmfleet/core/services/image_service.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/presentation/widgets/inline_alert_banner.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

@immutable
class WizardPhotoEntry {
  const WizardPhotoEntry({
    required this.localId,
    this.localFile,
    this.remoteUrl,
    this.progress = 0.0,
    this.isUploading = false,
    this.errorMessage,
  });

  final String localId;
  final File? localFile;
  final String? remoteUrl;
  final double progress;
  final bool isUploading;
  final String? errorMessage;

  bool get isUploaded =>
      remoteUrl != null && remoteUrl!.trim().isNotEmpty && !isUploading;

  bool get hasFailed =>
      !isUploading &&
      (remoteUrl == null || remoteUrl!.trim().isEmpty) &&
      errorMessage != null;

  WizardPhotoEntry copyWith({
    File? localFile,
    String? remoteUrl,
    double? progress,
    bool? isUploading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WizardPhotoEntry(
      localId: localId,
      localFile: localFile ?? this.localFile,
      remoteUrl: remoteUrl ?? this.remoteUrl,
      progress: progress ?? this.progress,
      isUploading: isUploading ?? this.isUploading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class WizardPhotoGrid extends StatelessWidget {
  const WizardPhotoGrid({
    required this.entries,
    required this.maxPhotos,
    required this.effectivePlan,
    required this.isOffline,
    required this.onPickSource,
    required this.onRetryUpload,
    required this.onRemove,
    required this.onReorder,
    required this.onOpenPlans,
    this.validationError,
    super.key,
  });

  final List<WizardPhotoEntry> entries;
  final int maxPhotos;
  final UserPlan effectivePlan;
  final bool isOffline;
  final ValueChanged<AppImageSource> onPickSource;
  final ValueChanged<String> onRetryUpload;
  final ValueChanged<String> onRemove;
  final void Function(int oldIndex, int newIndex) onReorder;
  final VoidCallback onOpenPlans;
  final String? validationError;

  String _planDisplayName(UserPlan plan, AppLocalizations l10n) {
    return switch (plan) {
      UserPlan.free => l10n.planFree,
      UserPlan.plus => l10n.badgePlus,
      UserPlan.pro => l10n.badgePro,
    };
  }

  Future<void> _showSourceSheet(BuildContext context) async {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    final chosen = await showModalBottomSheet<AppImageSource>(
      context: context,
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(sizes.radius)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsetsDirectional.all(spacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  l10n.addPhotoAction,
                  style: textStyles.titleLarge,
                ),
                SizedBox(height: spacing.md),
                AppCard(
                  onTap: () =>
                      Navigator.of(sheetContext).pop(AppImageSource.camera),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.photo_camera_outlined,
                        size: sizes.iconLg,
                        color: colors.primary,
                      ),
                      SizedBox(width: spacing.md),
                      Expanded(
                        child: Text(
                          l10n.photoSourceCamera,
                          style: textStyles.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: spacing.sm),
                AppCard(
                  onTap: () =>
                      Navigator.of(sheetContext).pop(AppImageSource.gallery),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.photo_library_outlined,
                        size: sizes.iconLg,
                        color: colors.primary,
                      ),
                      SizedBox(width: spacing.md),
                      Expanded(
                        child: Text(
                          l10n.photoSourceGallery,
                          style: textStyles.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: spacing.sm),
                AppButton.text(
                  label: l10n.cancelAction,
                  isExpanded: true,
                  onPressed: () => Navigator.of(sheetContext).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (chosen != null) {
      onPickSource(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    final canAddMore = entries.length < maxPhotos;
    final anyUploading = entries.any((e) => e.isUploading);
    final uploadedCount = entries.where((e) => e.isUploaded).length;
    final canReorder = !anyUploading && entries.length <= maxPhotos;
    final totalGridTiles = entries.length + (canAddMore ? 1 : 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              l10n.photosCountUsage(entries.length, maxPhotos),
              style: textStyles.titleSmall,
            ),
            if (effectivePlan == UserPlan.pro)
              const BadgePill(type: BadgePillType.pro)
            else if (effectivePlan == UserPlan.plus)
              const BadgePill(type: BadgePillType.plus),
          ],
        ),
        SizedBox(height: spacing.md),

        if (isOffline) ...<Widget>[
          InlineAlertBanner(
            message: l10n.offlinePhotoUploadBlocked,
            tone: InlineAlertTone.info,
          ),
          SizedBox(height: spacing.md),
        ],

        if (validationError != null &&
            validationError!.trim().isNotEmpty) ...<Widget>[
          InlineAlertBanner(
            message: validationError!,
            tone: InlineAlertTone.error,
          ),
          SizedBox(height: spacing.md),
        ],

        if (entries.length > maxPhotos) ...<Widget>[
          InlineAlertBanner(
            message: l10n.photoExcessPlanNote(entries.length, maxPhotos),
            tone: InlineAlertTone.info,
          ),
          SizedBox(height: spacing.md),
        ],

        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 520 ? 3 : 2;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: totalGridTiles,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: spacing.md,
                mainAxisSpacing: spacing.md,
                childAspectRatio: 1.05,
              ),
              itemBuilder: (context, index) {
                if (canAddMore && index == entries.length) {
                  return _AddPhotoTile(
                    isDisabled: anyUploading,
                    onTap: () => _showSourceSheet(context),
                  );
                }

                final entry = entries[index];
                final tile = _PhotoGridTile(
                  entry: entry,
                  isCover: index == 0,
                  onRemove: entry.isUploading
                      ? null
                      : () => onRemove(entry.localId),
                  onRetry: entry.hasFailed
                      ? () => onRetryUpload(entry.localId)
                      : null,
                );

                if (!canReorder || entries.length <= 1) {
                  return tile;
                }

                return DragTarget<int>(
                  onWillAcceptWithDetails: (details) => details.data != index,
                  onAcceptWithDetails: (details) {
                    onReorder(details.data, index);
                  },
                  builder: (context, candidateData, _) {
                    final isHovered = candidateData.isNotEmpty;
                    return LongPressDraggable<int>(
                      data: index,
                      feedback: Material(
                        color: colors.transparent,
                        child: SizedBox(
                          width:
                              (constraints.maxWidth -
                                  spacing.md * (columns - 1)) /
                              columns,
                          height:
                              ((constraints.maxWidth -
                                      spacing.md * (columns - 1)) /
                                  columns) /
                              1.05,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: sizes.cardBorderRadius,
                              border: Border.all(
                                color: colors.primary,
                                width: sizes.focusedBorderWidth,
                              ),
                            ),
                            child: tile,
                          ),
                        ),
                      ),
                      childWhenDragging: Opacity(
                        opacity: 0.4,
                        child: tile,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: sizes.cardBorderRadius,
                          border: isHovered
                              ? Border.all(
                                  color: colors.primary,
                                  width: sizes.focusedBorderWidth,
                                )
                              : null,
                        ),
                        child: tile,
                      ),
                    );
                  },
                );
              },
            );
          },
        ),

        if (anyUploading) ...<Widget>[
          SizedBox(height: spacing.md),
          Text(
            l10n.photoUploadInProgressHint,
            style: textStyles.bodySmall?.copyWith(color: colors.textMuted),
          ),
        ],

        if (uploadedCount == 0 && !anyUploading) ...<Widget>[
          SizedBox(height: spacing.md),
          InlineAlertBanner(
            message: l10n.photoRequiredToPublishHint,
            tone: InlineAlertTone.info,
          ),
        ],

        if (!canAddMore && effectivePlan != UserPlan.pro) ...<Widget>[
          SizedBox(height: spacing.lg),
          AppCard(
            backgroundColor: colors.accentContainer,
            borderColor: colors.accentBorder,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.photoLimitUpgradeHint(
                    _planDisplayName(effectivePlan, l10n),
                    maxPhotos,
                  ),
                  style: textStyles.bodyMedium?.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                SizedBox(height: spacing.sm),
                AppButton.secondary(
                  label: l10n.managePlanAction,
                  icon: Icons.arrow_upward_rounded,
                  onPressed: onOpenPlans,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _AddPhotoTile extends StatelessWidget {
  const _AddPhotoTile({
    required this.isDisabled,
    required this.onTap,
  });

  final bool isDisabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    return AppCard(
      backgroundColor: isDisabled
          ? colors.disabledBackground
          : colors.surfaceSubtle,
      borderColor: colors.border,
      onTap: isDisabled ? null : onTap,
      padding: EdgeInsetsDirectional.all(spacing.md),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(
            Icons.add_a_photo_outlined,
            size: sizes.iconXl,
            color: isDisabled ? colors.disabledForeground : colors.primary,
          ),
          SizedBox(height: spacing.sm),
          Text(
            l10n.addPhotoAction,
            textAlign: TextAlign.center,
            style: textStyles.titleSmall?.copyWith(
              color: isDisabled
                  ? colors.disabledForeground
                  : colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoGridTile extends StatelessWidget {
  const _PhotoGridTile({
    required this.entry,
    required this.isCover,
    required this.onRemove,
    required this.onRetry,
  });

  final WizardPhotoEntry entry;
  final bool isCover;
  final VoidCallback? onRemove;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    Widget preview;
    if (entry.localFile != null) {
      preview = Image.file(
        entry.localFile!,
        fit: BoxFit.cover,
        errorBuilder: (context, _, _) => ColoredBox(
          color: colors.surfaceSubtle,
          child: Icon(
            Icons.broken_image_outlined,
            size: sizes.iconLg,
            color: colors.textMuted,
          ),
        ),
      );
    } else if (entry.remoteUrl != null && entry.remoteUrl!.trim().isNotEmpty) {
      preview = CachedNetworkImage(
        imageUrl: entry.remoteUrl!,
        fit: BoxFit.cover,
        placeholder: (context, _) => ColoredBox(color: colors.skeletonBase),
        errorWidget: (context, _, _) => ColoredBox(
          color: colors.surfaceSubtle,
          child: Icon(
            Icons.broken_image_outlined,
            size: sizes.iconLg,
            color: colors.textMuted,
          ),
        ),
      );
    } else {
      preview = ColoredBox(color: colors.surfaceSubtle);
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: sizes.cardBorderRadius,
        border: Border.all(
          color: entry.hasFailed ? colors.error : colors.border,
          width: sizes.borderWidth,
        ),
      ),
      child: ClipRRect(
        borderRadius: sizes.cardBorderRadius,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            preview,

            if (isCover)
              PositionedDirectional(
                top: spacing.sm,
                start: spacing.sm,
                child: StatusPill(
                  label: l10n.coverPhotoBadge,
                  variant: StatusPillVariant.ochre,
                ),
              ),

            if (onRemove != null)
              PositionedDirectional(
                top: spacing.zero,
                end: spacing.zero,
                child: Semantics(
                  button: true,
                  label: l10n.removePhotoSemantic,
                  child: Material(
                    color: colors.transparent,
                    child: InkWell(
                      onTap: onRemove,
                      child: SizedBox(
                        width: sizes.minTapTarget,
                        height: sizes.minTapTarget,
                        child: Align(
                          alignment: AlignmentDirectional.center,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.surface,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: colors.border,
                                width: sizes.borderWidth,
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsetsDirectional.all(spacing.xs),
                              child: Icon(
                                Icons.close_rounded,
                                size: sizes.iconSm,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            if (entry.isUploading)
              ColoredBox(
                color: colors.surface.withValues(alpha: 0.85),
                child: Padding(
                  padding: EdgeInsetsDirectional.all(spacing.md),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      SizedBox(
                        width: sizes.progressSize,
                        height: sizes.progressSize,
                        child: CircularProgressIndicator(
                          value: entry.progress > 0 ? entry.progress : null,
                          strokeWidth: sizes.progressStroke,
                          color: colors.primary,
                        ),
                      ),
                      SizedBox(height: spacing.sm),
                      Text(
                        l10n.photoUploadingLabel,
                        textAlign: TextAlign.center,
                        style: textStyles.labelMedium?.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      SizedBox(height: spacing.xs),
                      ClipRRect(
                        borderRadius: sizes.pillBorderRadius,
                        child: LinearProgressIndicator(
                          value: entry.progress > 0 ? entry.progress : null,
                          backgroundColor: colors.borderSubtle,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            colors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            if (entry.hasFailed)
              ColoredBox(
                color: colors.errorContainer.withValues(alpha: 0.94),
                child: Padding(
                  padding: EdgeInsetsDirectional.all(spacing.sm),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        entry.errorMessage ?? l10n.imageErrorUpload,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: textStyles.bodySmall?.copyWith(
                          color: colors.error,
                        ),
                      ),
                      SizedBox(height: spacing.xs),
                      if (onRetry != null)
                        AppButton.secondary(
                          label: l10n.retry,
                          icon: Icons.refresh_rounded,
                          onPressed: onRetry,
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
