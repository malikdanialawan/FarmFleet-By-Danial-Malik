import 'package:farmfleet/core/config/cities.dart';
import 'package:farmfleet/core/config/seasons.dart';
import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/router/app_router.dart';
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
  final PageController _seasonPageController = PageController(
    viewportFraction: 0.86,
  );
  int _seasonPageIndex = 0;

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
    _seasonPageController.dispose();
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

    final allSeasons = DefaultSeasons.resolveAll(seasonsConfig);
    final activeIds = activeSeasons.map((s) => s.id).toSet();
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

    final activeCatSet = activeSeasons.expand((s) => s.categories).toSet();
    final inSeasonMachines = _nearby.items
        .where((e) => activeCatSet.isEmpty || activeCatSet.contains(e.category))
        .take(2)
        .toList(growable: false);

    return Scaffold(
      floatingActionButton: TapScale(
        onTap: () => context.push(AppRoutes.aiChat),
        child: LiquidGlass(
          borderRadius: sizes.pillBorderRadius,
          tintColor: colors.primary,
          tintOpacity: 0.9,
          borderOpacity: 0.4,
          child: FloatingActionButton.extended(
            onPressed: () => context.push(AppRoutes.aiChat),
            elevation: 0,
            highlightElevation: 0,
            backgroundColor: colors.transparent,
            foregroundColor: colors.onPrimary,
            icon: const Icon(Icons.smart_toy_rounded),
            label: Text(
              l10n.homeAskAiButton,
              style: textStyles.labelLarge?.copyWith(
                color: colors.onPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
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
            SliverAppBar(
              pinned: true,
              expandedHeight: 280,
              toolbarHeight: 56,
              backgroundColor: colors.heroGradientStart,
              foregroundColor: colors.heroText,
              systemOverlayStyle: SystemUiOverlayStyle.light,
              title: Text(
                greeting,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textStyles.titleMedium?.copyWith(
                  color: colors.heroText,
                  fontWeight: FontWeight.w800,
                ),
              ),
              actions: <Widget>[
                IconButton(
                  tooltip: l10n.aiAssistantTitle,
                  icon: Icon(
                    Icons.smart_toy_outlined,
                    color: colors.heroText,
                  ),
                  onPressed: () => context.push(AppRoutes.aiChat),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.only(end: spacing.sm),
                  child: Material(
                    color: colors.heroText.withValues(alpha: 0.16),
                    shape: RoundedRectangleBorder(
                      borderRadius: sizes.pillBorderRadius,
                      side: BorderSide(
                        color: colors.heroText.withValues(alpha: 0.3),
                        width: sizes.borderWidth,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: sizes.pillBorderRadius,
                      onTap: appUser == null
                          ? null
                          : () => _showCityPickerSheet(appUser.uid, rawCity),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: sizes.minTapTarget,
                        ),
                        child: Padding(
                          padding: EdgeInsetsDirectional.symmetric(
                            horizontal: spacing.md,
                            vertical: spacing.xs,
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
                                style: textStyles.titleSmall?.copyWith(
                                  color: colors.heroText,
                                ),
                              ),
                              SizedBox(width: spacing.xs),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: sizes.iconMd,
                                color: colors.heroTextMuted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: disableAnimations
                    ? CollapseMode.pin
                    : CollapseMode.parallax,
                background: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    DecoratedBox(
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
                    if (!lowDataMode)
                      RepaintBoundary(
                        child: AssetPhoto(
                          assetPath: heroAsset,
                          cacheWidth: 1080,
                        ),
                      ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: AlignmentDirectional.topCenter,
                          end: AlignmentDirectional.bottomCenter,
                          colors: <Color>[
                            colors.brandGreen.withValues(alpha: 0.56),
                            colors.heroGradientEnd.withValues(alpha: 0.88),
                          ],
                        ),
                      ),
                    ),
                    SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          spacing.lg,
                          56 + spacing.sm,
                          spacing.lg,
                          spacing.xl + 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.accent,
                                borderRadius: sizes.pillBorderRadius,
                              ),
                              child: Padding(
                                padding: EdgeInsetsDirectional.symmetric(
                                  horizontal: spacing.md,
                                  vertical: spacing.xs,
                                ),
                                child: Text(
                                  seasonWord,
                                  style: textStyles.labelMedium?.copyWith(
                                    color: colors.onAccent,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: spacing.sm),
                            HighlightedHeadline(
                              text: l10n.homeHeroHeadline(seasonWord),
                              style: textStyles.displayMedium?.copyWith(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: colors.heroText,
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
            SliverToBoxAdapter(
              child: Transform.translate(
                offset: const Offset(0, -12),
                child: Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: spacing.lg,
                  ),
                  child: TapScale(
                    onTap: widget.onJumpToSearch,
                    child: Material(
                      elevation: 8,
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(14),
                      clipBehavior: Clip.antiAlias,
                      child: Padding(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: spacing.lg,
                          vertical: spacing.md,
                        ),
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
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsetsDirectional.fromSTEB(
                spacing.lg,
                spacing.sm,
                spacing.lg,
                spacing.md,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  const OfflineBanner(),

                  EntranceMotion(
                    index: 0,
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(bottom: spacing.md),
                      child: TapScale(
                        onTap: () => context.push(AppRoutes.aiChat),
                        child: LiquidGlass(
                          borderRadius: sizes.cardBorderRadius,
                          tintColor: colors.primaryContainer,
                          tintOpacity: 0.72,
                          borderOpacity: 0.45,
                          padding: EdgeInsetsDirectional.all(spacing.md),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: sizes.minTapTarget,
                            ),
                            child: Row(
                              children: <Widget>[
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: colors.primary,
                                    borderRadius:
                                        BorderRadius.circular(sizes.radius),
                                  ),
                                  child: Icon(
                                    Icons.smart_toy_rounded,
                                    color: colors.onPrimary,
                                    size: sizes.iconLg,
                                  ),
                                ),
                                SizedBox(width: spacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Text(
                                        l10n.homeAskAiTitle,
                                        style: textStyles.titleMedium?.copyWith(
                                          color: colors.textPrimary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(height: spacing.xs / 2),
                                      Text(
                                        l10n.homeAskAiSubtitle,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: textStyles.bodySmall?.copyWith(
                                          color: colors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: spacing.sm),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: sizes.iconSm,
                                  color: colors.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 2. Season carousel (redesigned 160dp SeasonCards + dots)
                  if (allSeasons.isNotEmpty) ...<Widget>[
                    SizedBox(
                      height: 160,
                      child: PageView.builder(
                        controller: _seasonPageController,
                        padEnds: false,
                        itemCount: allSeasons.length,
                        onPageChanged: (idx) {
                          setState(() => _seasonPageIndex = idx);
                        },
                        itemBuilder: (context, index) {
                          final season = allSeasons[index];
                          const seasonPhotos = <String>[
                            'assets/images/hero_harvest.jpg',
                            'assets/images/hero_sowing.jpg',
                            'assets/images/welcome_1.jpg',
                            'assets/images/welcome_2.jpg',
                            'assets/images/welcome_3.jpg',
                          ];
                          return Padding(
                            padding: EdgeInsetsDirectional.only(end: 16),
                            child: SeasonCard(
                              title: season.localizedTitle(l10n),
                              subtitle: l10n.seasonBannerLine(
                                season.localizedTitle(l10n),
                              ),
                              icon: Icons.wb_sunny_outlined,
                              backgroundAssetPath:
                                  seasonPhotos[index % seasonPhotos.length],
                              isActive: activeIds.contains(season.id),
                              nowLabel: l10n.seasonNowDotLabel,
                              onTap: () => _openSearchWithCategory(
                                season.categories.isNotEmpty
                                    ? season.categories.first
                                    : null,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: spacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List<Widget>.generate(allSeasons.length, (i) {
                        final isCurrent = i == _seasonPageIndex;
                        return Padding(
                          padding: EdgeInsetsDirectional.symmetric(
                            horizontal: 3,
                          ),
                          child: AnimatedContainer(
                            duration: disableAnimations
                                ? Duration.zero
                                : const Duration(milliseconds: 200),
                            width: isCurrent ? 14 : 6,
                            height: isCurrent ? 2 : 6,
                            decoration: BoxDecoration(
                              color: isCurrent
                                  ? colors.accent
                                  : colors.textMuted.withValues(alpha: 0.4),
                              borderRadius: sizes.pillBorderRadius,
                            ),
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: spacing.md),
                    FurrowDivider(verticalPadding: spacing.sm),
                    SizedBox(height: spacing.md),
                  ],

                  // 3. Browse by category (2-row horizontal scroll of icon tiles)
                  SectionHeader(title: l10n.browseByCategoryTitle),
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
                        return CategoryTile(
                          label: label,
                          icon: EquipmentCategoryHelper.iconForCategory(cat.id),
                          tintIndex: index,
                          onTap: () => _openSearchWithCategory(cat.id),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: spacing.md),
                  FurrowDivider(verticalPadding: spacing.sm),
                  SizedBox(height: spacing.md),

                  // 4. In season now (2 FeaturedEquipmentCards or furrow empty tile)
                  SectionHeader(
                    title: l10n.inSeasonNowTitle,
                    actionLabel: l10n.seeAll,
                    onAction: () => _openSearchWithCategory(
                      activeCatSet.isNotEmpty ? activeCatSet.first : null,
                    ),
                  ),
                  SizedBox(height: spacing.md),
                  if (inSeasonMachines.length >= 2)
                    SizedBox(
                      height: 158,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: inSeasonMachines.length,
                        separatorBuilder: (_, _) =>
                            SizedBox(width: spacing.md),
                        itemBuilder: (context, index) {
                          final eq = inSeasonMachines[index];
                          return FeaturedEquipmentCard(
                            title: eq.title,
                            priceText:
                                '${AppFormatters.formatPkr(eq.ratePerDay)} ${l10n.perDay}',
                            featuredLabel: l10n.badgeFeatured,
                            imageUrl:
                                eq.photos.isNotEmpty ? eq.photos.first : null,
                            onTap: () => context.push('/equipment/${eq.id}'),
                          );
                        },
                      ),
                    )
                  else
                    AppCard(
                      padding: EdgeInsetsDirectional.zero,
                      child: Stack(
                        children: <Widget>[
                          const Positioned.fill(
                            child: FurrowPattern(
                              tone: FurrowTone.ochre,
                              lineCount: 4,
                              opacity: 0.14,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsetsDirectional.all(spacing.lg),
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  Icons.agriculture_rounded,
                                  size: sizes.iconXl,
                                  color: colors.primary,
                                ),
                                SizedBox(width: spacing.md),
                                Expanded(
                                  child: Text(
                                    l10n.nearbyEmptyMessage,
                                    style: textStyles.bodyMedium?.copyWith(
                                      color: colors.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  SizedBox(height: spacing.md),
                  FurrowDivider(verticalPadding: spacing.sm),
                  SizedBox(height: spacing.md),

                  // 5. Near you heading
                  SectionHeader(
                    title: l10n.nearYouTitle,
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
                    spacing.lg,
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

              // 6. Recently viewed + 7. Request a machine banner
              SliverPadding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  spacing.lg,
                  spacing.md,
                  spacing.lg,
                  spacing.xxl,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    if (recentlyViewed.isNotEmpty) ...<Widget>[
                      FurrowDivider(verticalPadding: spacing.sm),
                      SizedBox(height: spacing.md),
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
                      SizedBox(height: spacing.lg),
                    ],
                    FurrowDivider(verticalPadding: spacing.sm),
                    SizedBox(height: spacing.md),
                    Material(
                      color: colors.accent,
                      shape: RoundedRectangleBorder(
                        borderRadius: sizes.cardBorderRadius,
                        side: BorderSide(
                          color: colors.accentBorder,
                          width: sizes.borderWidth,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: widget.onJumpToSearch,
                        child: Stack(
                          children: <Widget>[
                            const Positioned.fill(
                              child: FurrowPattern(
                                tone: FurrowTone.green,
                                lineCount: 5,
                                opacity: 0.12,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsetsDirectional.all(spacing.lg),
                              child: Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.campaign_rounded,
                                    size: sizes.iconXl,
                                    color: colors.onAccent,
                                  ),
                                  SizedBox(width: spacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Text(
                                          l10n.requestMachineBannerTitle,
                                          style:
                                              textStyles.titleMedium?.copyWith(
                                            color: colors.onAccent,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        SizedBox(height: spacing.xs / 2),
                                        Text(
                                          l10n.requestMachineBannerSubtitle,
                                          style: textStyles.bodySmall?.copyWith(
                                            color: colors.onAccent
                                                .withValues(alpha: 0.85),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: spacing.sm),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: sizes.iconLg,
                                    color: colors.onAccent,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
    );
  }
}
