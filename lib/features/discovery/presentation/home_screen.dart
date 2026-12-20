import 'package:cached_network_image/cached_network_image.dart';
import 'package:farmfleet/core/config/cities.dart';
import 'package:farmfleet/core/config/seasons.dart';
import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/discovery/data/recently_viewed_storage.dart';
import 'package:farmfleet/features/discovery/presentation/discovery_providers.dart';
import 'package:farmfleet/features/discovery/presentation/widgets/equipment_listing_card.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/listings/domain/equipment_category_helper.dart';
import 'package:farmfleet/features/settings/domain/config_models.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({
    required this.onJumpToSearch,
    super.key,
  });

  final VoidCallback onJumpToSearch;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  Paged<Equipment> _nearby = const Paged<Equipment>.empty();
  String? _loadedCity;
  bool _isLoadingNearby = true;
  bool _isLoadingMore = false;
  bool _hasNearbyError = false;
  int _loadToken = 0;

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
      _loadMoreNearby();
    }
  }

  Future<void> _fetchNearby(String city) async {
    final token = ++_loadToken;
    setState(() {
      _loadedCity = city;
      _isLoadingNearby = true;
      _hasNearbyError = false;
    });
    try {
      final page = await ref.read(equipmentRepositoryProvider).browse(
        city: city.trim().isEmpty ? null : city.trim(),
      );
      if (!mounted || token != _loadToken) return;
      setState(() {
        _nearby = page;
        _isLoadingNearby = false;
      });
    } catch (_) {
      if (!mounted || token != _loadToken) return;
      setState(() {
        _isLoadingNearby = false;
        _hasNearbyError = true;
      });
    }
  }

  Future<void> _loadMoreNearby() async {
    if (_isLoadingNearby || _isLoadingMore || !_nearby.hasMore) return;
    final city = _loadedCity ?? '';
    final token = _loadToken;
    setState(() {
      _isLoadingMore = true;
    });
    try {
      final next = await ref.read(equipmentRepositoryProvider).browse(
        city: city.trim().isEmpty ? null : city.trim(),
        previousPage: _nearby,
      );
      if (!mounted || token != _loadToken) return;
      setState(() {
        _nearby = next;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (!mounted || token != _loadToken) return;
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _showCityPickerSheet(String uid, String currentCity) async {
    final locale = ref.read(localeProvider);
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    final sizes = context.sizes;
    final colors = context.colors;
    final textStyles = context.textStyles;

    final picked = await showModalBottomSheet<SupportedCity>(
      context: context,
      backgroundColor: colors.surface,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(sizes.radius)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.72,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: EdgeInsetsDirectional.all(spacing.lg),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          l10n.changeCityTitle,
                          style: textStyles.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.closeAction,
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                Divider(height: sizes.borderWidth, color: colors.border),
                Expanded(
                  child: ListView.builder(
                    itemCount: supportedCities.length,
                    itemBuilder: (context, index) {
                      final city = supportedCities[index];
                      final isSelected =
                          city.nameEn.toLowerCase() ==
                          currentCity.trim().toLowerCase();
                      return InkWell(
                        onTap: () => Navigator.of(sheetContext).pop(city),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: sizes.minTapTarget,
                          ),
                          child: Padding(
                            padding: EdgeInsetsDirectional.symmetric(
                              horizontal: spacing.lg,
                              vertical: spacing.md,
                            ),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    city.localizedName(locale),
                                    style: textStyles.bodyLarge?.copyWith(
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? colors.primary
                                          : colors.textPrimary,
                                    ),
                                  ),
                                ),
                                if (isSelected)
                                  Icon(
                                    Icons.check_rounded,
                                    size: sizes.iconMd,
                                    color: colors.primary,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (picked == null || !mounted) return;
    try {
      await ref
          .read(authRepositoryProvider)
          .updateUserCity(uid: uid, city: picked.nameEn);
      await _fetchNearby(picked.nameEn);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.actionFailedError)),
      );
    }
  }

  void _openSearchWithCategory(String? category, {bool clearCity = false}) {
    ref
        .read(searchControllerProvider.notifier)
        .applyQuickJump(category: category, clearCity: clearCity);
    widget.onJumpToSearch();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);

    final appUser = ref.watch(currentUserDocProvider).value;
    final rawCity = appUser?.city.trim() ?? supportedCities.first.nameEn;
    final cityLabel =
        findSupportedCity(rawCity)?.localizedName(locale) ?? rawCity;

    if (_loadedCity != rawCity) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _loadedCity != rawCity) {
          _fetchNearby(rawCity);
        }
      });
    }

    final categoriesConfig = ref.watch(categoriesConfigFutureProvider).value;
    final categories = EquipmentCategoryHelper.resolveCategories(
      categoriesConfig,
      l10n,
    );
    final seasonsConfig = ref.watch(seasonsConfigFutureProvider).value;
    final activeSeasons = DefaultSeasons.activeForDate(
      DateTime.now(),
      seasonsConfig,
    );
    final recentlyViewed = ref.watch(recentlyViewedNotifierProvider);

    final firstName = (appUser?.name.trim() ?? '').split(RegExp(r'\s+')).first;
    final greeting = firstName.isNotEmpty
        ? l10n.homeGreeting(firstName)
        : l10n.homeGreetingDefault;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: colors.primary,
          onRefresh: () async {
            ref.invalidate(categoriesConfigFutureProvider);
            ref.invalidate(seasonsConfigFutureProvider);
            await _fetchNearby(rawCity);
          },
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              SliverPadding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  spacing.lg,
                  spacing.lg,
                  spacing.lg,
                  spacing.md,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    const OfflineBanner(),
                    SizedBox(height: spacing.sm),
                    // Greeting + City chip
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            greeting,
                            style: textStyles.headlineSmall,
                          ),
                        ),
                        SizedBox(width: spacing.sm),
                        Material(
                          color: colors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: sizes.pillBorderRadius,
                            side: BorderSide(
                              color: colors.border,
                              width: sizes.borderWidth,
                            ),
                          ),
                          child: InkWell(
                            borderRadius: sizes.pillBorderRadius,
                            onTap: appUser == null
                                ? null
                                : () => _showCityPickerSheet(
                                    appUser.uid,
                                    rawCity,
                                  ),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: sizes.minTapTarget,
                              ),
                              child: Padding(
                                padding: EdgeInsetsDirectional.symmetric(
                                  horizontal: spacing.md,
                                  vertical: spacing.sm,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Icon(
                                      Icons.location_on_outlined,
                                      size: sizes.iconMd,
                                      color: colors.primary,
                                    ),
                                    SizedBox(width: spacing.xs),
                                    Text(
                                      cityLabel,
                                      style: textStyles.titleSmall,
                                    ),
                                    SizedBox(width: spacing.xs),
                                    Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: sizes.iconMd,
                                      color: colors.textMuted,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: spacing.lg),

                    // Search bar trigger
                    AppCard(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: spacing.lg,
                        vertical: spacing.md,
                      ),
                      onTap: widget.onJumpToSearch,
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.search_rounded,
                            size: sizes.iconLg,
                            color: colors.textMuted,
                          ),
                          SizedBox(width: spacing.md),
                          Expanded(
                            child: Text(
                              l10n.homeSearchPlaceholder,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textStyles.bodyMedium?.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: spacing.xl),

                    // "In season now" carousel (hidden if none active)
                    if (activeSeasons.isNotEmpty) ...<Widget>[
                      SectionHeader(title: l10n.inSeasonNowTitle),
                      SizedBox(height: spacing.md),
                      SizedBox(
                        height: 128,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: activeSeasons.length,
                          separatorBuilder: (_, _) =>
                              SizedBox(width: spacing.md),
                          itemBuilder: (context, index) {
                            final season = activeSeasons[index];
                            return _SeasonCarouselCard(
                              season: season,
                              categories: categories,
                              onSelectCategory: (catId) =>
                                  _openSearchWithCategory(catId),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: spacing.xl),
                    ],

                    // Category grid
                    SectionHeader(title: l10n.categoriesSectionTitle),
                    SizedBox(height: spacing.md),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: categories.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: spacing.sm,
                        mainAxisSpacing: spacing.sm,
                        mainAxisExtent: 88,
                      ),
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        final label = locale.languageCode == 'ur'
                            ? cat.nameUr
                            : cat.nameEn;
                        return AppCard(
                          padding: EdgeInsetsDirectional.all(spacing.sm),
                          onTap: () => _openSearchWithCategory(cat.id),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Icon(
                                EquipmentCategoryHelper.iconForCategory(cat.id),
                                size: sizes.iconLg,
                                color: colors.primary,
                              ),
                              SizedBox(height: spacing.xs),
                              Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: textStyles.labelLarge,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    SizedBox(height: spacing.xl),

                    // Recently viewed strip (local shared_preferences only, last 10)
                    if (recentlyViewed.isNotEmpty) ...<Widget>[
                      SectionHeader(title: l10n.recentlyViewedTitle),
                      SizedBox(height: spacing.md),
                      SizedBox(
                        height: 196,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: recentlyViewed.length,
                          separatorBuilder: (_, _) =>
                              SizedBox(width: spacing.md),
                          itemBuilder: (context, index) {
                            final item = recentlyViewed[index];
                            return _RecentlyViewedCard(
                              item: item,
                              onTap: () => context.push('/equipment/${item.id}'),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: spacing.xl),
                    ],

                    // Nearby feed heading
                    SectionHeader(
                      title: l10n.nearbyMachinesTitle(cityLabel),
                      actionLabel: l10n.seeAll,
                      onAction: () =>
                          _openSearchWithCategory(null, clearCity: false),
                    ),
                    SizedBox(height: spacing.md),
                  ]),
                ),
              ),

              // Nearby feed body states
              if (_isLoadingNearby)
                SliverPadding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    spacing.lg,
                    spacing.zero,
                    spacing.lg,
                    spacing.xl,
                  ),
                  sliver: const SliverToBoxAdapter(
                    child: SkeletonLoader(itemCount: 2),
                  ),
                )
              else if (_hasNearbyError)
                SliverPadding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    spacing.lg,
                    spacing.zero,
                    spacing.lg,
                    spacing.xl,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: ErrorState(
                      message: l10n.errorLoadMachines,
                      onRetry: () => _fetchNearby(rawCity),
                    ),
                  ),
                )
              else if (_nearby.items.isEmpty)
                SliverPadding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    spacing.lg,
                    spacing.zero,
                    spacing.lg,
                    spacing.xl,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: EmptyState(
                      icon: Icons.agriculture_outlined,
                      title: l10n.nearbyEmptyTitle(cityLabel),
                      message: l10n.nearbyEmptyMessage,
                      actionLabel: l10n.browseAllCitiesAction,
                      onAction: () =>
                          _openSearchWithCategory(null, clearCity: true),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    spacing.lg,
                    spacing.zero,
                    spacing.lg,
                    spacing.xxl,
                  ),
                  sliver: SliverList.separated(
                    itemCount:
                        _nearby.items.length + (_nearby.hasMore ? 1 : 0),
                    separatorBuilder: (_, _) => SizedBox(height: spacing.md),
                    itemBuilder: (context, index) {
                      if (index >= _nearby.items.length) {
                        return AppButton.secondary(
                          label: l10n.loadMoreAction,
                          isLoading: _isLoadingMore,
                          onPressed: _loadMoreNearby,
                        );
                      }
                      final eq = _nearby.items[index];
                      return EquipmentListingCard(
                        equipment: eq,
                        categories: categories,
                        onTap: () => context.push('/equipment/${eq.id}'),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SeasonCarouselCard extends ConsumerWidget {
  const _SeasonCarouselCard({
    required this.season,
    required this.categories,
    required this.onSelectCategory,
  });

  final CropSeason season;
  final List<CategoryConfigItem> categories;
  final ValueChanged<String> onSelectCategory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);

    return SizedBox(
      width: 264,
      child: AppCard(
        backgroundColor: colors.accentContainer,
        borderColor: colors.accentBorder,
        onTap: () => onSelectCategory(season.categories.first),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.wb_sunny_outlined,
                  size: sizes.iconMd,
                  color: colors.onAccentContainer,
                ),
                SizedBox(width: spacing.xs),
                Expanded(
                  child: Text(
                    season.localizedTitle(l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyles.titleMedium?.copyWith(
                      color: colors.onAccentContainer,
                    ),
                  ),
                ),
              ],
            ),
            Wrap(
              spacing: spacing.xs,
              runSpacing: spacing.xs,
              children: season.categories
                  .take(3)
                  .map((catId) {
                    final label = EquipmentCategoryHelper.localizedLabel(
                      catId,
                      locale: locale,
                      l10n: l10n,
                      categories: categories,
                    );
                    return DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: sizes.pillBorderRadius,
                        border: Border.all(
                          color: colors.accentBorder,
                          width: sizes.borderWidth,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: spacing.sm,
                          vertical: spacing.xs,
                        ),
                        child: Text(
                          label,
                          style: textStyles.labelMedium,
                        ),
                      ),
                    );
                  })
                  .toList(growable: false),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentlyViewedCard extends ConsumerWidget {
  const _RecentlyViewedCard({
    required this.item,
    required this.onTap,
  });

  final RecentlyViewedItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);

    final cityLabel =
        findSupportedCity(item.city)?.localizedName(locale) ?? item.city;

    return SizedBox(
      width: 210,
      child: AppCard(
        padding: EdgeInsetsDirectional.zero,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: ColoredBox(
                color: colors.surfaceSubtle,
                child: item.coverPhoto.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: item.coverPhoto,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) => Icon(
                          EquipmentCategoryHelper.iconForCategory(
                            item.category,
                          ),
                          size: sizes.iconLg,
                          color: colors.textMuted,
                        ),
                      )
                    : Icon(
                        EquipmentCategoryHelper.iconForCategory(item.category),
                        size: sizes.iconLg,
                        color: colors.textMuted,
                      ),
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.all(spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyles.titleSmall,
                  ),
                  SizedBox(height: spacing.xs),
                  Text(
                    cityLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyles.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  SizedBox(height: spacing.xs),
                  PriceText(
                    amount: item.ratePerDay,
                    unitLabel: l10n.perDay,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
