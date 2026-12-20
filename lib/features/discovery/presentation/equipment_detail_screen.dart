import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/core/config/cities.dart';
import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/admin/domain/report.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/discovery/data/recently_viewed_storage.dart';
import 'package:farmfleet/features/discovery/presentation/discovery_providers.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/listings/domain/equipment_category_helper.dart';
import 'package:farmfleet/features/listings/presentation/widgets/equipment_detail_view.dart';
import 'package:farmfleet/features/reviews/domain/review.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

class EquipmentDetailScreen extends ConsumerStatefulWidget {
  const EquipmentDetailScreen({
    required this.equipmentId,
    this.initialEquipment,
    super.key,
  });

  final String equipmentId;
  final Equipment? initialEquipment;

  @override
  ConsumerState<EquipmentDetailScreen> createState() =>
      _EquipmentDetailScreenState();
}

class _EquipmentDetailScreenState extends ConsumerState<EquipmentDetailScreen> {
  Equipment? _equipment;
  AppUser? _owner;
  bool _isLoading = true;
  bool _isUnavailable = false;
  bool _hasError = false;

  bool _reviewsRequested = false;
  bool _isLoadingReviews = false;
  bool _hasReviewsError = false;
  List<Review> _reviews = const <Review>[];

  @override
  void initState() {
    super.initState();
    _equipment = widget.initialEquipment;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = _equipment == null;
      _hasError = false;
      _isUnavailable = false;
    });
    try {
      final eq = await ref
          .read(equipmentRepositoryProvider)
          .getById(widget.equipmentId);
      if (!mounted) return;
      if (eq == null) {
        setState(() {
          _isLoading = false;
          _isUnavailable = true;
        });
        return;
      }

      AppUser? owner;
      if (eq.ownerId.isNotEmpty) {
        try {
          owner = await ref.read(authRepositoryProvider).getUserById(eq.ownerId);
        } catch (_) {
          // Owner doc read failure does not block equipment display.
        }
      }

      if (!mounted) return;
      setState(() {
        _equipment = eq;
        _owner = owner;
        _isLoading = false;
      });

      _recordViewAndAnalytics(eq);
    } on FirebaseException catch (e) {
      if (!mounted) return;
      if (e.code == 'permission-denied' || e.code == 'not-found') {
        setState(() {
          _isLoading = false;
          _isUnavailable = true;
        });
        return;
      }
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  Future<void> _recordViewAndAnalytics(Equipment eq) async {
    final currentUid = ref.read(authStateProvider).value?.uid;

    // 1. Save to local recently viewed strip (shared_preferences only, last 10).
    try {
      await ref.read(recentlyViewedNotifierProvider.notifier).record(eq);
    } catch (_) {}

    // 2. Log equipment_viewed analytics event.
    try {
      await ref.read(firebaseAnalyticsProvider).logEvent(
        name: 'equipment_viewed',
        parameters: <String, Object>{
          'equipment_id': eq.id,
          'category': eq.category,
          'city': eq.city,
          'rate_per_day': eq.ratePerDay,
        },
      );
    } catch (_) {}

    // 3. Increment viewCount (+1 deduped once per 24h locally, skipped for owner, never blocks UI).
    if (currentUid != null &&
        currentUid != eq.ownerId &&
        eq.status == EquipmentStatus.active) {
      try {
        await ref.read(equipmentRepositoryProvider).incrementView(eq.id);
      } catch (_) {}
    }
  }

  Future<void> _loadReviewsOnTap() async {
    final eq = _equipment;
    if (eq == null || _isLoadingReviews) return;
    setState(() {
      _reviewsRequested = true;
      _isLoadingReviews = true;
      _hasReviewsError = false;
    });
    try {
      final list = await ref
          .read(reviewRepositoryProvider)
          .listLatestForEquipment(equipmentId: eq.id, limit: 10);
      if (!mounted) return;
      setState(() {
        _reviews = list;
        _isLoadingReviews = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingReviews = false;
        _hasReviewsError = true;
      });
    }
  }

  Future<void> _handleShare(Equipment eq) async {
    final l10n = AppLocalizations.of(context);
    final locale = ref.read(localeProvider);
    final categories = ref.read(categoriesConfigFutureProvider).value;
    final resolvedCats = EquipmentCategoryHelper.resolveCategories(
      categories,
      l10n,
    );

    final categoryLabel = EquipmentCategoryHelper.localizedLabel(
      eq.category,
      locale: locale,
      l10n: l10n,
      categories: resolvedCats,
    );
    final cityLabel =
        findSupportedCity(eq.city)?.localizedName(locale) ?? eq.city;
    final ownerName =
        (_owner != null && _owner!.name.trim().isNotEmpty)
        ? _owner!.name.trim()
        : eq.ownerName.trim();

    final text = l10n.shareListingTemplate(
      eq.title.trim(),
      categoryLabel,
      cityLabel,
      AppFormatters.formatPkr(eq.ratePerDay),
      ownerName,
    );
    try {
      await SharePlus.instance.share(ShareParams(text: text));
    } catch (_) {}
  }

  Future<void> _showReportSheet(Equipment eq, String reporterUid) async {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final reasonCtrl = TextEditingController();
    String? errorText;
    bool isSubmitting = false;

    final submitted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(sizes.radius)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            Future<void> submit() async {
              final reason = reasonCtrl.text.trim();
              if (reason.isEmpty) {
                setSheetState(() {
                  errorText = l10n.reportReasonError;
                });
                return;
              }
              setSheetState(() {
                isSubmitting = true;
                errorText = null;
              });
              try {
                await ref.read(reportRepositoryProvider).create(
                  type: ReportType.listing,
                  targetId: eq.id,
                  reporterId: reporterUid,
                  reason: reason,
                );
                if (sheetContext.mounted) {
                  Navigator.of(sheetContext).pop(true);
                }
              } catch (_) {
                if (sheetContext.mounted) {
                  setSheetState(() {
                    isSubmitting = false;
                    errorText = l10n.actionFailedError;
                  });
                }
              }
            }

            return Padding(
              padding: EdgeInsetsDirectional.only(
                start: spacing.lg,
                end: spacing.lg,
                top: spacing.lg,
                bottom:
                    MediaQuery.viewInsetsOf(sheetContext).bottom + spacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(l10n.reportListingAction, style: textStyles.titleLarge),
                  SizedBox(height: spacing.md),
                  AppTextField(
                    label: l10n.reportReasonLabel,
                    controller: reasonCtrl,
                    hintText: l10n.reportReasonHint,
                    errorText: errorText,
                    maxLines: 3,
                  ),
                  SizedBox(height: spacing.lg),
                  AppButton.primary(
                    label: l10n.submitReportAction,
                    isExpanded: true,
                    isLoading: isSubmitting,
                    onPressed: submit,
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    reasonCtrl.dispose();
    if (submitted == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.reportSubmittedMessage)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);
    final currentUid = ref.watch(authStateProvider).value?.uid;

    final categoriesConfig = ref.watch(categoriesConfigFutureProvider).value;
    final categories = EquipmentCategoryHelper.resolveCategories(
      categoriesConfig,
      l10n,
    );

    final eq = _equipment;
    final isOwnMachine =
        eq != null && currentUid != null && currentUid == eq.ownerId;
    final canBook =
        eq != null &&
        !isOwnMachine &&
        eq.status == EquipmentStatus.active &&
        eq.isAvailable;

    return Scaffold(
      appBar: AppBar(
        title: Text(eq?.title ?? l10n.viewDetails),
        actions: <Widget>[
          if (eq != null && !_isUnavailable) ...<Widget>[
            IconButton(
              tooltip: l10n.shareListingAction,
              onPressed: () => _handleShare(eq),
              icon: const Icon(Icons.share_outlined),
            ),
            if (!isOwnMachine && currentUid != null)
              IconButton(
                tooltip: l10n.reportListingAction,
                onPressed: () => _showReportSheet(eq, currentUid),
                icon: const Icon(Icons.flag_outlined),
              ),
          ],
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? SingleChildScrollView(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                child: const SkeletonLoader(itemCount: 2),
              )
            : _isUnavailable
            ? EmptyState(
                icon: Icons.inventory_2_outlined,
                title: l10n.listingUnavailableTitle,
                message: l10n.listingUnavailableMessage,
                actionLabel: l10n.backAction,
                onAction: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/renter');
                  }
                },
              )
            : _hasError || eq == null
            ? ErrorState(
                message: l10n.errorLoadMachines,
                onRetry: _loadDetail,
              )
            : SingleChildScrollView(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const OfflineBanner(),
                    EquipmentDetailView(
                      equipment: eq,
                      categories: categories,
                      owner: _owner,
                      onOwnerTap: eq.ownerId.isNotEmpty
                          ? () => context.push('/owners/${eq.ownerId}')
                          : null,
                    ),
                    SizedBox(height: spacing.lg),

                    // Reviews loaded on tap (latest 10)
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            l10n.reviewsHeading,
                            style: textStyles.titleMedium,
                          ),
                          SizedBox(height: spacing.md),
                          if (!_reviewsRequested)
                            AppButton.secondary(
                              label: l10n.loadReviewsAction,
                              icon: Icons.reviews_outlined,
                              onPressed: _loadReviewsOnTap,
                            )
                          else if (_isLoadingReviews)
                            const SkeletonLoader(itemCount: 1)
                          else if (_hasReviewsError)
                            ErrorState(
                              message: l10n.actionFailedError,
                              onRetry: _loadReviewsOnTap,
                            )
                          else if (_reviews.isEmpty)
                            Text(
                              l10n.noReviewsYet,
                              style: textStyles.bodyMedium?.copyWith(
                                color: colors.textMuted,
                              ),
                            )
                          else
                            Column(
                              children: _reviews
                                  .map(
                                    (rev) => Padding(
                                      padding: EdgeInsetsDirectional.only(
                                        bottom: spacing.md,
                                      ),
                                      child: _ReviewItemTile(review: rev),
                                    ),
                                  )
                                  .toList(growable: false),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(height: spacing.xxl),
                  ],
                ),
              ),
      ),
      bottomNavigationBar: (eq != null && !isOwnMachine && !_isUnavailable)
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                border: BorderDirectional(
                  top: BorderSide(
                    color: colors.border,
                    width: sizes.borderWidth,
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsetsDirectional.all(spacing.lg),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            PriceText(
                              amount: eq.ratePerDay,
                              unitLabel: l10n.perDay,
                              style: textStyles.titleLarge?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: spacing.md),
                      Expanded(
                        child: AppButton.primary(
                          label: canBook
                              ? l10n.requestBookingAction
                              : l10n.machineCurrentlyUnavailable,
                          onPressed: canBook
                              ? () => context.push(
                                  '/book/${eq.id}',
                                  extra: eq,
                                )
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

class _ReviewItemTile extends StatelessWidget {
  const _ReviewItemTile({required this.review});

  final Review review;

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
        border: Border.all(color: colors.borderSubtle, width: sizes.borderWidth),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.all(spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                RatingStars.readOnly(
                  rating: review.rating.toDouble(),
                  starSize: sizes.iconSm,
                ),
                if (review.createdAt != null)
                  Text(
                    AppFormatters.formatDate(review.createdAt!),
                    style: textStyles.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
              ],
            ),
            if (review.comment != null &&
                review.comment!.trim().isNotEmpty) ...<Widget>[
              SizedBox(height: spacing.xs),
              Text(
                review.comment!.trim(),
                style: textStyles.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
