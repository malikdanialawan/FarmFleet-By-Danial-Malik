import 'package:farmfleet/core/config/cities.dart';
import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/services/location_service.dart';
import 'package:farmfleet/core/utils/haversine.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/listings/data/equipment_repository.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/settings/domain/config_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final categoriesConfigFutureProvider = FutureProvider<CategoriesConfig>((ref) {
  return ref.watch(configRepositoryProvider).getCategoriesConfig();
});

final seasonsConfigFutureProvider = FutureProvider<SeasonsConfig>((ref) {
  return ref.watch(configRepositoryProvider).getSeasonsConfig();
});

enum SearchSortOption {
  newest,
  priceAsc,
  priceDesc,
  distance,
  rating;

  bool get isClientSide =>
      this == SearchSortOption.distance || this == SearchSortOption.rating;
}

@immutable
class SearchState {
  const SearchState({
    this.query = '',
    this.category,
    this.city,
    this.minPrice,
    this.maxPrice,
    this.availableOnly = false,
    this.sort = SearchSortOption.newest,
    this.paged = const Paged<Equipment>.empty(),
    this.isLoading = true,
    this.isLoadingMore = false,
    this.hasError = false,
    this.userLat,
    this.userLng,
    this.ownerCache = const <String, AppUser>{},
  });

  final String query;
  final String? category;
  final String? city;
  final int? minPrice;
  final int? maxPrice;
  final bool availableOnly;
  final SearchSortOption sort;
  final Paged<Equipment> paged;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasError;
  final double? userLat;
  final double? userLng;
  final Map<String, AppUser> ownerCache;

  bool get hasActiveFilters =>
      query.trim().isNotEmpty ||
      (category != null && category!.isNotEmpty) ||
      (city != null && city!.isNotEmpty) ||
      minPrice != null ||
      maxPrice != null ||
      availableOnly ||
      sort != SearchSortOption.newest;

  double? distanceFor(Equipment item) {
    if (userLat == null || userLng == null) return null;
    if (item.lat == 0.0 && item.lng == 0.0) return null;
    return Haversine.distanceKm(
      lat1: userLat!,
      lng1: userLng!,
      lat2: item.lat,
      lng2: item.lng,
    );
  }

  List<Equipment> get displayItems {
    var list = List<Equipment>.from(paged.items);
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list
          .where(
            (item) =>
                item.title.toLowerCase().contains(q) ||
                item.description.toLowerCase().contains(q) ||
                item.city.toLowerCase().contains(q) ||
                item.category.toLowerCase().contains(q),
          )
          .toList();
    }

    if (sort == SearchSortOption.distance &&
        userLat != null &&
        userLng != null) {
      list.sort((a, b) {
        final da = distanceFor(a) ?? double.infinity;
        final db = distanceFor(b) ?? double.infinity;
        return da.compareTo(db);
      });
    } else if (sort == SearchSortOption.rating) {
      list.sort((a, b) {
        final ra = ownerCache[a.ownerId]?.averageRating ?? 0.0;
        final rb = ownerCache[b.ownerId]?.averageRating ?? 0.0;
        final cmp = rb.compareTo(ra);
        if (cmp != 0) return cmp;
        final ca = ownerCache[a.ownerId]?.completedRentals ?? 0;
        final cb = ownerCache[b.ownerId]?.completedRentals ?? 0;
        return cb.compareTo(ca);
      });
    }

    return list;
  }

  SearchState copyWith({
    String? query,
    String? category,
    bool clearCategory = false,
    String? city,
    bool clearCity = false,
    int? minPrice,
    bool clearMinPrice = false,
    int? maxPrice,
    bool clearMaxPrice = false,
    bool? availableOnly,
    SearchSortOption? sort,
    Paged<Equipment>? paged,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasError,
    double? userLat,
    double? userLng,
    Map<String, AppUser>? ownerCache,
  }) {
    return SearchState(
      query: query ?? this.query,
      category: clearCategory ? null : (category ?? this.category),
      city: clearCity ? null : (city ?? this.city),
      minPrice: clearMinPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      availableOnly: availableOnly ?? this.availableOnly,
      sort: sort ?? this.sort,
      paged: paged ?? this.paged,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasError: hasError ?? this.hasError,
      userLat: userLat ?? this.userLat,
      userLng: userLng ?? this.userLng,
      ownerCache: ownerCache ?? this.ownerCache,
    );
  }
}

final searchControllerProvider =
    NotifierProvider<SearchController, SearchState>(SearchController.new);

class SearchController extends Notifier<SearchState> {
  int _requestToken = 0;

  @override
  SearchState build() {
    Future<void>.microtask(() => fetchFirstPage(logAnalytics: false));
    return const SearchState();
  }

  EquipmentSort _serverSort(SearchSortOption sort) {
    return switch (sort) {
      SearchSortOption.priceAsc => EquipmentSort.priceLowToHigh,
      SearchSortOption.priceDesc => EquipmentSort.priceHighToLow,
      _ => EquipmentSort.featuredNewest,
    };
  }

  Future<void> _ensureCoordinates() async {
    if (state.userLat != null && state.userLng != null) return;
    final userCityName = ref.read(currentUserDocProvider).value?.city ?? '';
    final fallbackCity =
        findSupportedCity(userCityName) ?? supportedCities.first;
    final loc = await ref
        .read(locationServiceProvider)
        .resolveCoordinates(fallbackCity: fallbackCity);
    state = state.copyWith(userLat: loc.lat, userLng: loc.lng);
  }

  Future<void> _hydrateOwnersForRating(Iterable<Equipment> items) async {
    final missingIds = items
        .map((e) => e.ownerId)
        .where((id) => id.isNotEmpty && !state.ownerCache.containsKey(id))
        .toSet();
    if (missingIds.isEmpty) return;

    final authRepo = ref.read(authRepositoryProvider);
    final updatedCache = Map<String, AppUser>.from(state.ownerCache);
    for (final ownerId in missingIds) {
      try {
        final owner = await authRepo.getUserById(ownerId);
        if (owner != null) {
          updatedCache[ownerId] = owner;
        }
      } catch (_) {
        // Ignore individual owner fetch errors.
      }
    }
    state = state.copyWith(ownerCache: updatedCache);
  }

  Future<void> _logSearchAnalytics() async {
    try {
      await ref.read(firebaseAnalyticsProvider).logEvent(
        name: 'search_performed',
        parameters: <String, Object>{
          'category': state.category ?? 'all',
          'city': state.city ?? 'all',
          'sort': state.sort.name,
          'available_only': state.availableOnly ? 1 : 0,
          'has_price_filter':
              (state.minPrice != null || state.maxPrice != null) ? 1 : 0,
        },
      );
    } catch (_) {
      // Never block UI on analytics failure.
    }
  }

  Future<void> fetchFirstPage({bool logAnalytics = true}) async {
    final token = ++_requestToken;
    state = state.copyWith(
      isLoading: true,
      hasError: false,
      isLoadingMore: false,
    );
    try {
      if (state.sort == SearchSortOption.distance) {
        await _ensureCoordinates();
      }
      final page = await ref.read(equipmentRepositoryProvider).browse(
        category: state.category,
        city: state.city,
        minPrice: state.minPrice,
        maxPrice: state.maxPrice,
        availableOnly: state.availableOnly,
        sort: _serverSort(state.sort),
      );
      if (token != _requestToken) return;
      state = state.copyWith(
        paged: page,
        isLoading: false,
        hasError: false,
      );
      if (state.sort == SearchSortOption.rating) {
        await _hydrateOwnersForRating(page.items);
      }
      if (logAnalytics) {
        await _logSearchAnalytics();
      }
    } catch (_) {
      if (token != _requestToken) return;
      state = state.copyWith(
        isLoading: false,
        hasError: true,
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.paged.hasMore) return;
    final token = _requestToken;
    state = state.copyWith(isLoadingMore: true);
    try {
      final next = await ref.read(equipmentRepositoryProvider).browse(
        category: state.category,
        city: state.city,
        minPrice: state.minPrice,
        maxPrice: state.maxPrice,
        availableOnly: state.availableOnly,
        sort: _serverSort(state.sort),
        previousPage: state.paged,
      );
      if (token != _requestToken) return;
      state = state.copyWith(
        paged: next,
        isLoadingMore: false,
      );
      if (state.sort == SearchSortOption.rating) {
        await _hydrateOwnersForRating(next.lastPageItems);
      }
    } catch (_) {
      if (token != _requestToken) return;
      state = state.copyWith(isLoadingMore: false);
    }
  }

  void setQuery(String query) {
    state = state.copyWith(query: query);
    if (query.trim().isNotEmpty) {
      _logSearchAnalytics();
    }
  }

  Future<void> setCategory(String? category) async {
    if (category == null || category.isEmpty) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(category: category);
    }
    await fetchFirstPage();
  }

  Future<void> setSort(SearchSortOption sort) async {
    final prevServer = _serverSort(state.sort);
    final nextServer = _serverSort(sort);
    state = state.copyWith(sort: sort);
    if (sort == SearchSortOption.distance) {
      await _ensureCoordinates();
    } else if (sort == SearchSortOption.rating) {
      await _hydrateOwnersForRating(state.paged.items);
    }
    if (prevServer != nextServer) {
      await fetchFirstPage();
    } else {
      await _logSearchAnalytics();
    }
  }

  Future<void> applyFilters({
    String? city,
    int? minPrice,
    int? maxPrice,
    required bool availableOnly,
  }) async {
    state = state.copyWith(
      city: city,
      clearCity: city == null || city.trim().isEmpty,
      minPrice: minPrice,
      clearMinPrice: minPrice == null,
      maxPrice: maxPrice,
      clearMaxPrice: maxPrice == null,
      availableOnly: availableOnly,
    );
    await fetchFirstPage();
  }

  Future<void> applyQuickJump({
    String? category,
    String? query,
    String? city,
    int? minPrice,
    int? maxPrice,
    bool clearCity = false,
  }) async {
    state = state.copyWith(
      category: category,
      clearCategory: category == null || category.isEmpty,
      query: query ?? '',
      city: city,
      clearCity: clearCity || (city == null && false),
      minPrice: minPrice,
      clearMinPrice: minPrice == null,
      maxPrice: maxPrice,
      clearMaxPrice: maxPrice == null,
    );
    await fetchFirstPage();
  }

  Future<void> resetAll() async {
    state = const SearchState();
    await fetchFirstPage();
  }
}
