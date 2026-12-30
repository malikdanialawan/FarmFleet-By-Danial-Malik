import 'package:farmfleet/core/config/cities.dart';
import 'package:farmfleet/core/config/seasons.dart';
import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/router/app_router.dart';
import 'package:farmfleet/core/theme/app_palette.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/discovery/presentation/discovery_providers.dart';
import 'package:farmfleet/features/discovery/presentation/widgets/home_editorial_widgets.dart';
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
    viewportFraction: 0.85,
  );
  final PageController _featuredPageController = PageController(
    viewportFraction: 0.88,
  );
  int _seasonPageIndex = 0;
  double _seasonPage = 0.0;
  double _scrollOffset = 0.0;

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
    _seasonPageController.addListener(_onSeasonScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _seasonPageController
      ..removeListener(_onSeasonScroll)
      ..dispose();
    _featuredPageController.dispose();
    super.dispose();
  }

  void _onSeasonScroll() {
    if (!_seasonPageController.hasClients) return;
    final p = _seasonPageController.page;
    if (p != null && (p - _seasonPage).abs() > 0.01) {
      setState(() => _seasonPage = p);
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels < 260 && (pos.pixels - _scrollOffset).abs() > 1.5) {
      setState(() => _scrollOffset = pos.pixels.clamp(0.0, 260.0));
    }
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
    setState(() => _isLoadingMore = true);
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
      setState(() => _isLoadingMore = false);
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
      isScrollControlled: true,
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
                  padding: EdgeInsetsDirectional.fromSTEB(
                    spacing.lg,
                    spacing.sm,
                    spacing.md,
                    spacing.sm,
                  ),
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
                Expanded(
                  child: ListView.builder(
                    itemCount: supportedCities.length,
                    itemBuilder: (context, index) {
                      final city = supportedCities[index];
                      final isSelected = city.nameEn.toLowerCase() ==
                          currentCity.trim().toLowerCase();
                      return InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          Navigator.of(sheetContext).pop(city);
                        },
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
                                          ? FontWeight.w800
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
    final allSeasons = DefaultSeasons.resolveAll(seasonsConfig);
    final activeIds = activeSeasons.map((s) => s.id).toSet();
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

    final featuredMachines = _nearby.items.take(5).toList(growable: false);
    final parallaxY = disableAnimations ? 0.0 : _scrollOffset * 0.24;
    const seasonPhotos = <String>[
      'assets/images/hero_harvest.jpg',
      'assets/images/hero_sowing.jpg',
      'assets/images/welcome_1.jpg',
      'assets/images/welcome_2.jpg',
      'assets/images/welcome_3.jpg',
    ];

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
            // 1. CLEAN FOREST-GREEN CURVED HERO + FLOATING CAPSULE SEARCH BAR
            SliverToBoxAdapter(
              child: SizedBox(
                height: 288,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      bottom: 22,
                      child: ClipPath(
                        clipper: const SweepingHeroClipper(),
                        child: Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: AlignmentDirectional.topStart,
                                  end: AlignmentDirectional.bottomEnd,
                                  colors: <Color>[
                                    AppPalette.fieldGreen,
                                    AppPalette.fieldGreenDeep,
                                  ],
                                ),
                              ),
                            ),
                            if (!lowDataMode)
                              Transform.translate(
                                offset: Offset(0, parallaxY),
                                child: RepaintBoundary(
                                  child: AssetPhoto(
                                    assetPath: heroAsset,
                                    cacheWidth: 1080,
                                  ),
                                ),
                              ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: <Color>[
                                    AppPalette.fieldGreenDeep
                                        .withValues(alpha: 0.56),
                                    AppPalette.ink.withValues(alpha: 0.88),
                                  ],
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: CustomPaint(
                                painter: HomeHeroCanvasPainter(
                                  lineColor:
                                      colors.heroText.withValues(alpha: 0.08),
                                ),
                              ),
                            ),
                            SafeArea(
                              bottom: false,
                              child: Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                  spacing.lg,
                                  spacing.sm,
                                  spacing.lg,
                                  spacing.xxl,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: Text(
                                            greeting,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: textStyles.titleMedium
                                                ?.copyWith(
                                              color: colors.heroText,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: spacing.sm),
                                        Material(
                                          color: colors.heroText
                                              .withValues(alpha: 0.16),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                sizes.pillBorderRadius,
                                          ),
                                          child: InkWell(
                                            borderRadius:
                                                sizes.pillBorderRadius,
                                            onTap: appUser == null
                                                ? null
                                                : () {
                                                    HapticFeedback
                                                        .selectionClick();
                                                    _showCityPickerSheet(
                                                      appUser.uid,
                                                      rawCity,
                                                    );
                                                  },
                                            child: ConstrainedBox(
                                              constraints: const BoxConstraints(
                                                minHeight: 40,
                                              ),
                                              child: Padding(
                                                padding:
                                                    EdgeInsetsDirectional
                                                        .symmetric(
                                                  horizontal: spacing.md,
                                                  vertical: 4,
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: <Widget>[
                                                    Icon(
                                                      Icons.location_on_rounded,
                                                      size: 16,
                                                      color: colors.accent,
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      cityLabel,
                                                      style: textStyles
                                                          .labelMedium
                                                          ?.copyWith(
                                                        color: colors.heroText,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 2),
                                                    Icon(
                                                      Icons
                                                          .keyboard_arrow_down_rounded,
                                                      size: 16,
                                                      color: colors
                                                          .heroTextMuted,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Spacer(),
                                    HighlightedHeadline(
                                      text: l10n.homeHeroHeadline(seasonWord),
                                      maxLines: 2,
                                      style: textStyles.headlineLarge?.copyWith(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                        color: colors.heroText,
                                        height: 1.18,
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

                    // Clean floating white capsule search bar
                    Positioned(
                      left: spacing.lg,
                      right: spacing.lg,
                      bottom: 0,
                      child: TapScale(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          widget.onJumpToSearch();
                        },
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: sizes.pillBorderRadius,
                            border: Border.all(
                              color: colors.borderSubtle,
                              width: sizes.borderWidth,
                            ),
                            boxShadow: context.cardShadow,
                          ),
                          child: Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                              spacing.lg,
                              12,
                              12,
                              12,
                            ),
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  Icons.search_rounded,
                                  size: sizes.iconMd + 2,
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
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: context.sageSurface,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.tune_rounded,
                                    size: 18,
                                    color: colors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: EdgeInsetsDirectional.fromSTEB(
                spacing.lg,
                spacing.lg,
                spacing.lg,
                spacing.zero,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  const OfflineBanner(),

                  // 2. SNAPPING SEASON CAROUSEL (scale + fade + stretching ochre dot)
                  if (allSeasons.isNotEmpty) ...<Widget>[
                    SizedBox(
                      height: 158,
                      child: PageView.builder(
                        controller: _seasonPageController,
                        padEnds: false,
                        itemCount: allSeasons.length,
                        onPageChanged: (idx) {
                          HapticFeedback.selectionClick();
                          setState(() => _seasonPageIndex = idx);
                        },
                        itemBuilder: (context, index) {
                          final season = allSeasons[index];
                          final dist = (_seasonPage - index).abs().clamp(0.0, 1.0);
                          final scale = disableAnimations
                              ? 1.0
                              : (1.0 - (dist * 0.07));
                          final opacity = disableAnimations
                              ? 1.0
                              : (1.0 - (dist * 0.25));

                          return Padding(
                            padding: EdgeInsetsDirectional.only(end: spacing.md),
                            child: Transform.scale(
                              scale: scale,
                              child: Opacity(
                                opacity: opacity,
                                child: SeasonSnapCard(
                                  title: season.localizedTitle(l10n),
                                  subtitle: l10n.seasonBannerLine(
                                    season.localizedTitle(l10n),
                                  ),
                                  assetPath: seasonPhotos[
                                      index % seasonPhotos.length],
                                  toneIndex: index,
                                  isActive: activeIds.contains(season.id),
                                  nowLabel: l10n.seasonNowDotLabel,
                                  onTap: () => _openSearchWithCategory(
                                    season.categories.isNotEmpty
                                        ? season.categories.first
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: spacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List<Widget>.generate(
                        allSeasons.length.clamp(0, 5),
                        (i) {
                          final isCurrent = i == (_seasonPageIndex % 5);
                        return Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 3,
                          ),
                          child: AnimatedContainer(
                            duration: disableAnimations
                                ? Duration.zero
                                : const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                            width: isCurrent ? 22 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: isCurrent
                                  ? colors.accent
                                  : colors.textMuted.withValues(alpha: 0.35),
                              borderRadius: sizes.pillBorderRadius,
                            ),
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: spacing.lg),
                  ],

                  // 3. ASYMMETRIC BENTO BLOCK (AI Copilot + In Season + Browse)
                  EntranceMotion(
                    index: 0,
                    child: HomeBentoBlock(
                      aiTitle: l10n.homeAskAiTitle,
                      aiSubtitle: l10n.homeAskAiSubtitle,
                      aiCta: l10n.homeAskAiButton,
                      seasonTitle: l10n.seasonNowDotLabel,
                      seasonSubtitle: seasonWord,
                      requestTitle: l10n.browseAllCitiesAction,
                      onAiTap: () => context.push(AppRoutes.aiChat),
                      onSeasonTap: () => _openSearchWithCategory(
                        primarySeason != null &&
                                primarySeason.categories.isNotEmpty
                            ? primarySeason.categories.first
                            : null,
                      ),
                      onRequestTap: () =>
                          _openSearchWithCategory(null, clearCity: true),
                    ),
                  ),
                  SizedBox(height: spacing.xl),

                  // 4. CATEGORIES (compact unified tonal strip)
                  SectionHeader(title: l10n.browseByCategoryTitle),
                  SizedBox(height: spacing.md),
                  SizedBox(
                    height: 76,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, _) => SizedBox(width: spacing.sm),
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        final label = locale.languageCode == 'ur'
                            ? cat.nameUr
                            : cat.nameEn;
                        return CategoryTile(
                          label: label,
                          icon: EquipmentCategoryHelper.iconForCategory(cat.id),
                          tintIndex: index,
                          size: 86,
                          onTap: () => _openSearchWithCategory(cat.id),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: spacing.xl),

                  // 5. FEATURED MACHINERY CAROUSEL (overlapping sheet + ochre price)
                  SectionHeader(
                    title: l10n.inSeasonNowTitle,
                    actionLabel: l10n.seeAll,
                    onAction: () =>
                        _openSearchWithCategory(null, clearCity: false),
                  ),
                  SizedBox(height: spacing.md),
                  if (_isLoadingNearby)
                    const HomeCarouselSkeleton()
                  else if (featuredMachines.isNotEmpty)
                    SizedBox(
                      height: 256,
                      child: PageView.builder(
                        controller: _featuredPageController,
                        padEnds: false,
                        itemCount: featuredMachines.length,
                        itemBuilder: (context, index) {
                          final eq = featuredMachines[index];
                          final eqCity =
                              findSupportedCity(eq.city)?.localizedName(locale) ??
                                  eq.city;
                          return Padding(
                            padding: EdgeInsetsDirectional.only(end: spacing.md),
                            child: FeaturedMachineCarouselCard(
                              equipment: eq,
                              cityLabel: eqCity,
                              perDayLabel: l10n.perDay,
                              featuredLabel: l10n.badgeFeatured,
                              operatorLabel: l10n.availableLabel,
                              onTap: () => context.push('/equipment/${eq.id}'),
                            ),
                          );
                        },
                      ),
                    ),
                  SizedBox(height: spacing.xl),

                  // 6. NEAR YOU FEED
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

            if (_isLoadingNearby)
              SliverPadding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  spacing.lg,
                  spacing.zero,
                  spacing.lg,
                  spacing.xxl * 3.2,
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
                  spacing.xxl * 3.2,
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
                  spacing.xxl * 3.2,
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
                  spacing.xxl * 3.2,
                ),
                sliver: SliverList.separated(
                  itemCount: _nearby.items.length + (_nearby.hasMore ? 1 : 0),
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
                    final eqCity =
                        findSupportedCity(eq.city)?.localizedName(locale) ??
                            eq.city;
                    final matchedCat = categories
                        .where((c) => c.id == eq.category)
                        .firstOrNull;
                    final catLabel = matchedCat == null
                        ? eq.category
                        : (locale.languageCode == 'ur'
                            ? matchedCat.nameUr
                            : matchedCat.nameEn);
                    return EntranceMotion(
                      index: index.clamp(0, 4),
                      child: HomeShowcaseMachineCard(
                        equipment: eq,
                        categoryLabel: catLabel,
                        cityLabel: eqCity,
                        perDayLabel: l10n.perDay,
                        availableLabel: l10n.availableLabel,
                        onTap: () => context.push('/equipment/${eq.id}'),
                      ),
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
