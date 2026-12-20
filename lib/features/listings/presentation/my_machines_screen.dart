import 'package:cached_network_image/cached_network_image.dart';
import 'package:farmfleet/core/config/cities.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/auth/presentation/widgets/inline_alert_banner.dart';
import 'package:farmfleet/features/listings/data/equipment_repository.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/listings/domain/equipment_category_helper.dart';
import 'package:farmfleet/features/listings/presentation/machine_wizard_screen.dart';
import 'package:farmfleet/features/listings/presentation/owner_machines_controller.dart';
import 'package:farmfleet/features/listings/presentation/widgets/upgrade_limit_sheet.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum _MachineMenuAction {
  edit,
  pauseResume,
  archive,
  delete,
  duplicate,
}

class MyMachinesScreen extends ConsumerStatefulWidget {
  const MyMachinesScreen({
    this.addMachineRoute = '/owner/machines/new',
    this.plansRoute = '/plans',
    super.key,
  });

  final String addMachineRoute;
  final String plansRoute;

  @override
  ConsumerState<MyMachinesScreen> createState() => _MyMachinesScreenState();
}

class _MyMachinesScreenState extends ConsumerState<MyMachinesScreen> {
  final ScrollController _scrollController = ScrollController();
  String? _bannerMessage;
  InlineAlertTone _bannerTone = InlineAlertTone.error;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 240) {
      ref
          .read(ownerMachinesProvider.notifier)
          .loadMore()
          .catchError((_) {
            // Handled inline via Load more retry button if needed.
          });
    }
  }

  void _openAddMachine({
    required UserPlan effectivePlan,
    required int slotsUsed,
  }) {
    final slotLimit = Equipment.slotLimitForPlan(effectivePlan);
    if (slotsUsed >= slotLimit) {
      showUpgradeLimitSheet(
        context: context,
        effectivePlan: effectivePlan,
        plansRoute: widget.plansRoute,
      );
      return;
    }
    context.push(widget.addMachineRoute);
  }

  void _openEditMachine(Equipment equipment) {
    context.push(
      '/owner/machines/${equipment.id}/edit',
      extra: MachineWizardArgs(
        mode: MachineWizardMode.edit,
        equipment: equipment,
      ),
    );
  }

  void _handleDuplicate({
    required Equipment equipment,
    required UserPlan effectivePlan,
    required int slotsUsed,
  }) {
    if (!Equipment.canDuplicateForPlan(effectivePlan)) {
      context.push(widget.plansRoute);
      return;
    }
    final slotLimit = Equipment.slotLimitForPlan(effectivePlan);
    if (slotsUsed >= slotLimit) {
      showUpgradeLimitSheet(
        context: context,
        effectivePlan: effectivePlan,
        plansRoute: widget.plansRoute,
      );
      return;
    }
    context.push(
      widget.addMachineRoute,
      extra: MachineWizardArgs(
        mode: MachineWizardMode.duplicate,
        equipment: equipment,
      ),
    );
  }

  Future<void> _handleToggleAvailability(
    Equipment equipment,
    bool nextValue,
  ) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _bannerMessage = null;
    });
    try {
      await ref
          .read(ownerMachinesProvider.notifier)
          .setAvailability(equipment, nextValue);
    } catch (_) {
      if (mounted) {
        setState(() {
          _bannerMessage = l10n.actionFailedError;
          _bannerTone = InlineAlertTone.error;
        });
      }
    }
  }

  Future<void> _handlePauseResume(Equipment equipment) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _bannerMessage = null;
    });
    try {
      final wasPaused = equipment.status == EquipmentStatus.paused;
      final nextStatus = await ref
          .read(ownerMachinesProvider.notifier)
          .togglePauseResume(equipment);
      if (!mounted) return;
      if (wasPaused && nextStatus == EquipmentStatus.pending) {
        setState(() {
          _bannerMessage = l10n.resumePendingApprovalNote;
          _bannerTone = InlineAlertTone.info;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _bannerMessage = l10n.actionFailedError;
          _bannerTone = InlineAlertTone.error;
        });
      }
    }
  }

  Future<void> _handleArchive(Equipment equipment) async {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: colors.surface,
          title: Text(l10n.archiveConfirmTitle),
          content: Text(l10n.archiveConfirmMessage),
          actions: <Widget>[
            AppButton.text(
              label: l10n.cancelAction,
              onPressed: () => Navigator.of(dialogContext).pop(false),
            ),
            AppButton.primary(
              label: l10n.actionArchive,
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _bannerMessage = null;
    });
    try {
      await ref.read(ownerMachinesProvider.notifier).archive(equipment);
    } catch (_) {
      if (mounted) {
        setState(() {
          _bannerMessage = l10n.actionFailedError;
          _bannerTone = InlineAlertTone.error;
        });
      }
    }
  }

  Future<void> _handleDelete(Equipment equipment) async {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: colors.surface,
          title: Text(l10n.deleteConfirmTitle),
          content: Text(l10n.deleteConfirmMessage),
          actions: <Widget>[
            AppButton.text(
              label: l10n.cancelAction,
              onPressed: () => Navigator.of(dialogContext).pop(false),
            ),
            AppButton.primary(
              label: l10n.actionDelete,
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _bannerMessage = null;
    });
    try {
      await ref.read(ownerMachinesProvider.notifier).deleteMachine(equipment);
    } on EquipmentDeleteBlockedException {
      if (mounted) {
        setState(() {
          _bannerMessage = l10n.deleteBlockedActiveBooking;
          _bannerTone = InlineAlertTone.error;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _bannerMessage = l10n.actionFailedError;
          _bannerTone = InlineAlertTone.error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final effectivePlan = ref.watch(effectivePlanProvider);
    final machinesState = ref.watch(ownerMachinesProvider);
    final isOffline = ref.watch(isOfflineProvider);

    final slotLimit = Equipment.slotLimitForPlan(effectivePlan);
    final slotsUsed = machinesState.totalSlotsUsed;
    final progressRatio = slotLimit > 0
        ? (slotsUsed / slotLimit).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navMyMachines),
        actions: <Widget>[
          Padding(
            padding: EdgeInsetsDirectional.only(end: spacing.md),
            child: AppButton.primary(
              label: l10n.addMachine,
              icon: Icons.add_rounded,
              onPressed: () => _openAddMachine(
                effectivePlan: effectivePlan,
                slotsUsed: slotsUsed,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Header strip: "2 of 3 machines used" + archived helper text
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                border: BorderDirectional(
                  bottom: BorderSide(
                    color: colors.border,
                    width: sizes.borderWidth,
                  ),
                ),
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: spacing.lg,
                  vertical: spacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            l10n.machinesSlotUsage(slotsUsed, slotLimit),
                            style: textStyles.titleMedium,
                          ),
                        ),
                        if (effectivePlan == UserPlan.pro)
                          const BadgePill(type: BadgePillType.pro)
                        else if (effectivePlan == UserPlan.plus)
                          const BadgePill(type: BadgePillType.plus)
                        else
                          StatusPill(
                            label: l10n.planFree,
                            variant: StatusPillVariant.neutral,
                          ),
                      ],
                    ),
                    SizedBox(height: spacing.sm),
                    ClipRRect(
                      borderRadius: sizes.pillBorderRadius,
                      child: LinearProgressIndicator(
                        value: progressRatio,
                        minHeight: spacing.xs + 2,
                        backgroundColor: colors.borderSubtle,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          slotsUsed >= slotLimit
                              ? colors.warning
                              : colors.primary,
                        ),
                      ),
                    ),
                    SizedBox(height: spacing.xs),
                    Text(
                      l10n.archivedSlotHelper,
                      style: textStyles.bodySmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (isOffline)
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  spacing.lg,
                  spacing.md,
                  spacing.lg,
                  spacing.zero,
                ),
                child: const OfflineBanner(),
              ),

            if (_bannerMessage != null)
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  spacing.lg,
                  spacing.md,
                  spacing.lg,
                  spacing.zero,
                ),
                child: InlineAlertBanner(
                  message: _bannerMessage!,
                  tone: _bannerTone,
                ),
              ),

            Expanded(
              child: _buildBody(
                context: context,
                l10n: l10n,
                locale: locale,
                effectivePlan: effectivePlan,
                machinesState: machinesState,
                slotsUsed: slotsUsed,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required AppLocalizations l10n,
    required Locale locale,
    required UserPlan effectivePlan,
    required OwnerMachinesState machinesState,
    required int slotsUsed,
  }) {
    final spacing = context.spacing;

    if (machinesState.isLoadingInitial) {
      return SingleChildScrollView(
        padding: EdgeInsetsDirectional.all(spacing.lg),
        child: const SkeletonLoader(itemCount: 3),
      );
    }

    if (machinesState.hasError && machinesState.items.isEmpty) {
      return ErrorState(
        message: l10n.errorLoadMachines,
        onRetry: () => ref.read(ownerMachinesProvider.notifier).refresh(),
      );
    }

    if (machinesState.items.isEmpty) {
      return EmptyState(
        icon: Icons.agriculture_outlined,
        title: l10n.addFirstMachineTitle,
        message: l10n.emptyMachinesMessage,
        actionLabel: l10n.addMachine,
        onAction: () => _openAddMachine(
          effectivePlan: effectivePlan,
          slotsUsed: slotsUsed,
        ),
      );
    }

    final canDuplicate = Equipment.canDuplicateForPlan(effectivePlan);

    return RefreshIndicator(
      color: context.colors.primary,
      onRefresh: () => ref.read(ownerMachinesProvider.notifier).refresh(),
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsetsDirectional.all(spacing.lg),
        itemCount:
            machinesState.items.length + (machinesState.hasMore ? 1 : 0),
        separatorBuilder: (context, _) => SizedBox(height: spacing.md),
        itemBuilder: (context, index) {
          if (index == machinesState.items.length) {
            return Padding(
              padding: EdgeInsetsDirectional.symmetric(vertical: spacing.sm),
              child: AppButton.secondary(
                label: l10n.loadMoreAction,
                isExpanded: true,
                isLoading: machinesState.isLoadingMore,
                onPressed: () {
                  ref.read(ownerMachinesProvider.notifier).loadMore();
                },
              ),
            );
          }

          final item = machinesState.items[index];
          final isBusy = machinesState.busyIds.contains(item.id);

          return _OwnerMachineCard(
            equipment: item,
            locale: locale,
            isBusy: isBusy,
            canDuplicate: canDuplicate,
            onToggleAvailability: (val) => _handleToggleAvailability(item, val),
            onSelectAction: (action) {
              switch (action) {
                case _MachineMenuAction.edit:
                  _openEditMachine(item);
                case _MachineMenuAction.pauseResume:
                  _handlePauseResume(item);
                case _MachineMenuAction.archive:
                  _handleArchive(item);
                case _MachineMenuAction.delete:
                  _handleDelete(item);
                case _MachineMenuAction.duplicate:
                  _handleDuplicate(
                    equipment: item,
                    effectivePlan: effectivePlan,
                    slotsUsed: slotsUsed,
                  );
              }
            },
          );
        },
      ),
    );
  }
}

class _OwnerMachineCard extends StatelessWidget {
  const _OwnerMachineCard({
    required this.equipment,
    required this.locale,
    required this.isBusy,
    required this.canDuplicate,
    required this.onToggleAvailability,
    required this.onSelectAction,
  });

  final Equipment equipment;
  final Locale locale;
  final bool isBusy;
  final bool canDuplicate;
  final ValueChanged<bool> onToggleAvailability;
  final ValueChanged<_MachineMenuAction> onSelectAction;

  (String, StatusPillVariant) _statusPresentation(
    EquipmentStatus status,
    AppLocalizations l10n,
  ) {
    return switch (status) {
      EquipmentStatus.draft => (l10n.statusDraft, StatusPillVariant.neutral),
      EquipmentStatus.pending => (l10n.statusPending, StatusPillVariant.ochre),
      EquipmentStatus.active => (l10n.statusActive, StatusPillVariant.success),
      EquipmentStatus.paused => (l10n.statusPaused, StatusPillVariant.warning),
      EquipmentStatus.archived => (
        l10n.statusArchived,
        StatusPillVariant.neutral,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    final (String statusLabel, StatusPillVariant statusVariant) =
        _statusPresentation(equipment.status, l10n);
    final cityDisplay =
        findSupportedCity(equipment.city)?.localizedName(locale) ??
        equipment.city;
    final displayTitle = equipment.title.trim().isEmpty
        ? l10n.untitledDraftLabel
        : equipment.title.trim();
    final coverUrl = equipment.photos.isNotEmpty
        ? equipment.photos.first
        : null;
    final showPauseResume =
        equipment.status == EquipmentStatus.active ||
        equipment.status == EquipmentStatus.paused;

    return AppCard(
      padding: EdgeInsetsDirectional.all(spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Thumbnail
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: sizes.cardBorderRadius,
                  border: Border.all(
                    color: colors.borderSubtle,
                    width: sizes.borderWidth,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: sizes.cardBorderRadius,
                  child: SizedBox(
                    width: 88,
                    height: 88,
                    child: coverUrl != null && coverUrl.trim().isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: coverUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, _) =>
                                ColoredBox(color: colors.skeletonBase),
                            errorWidget: (context, _, _) => Icon(
                              EquipmentCategoryHelper.iconForCategory(
                                equipment.category,
                              ),
                              size: sizes.iconLg,
                              color: colors.textMuted,
                            ),
                          )
                        : Icon(
                            EquipmentCategoryHelper.iconForCategory(
                              equipment.category,
                            ),
                            size: sizes.iconLg,
                            color: colors.textMuted,
                          ),
                  ),
                ),
              ),
              SizedBox(width: spacing.md),

              // Title, status pill, rate, city
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      spacing: spacing.xs,
                      runSpacing: spacing.xs,
                      children: <Widget>[
                        StatusPill(
                          label: statusLabel,
                          variant: statusVariant,
                        ),
                        if (equipment.isFeatured)
                          const BadgePill(type: BadgePillType.featured),
                      ],
                    ),
                    SizedBox(height: spacing.xs),
                    Text(
                      displayTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textStyles.titleMedium,
                    ),
                    SizedBox(height: spacing.xs),
                    PriceText(
                      amount: equipment.ratePerDay,
                      unitLabel: l10n.perDay,
                    ),
                    if (cityDisplay.trim().isNotEmpty) ...<Widget>[
                      SizedBox(height: spacing.xs),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.location_on_outlined,
                            size: sizes.iconSm,
                            color: colors.textMuted,
                          ),
                          SizedBox(width: spacing.xs),
                          Expanded(
                            child: Text(
                              cityDisplay,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textStyles.bodySmall?.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              // "..." overflow menu (48dp min tap target)
              SizedBox(
                width: sizes.minTapTarget,
                height: sizes.minTapTarget,
                child: PopupMenuButton<_MachineMenuAction>(
                  tooltip: l10n.machineMenuTooltip,
                  enabled: !isBusy,
                  color: colors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: sizes.cardBorderRadius,
                    side: BorderSide(
                      color: colors.border,
                      width: sizes.borderWidth,
                    ),
                  ),
                  icon: Icon(
                    Icons.more_vert_rounded,
                    size: sizes.iconLg,
                    color: colors.textPrimary,
                  ),
                  onSelected: onSelectAction,
                  itemBuilder: (context) =>
                      <PopupMenuEntry<_MachineMenuAction>>[
                        PopupMenuItem<_MachineMenuAction>(
                          value: _MachineMenuAction.edit,
                          height: sizes.minTapTarget,
                          child: Row(
                            children: <Widget>[
                              Icon(
                                Icons.edit_outlined,
                                size: sizes.iconMd,
                                color: colors.textPrimary,
                              ),
                              SizedBox(width: spacing.sm),
                              Text(l10n.actionEdit),
                            ],
                          ),
                        ),
                        if (showPauseResume)
                          PopupMenuItem<_MachineMenuAction>(
                            value: _MachineMenuAction.pauseResume,
                            height: sizes.minTapTarget,
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  equipment.status == EquipmentStatus.active
                                      ? Icons.pause_circle_outline_rounded
                                      : Icons.play_circle_outline_rounded,
                                  size: sizes.iconMd,
                                  color: colors.textPrimary,
                                ),
                                SizedBox(width: spacing.sm),
                                Text(
                                  equipment.status == EquipmentStatus.active
                                      ? l10n.actionPause
                                      : l10n.actionResume,
                                ),
                              ],
                            ),
                          ),
                        if (equipment.status != EquipmentStatus.archived)
                          PopupMenuItem<_MachineMenuAction>(
                            value: _MachineMenuAction.archive,
                            height: sizes.minTapTarget,
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  Icons.inventory_2_outlined,
                                  size: sizes.iconMd,
                                  color: colors.textPrimary,
                                ),
                                SizedBox(width: spacing.sm),
                                Text(l10n.actionArchive),
                              ],
                            ),
                          ),
                        PopupMenuItem<_MachineMenuAction>(
                          value: _MachineMenuAction.duplicate,
                          height: sizes.minTapTarget,
                          child: Row(
                            children: <Widget>[
                              Icon(
                                canDuplicate
                                    ? Icons.copy_outlined
                                    : Icons.lock_outline_rounded,
                                size: sizes.iconMd,
                                color: canDuplicate
                                    ? colors.textPrimary
                                    : colors.textMuted,
                              ),
                              SizedBox(width: spacing.sm),
                              Expanded(
                                child: Text(
                                  l10n.actionDuplicate,
                                  style: textStyles.bodyMedium?.copyWith(
                                    color: canDuplicate
                                        ? colors.textPrimary
                                        : colors.textMuted,
                                  ),
                                ),
                              ),
                              if (!canDuplicate) ...<Widget>[
                                SizedBox(width: spacing.xs),
                                const BadgePill(type: BadgePillType.plus),
                              ],
                            ],
                          ),
                        ),
                        PopupMenuItem<_MachineMenuAction>(
                          value: _MachineMenuAction.delete,
                          height: sizes.minTapTarget,
                          child: Row(
                            children: <Widget>[
                              Icon(
                                Icons.delete_outline_rounded,
                                size: sizes.iconMd,
                                color: colors.error,
                              ),
                              SizedBox(width: spacing.sm),
                              Text(
                                l10n.actionDelete,
                                style: textStyles.bodyMedium?.copyWith(
                                  color: colors.error,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                ),
              ),
            ],
          ),
          SizedBox(height: spacing.sm),
          Divider(
            height: spacing.md,
            thickness: sizes.borderWidth,
            color: colors.borderSubtle,
          ),

          // Footer row: view count + availability switch
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.visibility_outlined,
                    size: sizes.iconSm,
                    color: colors.textMuted,
                  ),
                  SizedBox(width: spacing.xs),
                  Text(
                    l10n.viewsCount(equipment.viewCount),
                    style: textStyles.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    l10n.availableLabel,
                    style: textStyles.labelLarge?.copyWith(
                      color: equipment.isAvailable
                          ? colors.textPrimary
                          : colors.textMuted,
                    ),
                  ),
                  SizedBox(width: spacing.xs),
                  SizedBox(
                    height: sizes.minTapTarget,
                    child: Switch(
                      value: equipment.isAvailable,
                      activeThumbColor: colors.primary,
                      onChanged: isBusy ? null : onToggleAvailability,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
