import 'package:farmfleet/core/config/cities.dart';
import 'package:farmfleet/core/config/seasons.dart';
import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/discovery/data/recently_viewed_storage.dart';
import 'package:farmfleet/features/discovery/presentation/discovery_providers.dart';
import 'package:farmfleet/features/discovery/presentation/widgets/equipment_listing_card.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/listings/domain/equipment_category_helper.dart';
import 'package:farmfleet/features/settings/presentation/settings_providers.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

    final lowDataMode = ref.watch(lowDataModeProvider);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final firstName = (appUser?.name.trim() ?? '').split(RegExp(r'\s+')).first;
    final hour = DateTime.now().hour;
    final greeting = firstName.isNotEmpty
        ? (hour < 12
            ? l10n.greetingMorning(firstName)
            : hour < 17
                ? l10n.greetingAfternoon(firstName)
                : l10n.greetingEvening(firstName))
        : (hour < 12
            ? l10n.greetingMorningDefault
            : hour < 17
                ? l10n.greetingAfternoonDefault
                : l10n.greetingEveningDefault);

    final primarySeason = activeSeasons.isNotEmpty ? activeSeasons.first : null;
    final isSowingSeason = primarySeason != null &&
        (primarySeason.id.contains('sowing') ||
            primarySeason.id.contains('transplanting'));
    final heroAsset = isSowingSeason
        ? 'assets/images/hero_sowing.jpg'
        : 'assets/images/hero_harvest.jpg';
    final seasonWord = primarySeason != null
        ? primarySeason.localizedTitle(l10n)
        : l10n.homeHeroSeasonFallback;

    return Scaffold(
      body: FurrowRefreshIndicator(
        onRefresh: () async {
          ref.invalidate(categoriesConfigFutureProvider);
          ref.invalidate(seasonsConfigFutureProvider);
          await _fetchNearby(rawCity);
        },
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: _HomePhotoHero(
                greeting: greeting,
                cityLabel: cityLabel,
                heroHeadline: l10n.homeHeroHeadline(seasonWord),
                searchPlaceholder: l10n.homeSearchPlaceholder,
                heroAssetPath: heroAsset,
                lowDataMode: lowDataMode,
                disableAnimations: disableAnimations,
                scrollController: _scrollController,
                onCityTap: appUser == null
                    ? null
                    : () => _showCityPickerSheet(appUser.uid, rawCity),
                onSearchTap: widget.onJumpToSearch,
              ),
            ),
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

                  // "In season now" carousel (hidden if none active)
                  if (activeSeasons.isNotEmpty) ...<Widget>[
                    SectionHeader(title: l10n.inSeasonNowTitle),
                    SizedBox(height: spacing.md),
                    SizedBox(
                      height: 92,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: activeSeasons.length,
                        separatorBuilder: (_, _) =>
                            SizedBox(width: spacing.md),
                        itemBuilder: (context, index) {
                          final season = activeSeasons[index];
                          final subtitle = season.categories
                              .take(2)
                              .map(
                                (catId) =>
                                    EquipmentCategoryHelper.localizedLabel(
                                  catId,
                                  locale: locale,
                                  l10n: l10n,
                                  categories: categories,
                                ),
                              )
                              .join(' · ');
                          return SeasonCard(
                            title: season.localizedTitle(l10n),
                            subtitle: l10n.seasonBannerLine(
                              season.localizedTitle(l10n),
                            ),
                            icon: Icons.wb_sunny_outlined,
                            onTap: () =>
                                _openSearchWithCategory(season.categories.first),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: spacing.md),
                    FurrowDivider(verticalPadding: spacing.sm),
                    SizedBox(height: spacing.md),
                  ],

                  // Category 2 scrollable rows
                  SectionHeader(title: l10n.categoriesSectionTitle),
                  SizedBox(height: spacing.md),
                  SizedBox(
                    height: 204,
                    child: GridView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: spacing.sm,
                        mainAxisSpacing: spacing.sm,
                        mainAxisExtent: 100,
                      ),
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        final label = locale.languageCode == 'ur'
                            ? cat.nameUr
                            : cat.nameEn;
                        final catPhoto = switch (cat.id) {
                          'tractor' => 'assets/images/cat_tractor.jpg',
                          'harvester' => 'assets/images/cat_harvester.jpg',
                          'sprayer' => 'assets/images/cat_sprayer.jpg',
                          _ => null,
                        };
                        return CategoryTile(
                          label: label,
                          icon: EquipmentCategoryHelper.iconForCategory(cat.id),
                          tintIndex: index,
                          backgroundAssetPath: catPhoto,
                          onTap: () => _openSearchWithCategory(cat.id),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: spacing.md),
                  FurrowDivider(verticalPadding: spacing.sm),
                  SizedBox(height: spacing.md),

                  // Recently viewed strip (compact MachineCard)
                  if (recentlyViewed.isNotEmpty) ...<Widget>[
                    SectionHeader(title: l10n.recentlyViewedTitle),
                    SizedBox(height: spacing.md),
                    SizedBox(
                      height: 108,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: recentlyViewed.length,
                        separatorBuilder: (_, _) =>
                            SizedBox(width: spacing.md),
                        itemBuilder: (context, index) {
                          final item = recentlyViewed[index];
                          final itemCity =
                              findSupportedCity(item.city)?.localizedName(
                                    locale,
                                  ) ??
                                  item.city;
                          return SizedBox(
                            width: 288,
                            child: MachineCard(
                              compact: true,
                              title: item.title,
                              subtitle: itemCity,
                              priceText:
                                  '${AppFormatters.formatPkr(item.ratePerDay)} ${l10n.perDay}',
                              imageUrl: item.coverPhoto.isNotEmpty
                                  ? item.coverPhoto
                                  : null,
                              onTap: () =>
                                  context.push('/equipment/${item.id}'),
                            ),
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
    );
  }
}

class _HomePhotoHero extends StatelessWidget {
  const _HomePhotoHero({
    required this.greeting,
    required this.cityLabel,
    required this.heroHeadline,
    required this.searchPlaceholder,
    required this.heroAssetPath,
    required this.lowDataMode,
    required this.disableAnimations,
    required this.scrollController,
    required this.onCityTap,
    required this.onSearchTap,
  });

  final String greeting;
  final String cityLabel;
  final String heroHeadline;
  final String searchPlaceholder;
  final String heroAssetPath;
  final bool lowDataMode;
  final bool disableAnimations;
  final ScrollController scrollController;
  final VoidCallback? onCityTap;
  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final photoChild = lowDataMode
        ? DecoratedBox(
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
          )
        : AssetPhoto(
            assetPath: heroAssetPath,
            cacheWidth: 1080,
          );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(sizes.heroCurveRadius),
                ),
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
                    children: <Widget>[
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: disableAnimations
                              ? photoChild
                              : AnimatedBuilder(
                                  animation: scrollController,
                                  builder: (context, child) {
                                    final offset = scrollController.hasClients
                                        ? (scrollController.offset * 0.3)
                                            .clamp(-40.0, 60.0)
                                        : 0.0;
                                    return Transform.translate(
                                      offset: Offset(0, offset),
                                      child: child,
                                    );
                                  },
                                  child: photoChild,
                                ),
                        ),
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: AlignmentDirectional.topCenter,
                              end: AlignmentDirectional.bottomCenter,
                              colors: <Color>[
                                colors.brandGreen.withValues(alpha: 0.62),
                                colors.heroGradientEnd.withValues(alpha: 0.88),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            spacing.lg,
                            spacing.md,
                            spacing.lg,
                            spacing.xxl + spacing.md,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      greeting,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textStyles.titleMedium?.copyWith(
                                        color: colors.heroTextMuted,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: spacing.sm),
                                  Material(
                                    color: colors.heroText
                                        .withValues(alpha: 0.16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: sizes.pillBorderRadius,
                                      side: BorderSide(
                                        color: colors.heroText
                                            .withValues(alpha: 0.3),
                                        width: sizes.borderWidth,
                                      ),
                                    ),
                                    child: InkWell(
                                      borderRadius: sizes.pillBorderRadius,
                                      onTap: onCityTap,
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          minHeight: sizes.minTapTarget,
                                        ),
                                        child: Padding(
                                          padding:
                                              EdgeInsetsDirectional.symmetric(
                                            horizontal: spacing.md,
                                            vertical: spacing.sm,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              Icon(
                                                Icons.location_on_rounded,
                                                size: sizes.iconMd,
                                                color: colors.accent,
                                              ),
                                              SizedBox(width: spacing.xs),
                                              Text(
                                                cityLabel,
                                                style: textStyles.titleSmall
                                                    ?.copyWith(
                                                  color: colors.heroText,
                                                ),
                                              ),
                                              SizedBox(width: spacing.xs),
                                              Icon(
                                                Icons
                                                    .keyboard_arrow_down_rounded,
                                                size: sizes.iconMd,
                                                color: colors.heroTextMuted,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: spacing.md),
                              HighlightedHeadline(
                                text: heroHeadline,
                                style: textStyles.displayMedium?.copyWith(
                                  color: colors.heroText,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PositionedDirectional(
                start: spacing.lg,
                end: spacing.lg,
                bottom: -24,
                child: AppCard(
                  backgroundColor: colors.surface,
                  borderColor: colors.border,
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: spacing.lg,
                    vertical: spacing.md,
                  ),
                  onTap: onSearchTap,
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.search_rounded,
                        size: sizes.iconLg,
                        color: colors.primary,
                      ),
                      SizedBox(width: spacing.md),
                      Expanded(
                        child: Text(
                          searchPlaceholder,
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
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
