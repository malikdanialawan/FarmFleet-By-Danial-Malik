import 'package:farmfleet/core/config/cities.dart';
import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/discovery/presentation/discovery_providers.dart';
import 'package:farmfleet/features/discovery/presentation/widgets/equipment_listing_card.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/listings/domain/equipment_category_helper.dart';
import 'package:farmfleet/features/listings/presentation/widgets/equipment_detail_view.dart';
import 'package:farmfleet/features/reviews/domain/review.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class OwnerPublicProfileScreen extends ConsumerStatefulWidget {
  const OwnerPublicProfileScreen({
    required this.ownerId,
    super.key,
  });

  final String ownerId;

  @override
  ConsumerState<OwnerPublicProfileScreen> createState() =>
      _OwnerPublicProfileScreenState();
}

class _OwnerPublicProfileScreenState
    extends ConsumerState<OwnerPublicProfileScreen> {
  AppUser? _owner;
  bool _isLoadingOwner = true;
  bool _hasOwnerError = false;

  Paged<Equipment> _machines = const Paged<Equipment>.empty();
  bool _isLoadingMachines = true;
  bool _isLoadingMoreMachines = false;
  bool _hasMachinesError = false;

  Paged<Review> _reviews = const Paged<Review>.empty();
  bool _isLoadingReviews = true;
  bool _isLoadingMoreReviews = false;
  bool _hasReviewsError = false;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    await Future.wait(<Future<void>>[
      _loadOwner(),
      _loadFirstMachines(),
      _loadFirstReviews(),
    ]);
  }

  Future<void> _loadOwner() async {
    setState(() {
      _isLoadingOwner = true;
      _hasOwnerError = false;
    });
    try {
      final user = await ref
          .read(authRepositoryProvider)
          .getUserById(widget.ownerId);
      if (!mounted) return;
      setState(() {
        _owner = user;
        _isLoadingOwner = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingOwner = false;
        _hasOwnerError = true;
      });
    }
  }

  Future<void> _loadFirstMachines() async {
    setState(() {
      _isLoadingMachines = true;
      _hasMachinesError = false;
    });
    try {
      final page = await ref.read(equipmentRepositoryProvider).ownerListings(
        ownerId: widget.ownerId,
        onlyActive: true,
      );
      if (!mounted) return;
      setState(() {
        _machines = page;
        _isLoadingMachines = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingMachines = false;
        _hasMachinesError = true;
      });
    }
  }

  Future<void> _loadMoreMachines() async {
    if (_isLoadingMoreMachines || !_machines.hasMore) return;
    setState(() {
      _isLoadingMoreMachines = true;
    });
    try {
      final next = await ref.read(equipmentRepositoryProvider).ownerListings(
        ownerId: widget.ownerId,
        onlyActive: true,
        previousPage: _machines,
      );
      if (!mounted) return;
      setState(() {
        _machines = next;
        _isLoadingMoreMachines = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingMoreMachines = false;
      });
    }
  }

  Future<void> _loadFirstReviews() async {
    setState(() {
      _isLoadingReviews = true;
      _hasReviewsError = false;
    });
    try {
      final page = await ref.read(reviewRepositoryProvider).listForUser(
        toUserId: widget.ownerId,
      );
      if (!mounted) return;
      setState(() {
        _reviews = page;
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

  Future<void> _loadMoreReviews() async {
    if (_isLoadingMoreReviews || !_reviews.hasMore) return;
    setState(() {
      _isLoadingMoreReviews = true;
    });
    try {
      final next = await ref.read(reviewRepositoryProvider).listForUser(
        toUserId: widget.ownerId,
        previousPage: _reviews,
      );
      if (!mounted) return;
      setState(() {
        _reviews = next;
        _isLoadingMoreReviews = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingMoreReviews = false;
      });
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
    final categoriesConfig = ref.watch(categoriesConfigFutureProvider).value;
    final categories = EquipmentCategoryHelper.resolveCategories(
      categoriesConfig,
      l10n,
    );

    final owner = _owner;
    final cityLabel = owner == null
        ? ''
        : (findSupportedCity(owner.city)?.localizedName(locale) ?? owner.city);
    final badges = owner != null
        ? buildOwnerBadgeTypes(owner)
        : const <BadgePillType>[];

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(owner?.name ?? l10n.ownerProfileTitle),
        ),
        body: SafeArea(
          child: _isLoadingOwner
              ? SingleChildScrollView(
                  padding: EdgeInsetsDirectional.all(spacing.lg),
                  child: const SkeletonLoader(itemCount: 2),
                )
              : _hasOwnerError || owner == null
              ? ErrorState(
                  message: l10n.actionFailedError,
                  onRetry: _loadAll,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        spacing.lg,
                        spacing.md,
                        spacing.lg,
                        spacing.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          const OfflineBanner(),
                          // Public owner header (strictly NO phone or email shown)
                          AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    AppAvatar(
                                      name: owner.name,
                                      imageUrl: owner.photoUrl,
                                      size: sizes.avatarLg,
                                    ),
                                    SizedBox(width: spacing.lg),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            owner.name,
                                            style: textStyles.titleLarge,
                                          ),
                                          if (cityLabel.trim().isNotEmpty) ...<
                                            Widget
                                          >[
                                            SizedBox(height: spacing.xs),
                                            Text(
                                              cityLabel,
                                              style: textStyles.bodyMedium
                                                  ?.copyWith(
                                                    color: colors.textMuted,
                                                  ),
                                            ),
                                          ],
                                          SizedBox(height: spacing.xs),
                                          Wrap(
                                            spacing: spacing.sm,
                                            runSpacing: spacing.xs,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: <Widget>[
                                              RatingStars.fromCounts(
                                                ratingSum: owner.ratingSum,
                                                ratingCount: owner.ratingCount,
                                                starSize: sizes.iconSm,
                                              ),
                                              Text(
                                                '· ${l10n.completedRentalsCount(owner.completedRentals)}',
                                                style: textStyles.bodySmall
                                                    ?.copyWith(
                                                      color: colors.textMuted,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: spacing.sm),
                                    TrustRing(
                                      ratingSum: owner.ratingSum,
                                      ratingCount: owner.ratingCount,
                                      newLabel: l10n.ratingNew,
                                      size: 52,
                                    ),
                                  ],
                                ),
                                if (badges.isNotEmpty) ...<Widget>[
                                  SizedBox(height: spacing.md),
                                  Wrap(
                                    spacing: spacing.xs,
                                    runSpacing: spacing.xs,
                                    children: badges.map((b) {
                                      final (TrustBadgeKind kind, String label) =
                                          switch (b) {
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
                                      return TrustBadge(
                                        kind: kind,
                                        label: label,
                                      );
                                    }).toList(growable: false),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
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
                      child: TabBar(
                        labelColor: colors.primary,
                        unselectedLabelColor: colors.textMuted,
                        indicatorColor: colors.primary,
                        tabs: <Widget>[
                          Tab(text: l10n.navMachines),
                          Tab(text: l10n.reviewsHeading),
                        ],
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        children: <Widget>[
                          // Tab 1: Active Machines
                          _isLoadingMachines
                              ? SingleChildScrollView(
                                  padding: EdgeInsetsDirectional.all(
                                    spacing.lg,
                                  ),
                                  child: const SkeletonLoader(itemCount: 2),
                                )
                              : _hasMachinesError
                              ? ErrorState(
                                  message: l10n.errorLoadMachines,
                                  onRetry: _loadFirstMachines,
                                )
                              : _machines.items.isEmpty
                              ? EmptyState(
                                  icon: Icons.agriculture_outlined,
                                  message: l10n.emptyMachinesTitle,
                                )
                              : ListView.separated(
                                  padding: EdgeInsetsDirectional.all(
                                    spacing.lg,
                                  ),
                                  itemCount:
                                      _machines.items.length +
                                      (_machines.hasMore ? 1 : 0),
                                  separatorBuilder: (_, _) =>
                                      SizedBox(height: spacing.md),
                                  itemBuilder: (context, index) {
                                    if (index >= _machines.items.length) {
                                      return AppButton.secondary(
                                        label: l10n.loadMoreAction,
                                        isLoading: _isLoadingMoreMachines,
                                        onPressed: _loadMoreMachines,
                                      );
                                    }
                                    final eq = _machines.items[index];
                                    return EquipmentListingCard(
                                      equipment: eq,
                                      categories: categories,
                                      onTap: () =>
                                          context.push('/equipment/${eq.id}'),
                                    );
                                  },
                                ),

                          // Tab 2: Visible Reviews
                          _isLoadingReviews
                              ? SingleChildScrollView(
                                  padding: EdgeInsetsDirectional.all(
                                    spacing.lg,
                                  ),
                                  child: const SkeletonLoader(itemCount: 2),
                                )
                              : _hasReviewsError
                              ? ErrorState(
                                  message: l10n.actionFailedError,
                                  onRetry: _loadFirstReviews,
                                )
                              : _reviews.items.isEmpty
                              ? EmptyState(
                                  icon: Icons.reviews_outlined,
                                  message: l10n.noOwnerReviewsYet,
                                )
                              : ListView.separated(
                                  padding: EdgeInsetsDirectional.all(
                                    spacing.lg,
                                  ),
                                  itemCount:
                                      _reviews.items.length +
                                      (_reviews.hasMore ? 1 : 0),
                                  separatorBuilder: (_, _) =>
                                      SizedBox(height: spacing.md),
                                  itemBuilder: (context, index) {
                                    if (index >= _reviews.items.length) {
                                      return AppButton.secondary(
                                        label: l10n.loadMoreAction,
                                        isLoading: _isLoadingMoreReviews,
                                        onPressed: _loadMoreReviews,
                                      );
                                    }
                                    final rev = _reviews.items[index];
                                    return AppCard(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: <Widget>[
                                              RatingStars.readOnly(
                                                rating: rev.rating.toDouble(),
                                                starSize: sizes.iconSm,
                                              ),
                                              if (rev.createdAt != null)
                                                Text(
                                                  AppFormatters.formatDate(
                                                    rev.createdAt!,
                                                  ),
                                                  style: textStyles.bodySmall
                                                      ?.copyWith(
                                                        color: colors.textMuted,
                                                      ),
                                                ),
                                            ],
                                          ),
                                          if (rev.comment != null &&
                                              rev.comment!
                                                  .trim()
                                                  .isNotEmpty) ...<Widget>[
                                            SizedBox(height: spacing.xs),
                                            Text(
                                              rev.comment!.trim(),
                                              style: textStyles.bodyMedium,
                                            ),
                                          ],
                                        ],
                                      ),
                                    );
                                  },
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
