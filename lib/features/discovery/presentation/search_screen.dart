import 'package:farmfleet/core/config/cities.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/widgets/inline_alert_banner.dart';
import 'package:farmfleet/features/discovery/presentation/discovery_providers.dart';
import 'package:farmfleet/features/discovery/presentation/widgets/equipment_listing_card.dart';
import 'package:farmfleet/features/listings/domain/equipment_category_helper.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final ScrollController _scrollController = ScrollController();
  late final TextEditingController _queryController;

  @override
  void initState() {
    super.initState();
    _queryController = TextEditingController(
      text: ref.read(searchControllerProvider).query,
    );
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _queryController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 240) {
      ref.read(searchControllerProvider.notifier).loadMore();
    }
  }

  String _sortLabel(SearchSortOption sort, AppLocalizations l10n) {
    return switch (sort) {
      SearchSortOption.newest => l10n.sortNewest,
      SearchSortOption.priceAsc => l10n.sortPriceLowToHigh,
      SearchSortOption.priceDesc => l10n.sortPriceHighToLow,
      SearchSortOption.distance => l10n.sortDistance,
      SearchSortOption.rating => l10n.sortRating,
    };
  }

  Future<void> _showSortSheet(SearchSortOption current) async {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final picked = await showModalBottomSheet<SearchSortOption>(
      context: context,
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(sizes.radius)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(vertical: spacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: spacing.lg,
                    vertical: spacing.sm,
                  ),
                  child: Text(l10n.sortLabel, style: textStyles.titleLarge),
                ),
                ...SearchSortOption.values.map((opt) {
                  final selected = opt == current;
                  return InkWell(
                    onTap: () => Navigator.of(sheetContext).pop(opt),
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
                                _sortLabel(opt, l10n),
                                style: textStyles.bodyLarge?.copyWith(
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: selected
                                      ? colors.primary
                                      : colors.textPrimary,
                                ),
                              ),
                            ),
                            if (selected)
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
                }),
              ],
            ),
          ),
        );
      },
    );

    if (picked != null && picked != current) {
      await ref.read(searchControllerProvider.notifier).setSort(picked);
    }
  }

  Future<void> _showFilterSheet(SearchState current) async {
    final l10n = AppLocalizations.of(context);
    final locale = ref.read(localeProvider);
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final minCtrl = TextEditingController(
      text: current.minPrice?.toString() ?? '',
    );
    final maxCtrl = TextEditingController(
      text: current.maxPrice?.toString() ?? '',
    );
    String? selectedCity = current.city;
    bool availableOnly = current.availableOnly;

    final applied = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(sizes.sheetTopRadius),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: EdgeInsetsDirectional.only(
                start: spacing.lg,
                end: spacing.lg,
                top: spacing.md,
                bottom:
                    MediaQuery.viewInsetsOf(sheetContext).bottom + spacing.lg,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.border,
                          borderRadius: sizes.pillBorderRadius,
                        ),
                        child: const SizedBox(width: 44, height: 4),
                      ),
                    ),
                    SizedBox(height: spacing.md),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            l10n.filtersAction,
                            style: textStyles.titleLarge,
                          ),
                        ),
                        AppButton.text(
                          label: l10n.resetFiltersAction,
                          onPressed: () {
                            setSheetState(() {
                              minCtrl.clear();
                              maxCtrl.clear();
                              selectedCity = null;
                              availableOnly = false;
                            });
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: spacing.md),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: AppTextField(
                            label: l10n.minPriceLabel,
                            controller: minCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                          ),
                        ),
                        SizedBox(width: spacing.md),
                        Expanded(
                          child: AppTextField(
                            label: l10n.maxPriceLabel,
                            controller: maxCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: spacing.lg),
                    Text(l10n.cityLabel, style: textStyles.titleSmall),
                    SizedBox(height: spacing.sm),
                    DropdownButtonFormField<String?>(
                      initialValue: selectedCity,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: colors.surface,
                        border: OutlineInputBorder(
                          borderRadius: sizes.cardBorderRadius,
                        ),
                      ),
                      items: <DropdownMenuItem<String?>>[
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(l10n.allCitiesLabel),
                        ),
                        ...supportedCities.map(
                          (city) => DropdownMenuItem<String?>(
                            value: city.nameEn,
                            child: Text(city.localizedName(locale)),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        setSheetState(() {
                          selectedCity = val;
                        });
                      },
                    ),
                    SizedBox(height: spacing.lg),
                    AppCard(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: spacing.md,
                        vertical: spacing.xs,
                      ),
                      child: SwitchListTile.adaptive(
                        contentPadding: EdgeInsetsDirectional.zero,
                        title: Text(
                          l10n.availableOnlyLabel,
                          style: textStyles.bodyLarge,
                        ),
                        value: availableOnly,
                        activeTrackColor: colors.primary,
                        onChanged: (val) {
                          setSheetState(() {
                            availableOnly = val;
                          });
                        },
                      ),
                    ),
                    SizedBox(height: spacing.xl),
                    AccentButton(
                      label: l10n.applyFiltersAction,
                      onPressed: () => Navigator.of(sheetContext).pop(true),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (applied == true) {
      final minVal = int.tryParse(minCtrl.text.trim());
      final maxVal = int.tryParse(maxCtrl.text.trim());
      await ref.read(searchControllerProvider.notifier).applyFilters(
        city: selectedCity,
        minPrice: minVal,
        maxPrice: maxVal,
        availableOnly: availableOnly,
      );
    }
    minCtrl.dispose();
    maxCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);

    final state = ref.watch(searchControllerProvider);
    if (_queryController.text != state.query &&
        !FocusScope.of(context).hasFocus) {
      _queryController.text = state.query;
    }

    final categoriesConfig = ref.watch(categoriesConfigFutureProvider).value;
    final categories = EquipmentCategoryHelper.resolveCategories(
      categoriesConfig,
      l10n,
    );
    final displayItems = state.displayItems;

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          HeroHeader(
            compact: true,
            height: 180,
            title: l10n.navSearch,
            backgroundAssetPath: 'assets/images/cat_tractor.jpg',
            trailing: state.hasActiveFilters
                ? TextButton(
                    onPressed: () {
                      _queryController.clear();
                      ref.read(searchControllerProvider.notifier).resetAll();
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: colors.accent,
                    ),
                    child: Text(l10n.resetFiltersAction),
                  )
                : null,
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      spacing.lg,
                      spacing.sm,
                      spacing.lg,
                      spacing.sm,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const OfflineBanner(),
                  // Search input + Filter & Sort buttons
                  AppTextField(
                    label: l10n.searchMachinesLabel,
                    controller: _queryController,
                    hintText: l10n.homeSearchPlaceholder,
                    prefixIcon: Icons.search_rounded,
                    textInputAction: TextInputAction.search,
                    suffixIcon: state.query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _queryController.clear();
                              ref
                                  .read(searchControllerProvider.notifier)
                                  .setQuery('');
                            },
                            icon: const Icon(Icons.clear_rounded),
                          )
                        : null,
                    onChanged: (val) =>
                        ref.read(searchControllerProvider.notifier).setQuery(
                          val,
                        ),
                  ),
                  SizedBox(height: spacing.sm),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: AppButton.secondary(
                          label: l10n.filtersAction,
                          icon: Icons.tune_rounded,
                          onPressed: () => _showFilterSheet(state),
                        ),
                      ),
                      SizedBox(width: spacing.sm),
                      Expanded(
                        child: AppButton.secondary(
                          label: _sortLabel(state.sort, l10n),
                          icon: Icons.swap_vert_rounded,
                          onPressed: () => _showSortSheet(state.sort),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Category chips
            SizedBox(
              height: sizes.minTapTarget,
              child: ListView.separated(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: spacing.lg,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: categories.length + 1,
                separatorBuilder: (_, _) => SizedBox(width: spacing.sm),
                itemBuilder: (context, index) {
                  final isAll = index == 0;
                  final cat = isAll ? null : categories[index - 1];
                  final isSelected = isAll
                      ? (state.category == null || state.category!.isEmpty)
                      : state.category == cat!.id;
                  final label = isAll
                      ? l10n.allCategoriesChip
                      : (locale.languageCode == 'ur'
                            ? cat!.nameUr
                            : cat!.nameEn);

                  return ChoiceChip(
                    label: Text(
                      label,
                      style: textStyles.labelMedium?.copyWith(
                        color: isSelected
                            ? colors.chipSelectedFg
                            : colors.textPrimary,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: colors.chipSelectedBg,
                    backgroundColor: colors.surfaceSubtle,
                    shape: StadiumBorder(
                      side: isSelected
                          ? BorderSide(
                              color: colors.chipSelectedBg,
                              width: sizes.borderWidth,
                            )
                          : BorderSide.none,
                    ),
                    showCheckmark: false,
                    onSelected: (_) {
                      ref
                          .read(searchControllerProvider.notifier)
                          .setCategory(isAll ? null : cat!.id);
                    },
                  );
                },
              ),
            ),

            if (state.sort.isClientSide)
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  spacing.lg,
                  spacing.sm,
                  spacing.lg,
                  spacing.zero,
                ),
                child: InlineAlertBanner(
                  message: l10n.sortedWithinLoadedNote,
                  tone: InlineAlertTone.info,
                ),
              ),

            SizedBox(height: spacing.sm),

            // Results list
            Expanded(
              child: state.isLoading
                  ? SingleChildScrollView(
                      padding: EdgeInsetsDirectional.all(spacing.lg),
                      child: const SkeletonLoader(itemCount: 3),
                    )
                  : state.hasError
                  ? ErrorState(
                      message: l10n.errorLoadMachines,
                      onRetry: () => ref
                          .read(searchControllerProvider.notifier)
                          .fetchFirstPage(),
                    )
                  : displayItems.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off_rounded,
                      title: l10n.searchEmptyTitle,
                      message: l10n.searchEmptyMessage,
                      actionLabel: l10n.resetFiltersAction,
                      onAction: () {
                        _queryController.clear();
                        ref.read(searchControllerProvider.notifier).resetAll();
                      },
                    )
                  : RefreshIndicator(
                      color: colors.primary,
                      onRefresh: () => ref
                          .read(searchControllerProvider.notifier)
                          .fetchFirstPage(logAnalytics: false),
                      child: ListView.separated(
                        controller: _scrollController,
                        padding: EdgeInsetsDirectional.all(spacing.lg),
                        itemCount:
                            displayItems.length +
                            (state.paged.hasMore ? 1 : 0),
                        separatorBuilder: (_, _) =>
                            SizedBox(height: spacing.md),
                        itemBuilder: (context, index) {
                          if (index >= displayItems.length) {
                            return AppButton.secondary(
                              label: l10n.loadMoreAction,
                              isLoading: state.isLoadingMore,
                              onPressed: () => ref
                                  .read(searchControllerProvider.notifier)
                                  .loadMore(),
                            );
                          }
                          final eq = displayItems[index];
                          final owner = state.ownerCache[eq.ownerId];
                          return EquipmentListingCard(
                            equipment: eq,
                            categories: categories,
                            distanceKm: state.sort == SearchSortOption.distance
                                ? state.distanceFor(eq)
                                : null,
                            ownerRatingLabel:
                                state.sort == SearchSortOption.rating &&
                                    owner != null
                                ? owner.formatRating(newLabel: l10n.ratingNew)
                                : null,
                            onTap: () => context.push('/equipment/${eq.id}'),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
          ),
        ],
      ),
    );
  }
}
