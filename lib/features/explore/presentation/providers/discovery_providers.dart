import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vibora/app/config/app_env.dart';
import 'package:vibora/core/demo/demo_fixtures.dart';
import 'package:vibora/core/network/supabase_bootstrap.dart';
import 'package:vibora/features/cafes/data/repositories/demo_cafe_repository.dart';
import 'package:vibora/features/cafes/data/repositories/supabase_cafe_repository.dart';
import 'package:vibora/features/cafes/domain/entities/cafe_preview.dart';
import 'package:vibora/features/cafes/domain/repositories/cafe_repository.dart';
import 'package:vibora/features/explore/data/repositories/demo_collection_repository.dart';
import 'package:vibora/features/explore/data/repositories/demo_station_repository.dart';
import 'package:vibora/features/explore/data/repositories/supabase_collection_repository.dart';
import 'package:vibora/features/explore/data/repositories/supabase_station_repository.dart';
import 'package:vibora/features/explore/domain/entities/discovery_collection.dart';
import 'package:vibora/features/explore/domain/entities/station.dart';
import 'package:vibora/features/explore/domain/repositories/collection_repository.dart';
import 'package:vibora/features/explore/domain/repositories/station_repository.dart';
import 'package:vibora/features/explore/domain/services/search_intent_parser.dart';
import 'package:vibora/features/moods/domain/entities/mood.dart';

/// Indicates whether station & collection discovery is powered by live
/// Supabase data or unconfigured demo fixtures.
enum DiscoveryDataSourceMode {
  liveSupabase('Live Supabase'),
  demoFixtures('Demo Fixtures');

  const DiscoveryDataSourceMode(this.label);

  final String label;
}

/// Compile-time application environment provider (overridable in tests).
final appEnvProvider = Provider<AppEnv>((ref) => AppEnv.fromEnvironment());

/// Explicit data-source mode for stations and collections.
///
/// Demo fallback is permitted ONLY when Supabase is not configured.
final discoveryDataSourceModeProvider = Provider<DiscoveryDataSourceMode>((
  ref,
) {
  final env = ref.watch(appEnvProvider);
  return env.isSupabaseConfigured
      ? DiscoveryDataSourceMode.liveSupabase
      : DiscoveryDataSourceMode.demoFixtures;
});

/// Station repository switched strictly by [discoveryDataSourceModeProvider].
final stationRepositoryProvider = Provider<StationRepository>((ref) {
  final mode = ref.watch(discoveryDataSourceModeProvider);
  if (mode == DiscoveryDataSourceMode.liveSupabase) {
    final client = ref.watch(supabaseClientProvider);
    return SupabaseStationRepository(client: client);
  }
  return const DemoStationRepository();
});

/// Collection repository switched strictly by [discoveryDataSourceModeProvider].
final collectionRepositoryProvider = Provider<CollectionRepository>((ref) {
  final mode = ref.watch(discoveryDataSourceModeProvider);
  if (mode == DiscoveryDataSourceMode.liveSupabase) {
    final client = ref.watch(supabaseClientProvider);
    return SupabaseCollectionRepository(client: client);
  }
  return const DemoCollectionRepository();
});

/// Cafe repository switched strictly by [discoveryDataSourceModeProvider].
///
/// Demo fallback is permitted ONLY when Supabase is not configured.
final cafeRepositoryProvider = Provider<CafeRepository>((ref) {
  final mode = ref.watch(discoveryDataSourceModeProvider);
  if (mode == DiscoveryDataSourceMode.liveSupabase) {
    final client = ref.watch(supabaseClientProvider);
    return SupabaseCafeRepository(client: client);
  }
  return const DemoCafeRepository();
});

/// Immutable multi-facet filter state for Explore discovery.
class ExploreFilterState {
  const ExploreFilterState({
    this.stationSlug,
    this.moodSlug,
    this.collectionSlug,
    this.corridor,
    this.budgetBracket,
    this.cafeType,
    this.foodCategory,
    this.facilities = const <CafeFacility>{},
    this.onlyOpenNow = false,
    this.minVerifiedRating,
    this.distanceRadiusKm,
    this.query = '',
    this.isSimulatingLoading = false,
  });

  final String? stationSlug;
  final String? moodSlug;
  final String? collectionSlug;
  final RailwayCorridor? corridor;
  final BudgetBracket? budgetBracket;
  final CafeType? cafeType;
  final FoodDrinkCategory? foodCategory;
  final Set<CafeFacility> facilities;
  final bool onlyOpenNow;
  final double? minVerifiedRating;
  final int? distanceRadiusKm;
  final String query;
  final bool isSimulatingLoading;

  bool get hasActiveFilters =>
      stationSlug != null ||
      moodSlug != null ||
      collectionSlug != null ||
      corridor != null ||
      budgetBracket != null ||
      cafeType != null ||
      foodCategory != null ||
      facilities.isNotEmpty ||
      onlyOpenNow ||
      minVerifiedRating != null ||
      distanceRadiusKm != null ||
      query.trim().isNotEmpty;

  ExploreFilterState copyWith({
    String? stationSlug,
    bool clearStation = false,
    String? moodSlug,
    bool clearMood = false,
    String? collectionSlug,
    bool clearCollection = false,
    RailwayCorridor? corridor,
    bool clearCorridor = false,
    BudgetBracket? budgetBracket,
    bool clearBudget = false,
    CafeType? cafeType,
    bool clearCafeType = false,
    FoodDrinkCategory? foodCategory,
    bool clearFoodCategory = false,
    Set<CafeFacility>? facilities,
    bool? onlyOpenNow,
    double? minVerifiedRating,
    bool clearMinRating = false,
    int? distanceRadiusKm,
    bool clearDistanceRadius = false,
    String? query,
    bool? isSimulatingLoading,
  }) {
    return ExploreFilterState(
      stationSlug: clearStation ? null : (stationSlug ?? this.stationSlug),
      moodSlug: clearMood ? null : (moodSlug ?? this.moodSlug),
      collectionSlug: clearCollection
          ? null
          : (collectionSlug ?? this.collectionSlug),
      corridor: clearCorridor ? null : (corridor ?? this.corridor),
      budgetBracket: clearBudget ? null : (budgetBracket ?? this.budgetBracket),
      cafeType: clearCafeType ? null : (cafeType ?? this.cafeType),
      foodCategory: clearFoodCategory
          ? null
          : (foodCategory ?? this.foodCategory),
      facilities: facilities ?? this.facilities,
      onlyOpenNow: onlyOpenNow ?? this.onlyOpenNow,
      minVerifiedRating: clearMinRating
          ? null
          : (minVerifiedRating ?? this.minVerifiedRating),
      distanceRadiusKm: clearDistanceRadius
          ? null
          : (distanceRadiusKm ?? this.distanceRadiusKm),
      query: query ?? this.query,
      isSimulatingLoading: isSimulatingLoading ?? this.isSimulatingLoading,
    );
  }
}

/// Manages interactive filtering for Explore without any fake backend calls.
class ExploreFilterNotifier extends Notifier<ExploreFilterState> {
  @override
  ExploreFilterState build() => const ExploreFilterState();

  void selectStation(String? slug) {
    if (slug == null || state.stationSlug == slug) {
      state = state.copyWith(clearStation: true);
    } else {
      state = state.copyWith(stationSlug: slug);
    }
  }

  void selectMood(String? slug) {
    if (slug == null || state.moodSlug == slug) {
      state = state.copyWith(clearMood: true);
    } else {
      state = state.copyWith(moodSlug: slug);
    }
  }

  void selectCollection(String? slug) {
    if (slug == null || state.collectionSlug == slug) {
      state = state.copyWith(clearCollection: true);
    } else {
      state = state.copyWith(collectionSlug: slug);
    }
  }

  void selectCorridor(RailwayCorridor? corridor) {
    if (corridor == null || state.corridor == corridor) {
      state = state.copyWith(clearCorridor: true);
    } else {
      state = state.copyWith(corridor: corridor);
    }
  }

  void selectBudget(BudgetBracket? budget) {
    if (budget == null || state.budgetBracket == budget) {
      state = state.copyWith(clearBudget: true);
    } else {
      state = state.copyWith(budgetBracket: budget);
    }
  }

  void selectCafeType(CafeType? type) {
    if (type == null || state.cafeType == type) {
      state = state.copyWith(clearCafeType: true);
    } else {
      state = state.copyWith(cafeType: type);
    }
  }

  void selectFoodCategory(FoodDrinkCategory? food) {
    if (food == null || state.foodCategory == food) {
      state = state.copyWith(clearFoodCategory: true);
    } else {
      state = state.copyWith(foodCategory: food);
    }
  }

  void selectMinRating(double? rating) {
    if (rating == null || state.minVerifiedRating == rating) {
      state = state.copyWith(clearMinRating: true);
    } else {
      state = state.copyWith(minVerifiedRating: rating);
    }
  }

  void selectDistanceRadius(int? radiusKm) {
    if (radiusKm == null || state.distanceRadiusKm == radiusKm) {
      state = state.copyWith(clearDistanceRadius: true);
    } else {
      state = state.copyWith(distanceRadiusKm: radiusKm);
    }
  }

  void toggleOpenNow() {
    state = state.copyWith(onlyOpenNow: !state.onlyOpenNow);
  }

  void toggleFacility(CafeFacility facility) {
    final next = Set<CafeFacility>.from(state.facilities);
    if (next.contains(facility)) {
      next.remove(facility);
    } else {
      next.add(facility);
    }
    state = state.copyWith(facilities: next);
  }

  void setQuery(String query) {
    state = state.copyWith(query: query);
  }

  void applyPreset({
    String? stationSlug,
    String? moodSlug,
    String? collectionSlug,
    BudgetBracket? budgetBracket,
    FoodDrinkCategory? foodCategory,
    Set<CafeFacility>? facilities,
    String? query,
  }) {
    state = ExploreFilterState(
      stationSlug: stationSlug,
      moodSlug: moodSlug,
      collectionSlug: collectionSlug,
      budgetBracket: budgetBracket,
      foodCategory: foodCategory,
      facilities: facilities ?? const <CafeFacility>{},
      query: query ?? '',
    );
  }

  void setSimulatingLoading(bool value) {
    state = state.copyWith(isSimulatingLoading: value);
  }

  void clearAll() {
    state = const ExploreFilterState();
  }
}

final exploreFilterProvider =
    NotifierProvider<ExploreFilterNotifier, ExploreFilterState>(
      ExploreFilterNotifier.new,
    );

/// Selected active station on Home's location selector (`null` = All Mumbai).
class ActiveStationNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? slug) => state = slug;
}

final activeHomeStationProvider =
    NotifierProvider<ActiveStationNotifier, String?>(ActiveStationNotifier.new);

/// Tracks recently explored cafes and stations locally during the session.
class RecentlyExploredNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => const <String>[];

  void recordCafe(String cafeId) {
    state = <String>[
      cafeId,
      ...state.where((id) => id != cafeId),
    ].take(6).toList(growable: false);
  }
}

final recentlyExploredCafeIdsProvider =
    NotifierProvider<RecentlyExploredNotifier, List<String>>(
      RecentlyExploredNotifier.new,
    );

/// Scalable Mumbai suburban railway station list (Western, Central, Harbour,
/// and Trans-Harbour) loaded from Supabase or demo fixtures.
final stationsProvider = FutureProvider<List<Station>>((ref) {
  return ref.watch(stationRepositoryProvider).fetchStations();
}, retry: (retryCount, error) => null);

/// Single Mumbai station and its neighbourhood editorial dossier by slug.
final stationDetailProvider = FutureProvider.family<Station?, String>((
  ref,
  slug,
) {
  return ref.watch(stationRepositoryProvider).fetchStationBySlug(slug);
}, retry: (retryCount, error) => null);

/// All 20 prioritized cafe discovery collections loaded from Supabase or demo.
final discoveryCollectionsProvider = FutureProvider<List<DiscoveryCollection>>((
  ref,
) {
  return ref.watch(collectionRepositoryProvider).fetchCollections();
}, retry: (retryCount, error) => null);

/// All 8 mood categories.
final moodsProvider = Provider<List<Mood>>((ref) => DemoFixtures.moods);

/// Published cafes loaded from live Supabase or isolated demo previews.
final cafesProvider = FutureProvider<List<CafePreview>>((ref) {
  return ref.watch(cafeRepositoryProvider).fetchCafes();
}, retry: (retryCount, error) => null);

/// Published cafes linked to a specific Mumbai station (supports multi-station).
final stationCafesProvider = FutureProvider.family<List<CafePreview>, String>((
  ref,
  stationSlug,
) {
  return ref.watch(cafeRepositoryProvider).fetchCafes(stationSlug: stationSlug);
}, retry: (retryCount, error) => null);

/// Published cafes linked to a curated discovery collection.
final collectionCafesProvider =
    FutureProvider.family<List<CafePreview>, String>((ref, collectionSlug) {
      return ref
          .watch(cafeRepositoryProvider)
          .fetchCafes(collectionSlug: collectionSlug);
    }, retry: (retryCount, error) => null);

/// Single cafe venue detail (including menus, approved photos, attributions,
/// and published VIBORA reviews) loaded by UUID or slug.
final cafeDetailProvider = FutureProvider.family<CafePreview?, String>((
  ref,
  idOrSlug,
) {
  return ref.watch(cafeRepositoryProvider).fetchCafeById(idOrSlug);
}, retry: (retryCount, error) => null);

/// Filtered async list of live cafes (or isolated demo previews when
/// unconfigured), preserving loading and retryable error states cleanly.
final filteredCafesProvider = Provider<AsyncValue<List<CafePreview>>>((ref) {
  final filter = ref.watch(exploreFilterProvider);
  final cafesAsync = ref.watch(cafesProvider);
  final loadedStations = ref.watch(stationsProvider).asData?.value;
  final loadedCollections = ref
      .watch(discoveryCollectionsProvider)
      .asData
      ?.value;
  final query = filter.query.trim().toLowerCase();

  Station? findStationBySlug(String slug) {
    if (loadedStations == null) {
      return null;
    }
    for (final station in loadedStations) {
      if (station.slug == slug) {
        return station;
      }
    }
    return null;
  }

  DiscoveryCollection? findCollectionBySlug(String slug) {
    if (loadedCollections == null) {
      return null;
    }
    for (final col in loadedCollections) {
      if (col.slug == slug) {
        return col;
      }
    }
    return null;
  }

  bool matchesCorridor(CafePreview cafe, RailwayCorridor corridor) {
    final primary = findStationBySlug(cafe.stationSlug);
    if (primary != null && primary.corridors.contains(corridor)) {
      return true;
    }
    for (final link in cafe.stationLinks) {
      final linkedStation = findStationBySlug(link.stationSlug);
      if (linkedStation != null && linkedStation.corridors.contains(corridor)) {
        return true;
      }
    }
    return false;
  }

  return cafesAsync.whenData((catalogue) {
    return catalogue
        .where((cafe) {
          if (filter.stationSlug != null &&
              !cafe.matchesStationSlug(filter.stationSlug!)) {
            return false;
          }
          if (filter.corridor != null &&
              !matchesCorridor(cafe, filter.corridor!)) {
            return false;
          }
          if (filter.moodSlug != null &&
              !cafe.moodSlugs.contains(filter.moodSlug)) {
            return false;
          }
          if (filter.collectionSlug != null &&
              !cafe.collectionSlugs.contains(filter.collectionSlug)) {
            return false;
          }
          if (filter.budgetBracket != null &&
              cafe.budgetBracket != filter.budgetBracket) {
            return false;
          }
          if (filter.cafeType != null && cafe.cafeType != filter.cafeType) {
            return false;
          }
          if (filter.foodCategory != null &&
              !cafe.foodCategories.contains(filter.foodCategory)) {
            return false;
          }
          if (filter.facilities.isNotEmpty &&
              !filter.facilities.every(cafe.facilities.contains)) {
            return false;
          }
          // Real open-now and verified rating filters never pass unverified items.
          if (filter.onlyOpenNow && cafe.openingHours == null) {
            return false;
          }
          if (filter.minVerifiedRating != null &&
              (cafe.verifiedRating == null ||
                  cafe.verifiedRating! < filter.minVerifiedRating!)) {
            return false;
          }
          if (query.isNotEmpty) {
            final moodMatch = cafe.moodSlugs.any((slug) {
              final mood = DemoFixtures.moodBySlug(slug);
              return slug.contains(query) ||
                  (mood?.name.toLowerCase().contains(query) ?? false);
            });
            final collectionMatch = cafe.collectionSlugs.any((slug) {
              final col = findCollectionBySlug(slug);
              return slug.contains(query) ||
                  (col?.name.toLowerCase().contains(query) ?? false);
            });
            final stationMatch =
                cafe.stationName.toLowerCase().contains(query) ||
                cafe.stationLinks.any(
                  (link) => link.stationName.toLowerCase().contains(query),
                );
            final textMatch =
                cafe.name.toLowerCase().contains(query) ||
                stationMatch ||
                cafe.editorialSummary.toLowerCase().contains(query) ||
                moodMatch ||
                collectionMatch;
            if (!textMatch) {
              return false;
            }
          }
          return true;
        })
        .toList(growable: false);
  });
});

/// Search screen state including live query and recent searches.
class SearchState {
  const SearchState({
    this.query = '',
    this.recentSearches = const <String>[
      'Bandra',
      'Hidden Gems',
      'Lower Parel',
      'Find me a cute cafe near Bandra under ₹500 for a first date',
    ],
  });

  final String query;
  final List<String> recentSearches;

  SearchState copyWith({String? query, List<String>? recentSearches}) {
    return SearchState(
      query: query ?? this.query,
      recentSearches: recentSearches ?? this.recentSearches,
    );
  }
}

class SearchNotifier extends Notifier<SearchState> {
  @override
  SearchState build() => const SearchState();

  void updateQuery(String value) {
    state = state.copyWith(query: value);
  }

  void submitQuery(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final updated = <String>[
      trimmed,
      ...state.recentSearches.where(
        (item) => item.toLowerCase() != trimmed.toLowerCase(),
      ),
    ];
    state = state.copyWith(
      query: trimmed,
      recentSearches: updated.take(6).toList(growable: false),
    );
  }

  void removeRecent(String term) {
    state = state.copyWith(
      recentSearches: state.recentSearches
          .where((item) => item != term)
          .toList(growable: false),
    );
  }

  void clearRecent() {
    state = state.copyWith(recentSearches: const <String>[]);
  }
}

final searchProvider = NotifierProvider<SearchNotifier, SearchState>(
  SearchNotifier.new,
);

/// Deterministic natural-language query interpretation for [SearchScreen].
final parsedSearchIntentProvider = Provider<ParsedSearchIntent>((ref) {
  final query = ref.watch(searchProvider).query;
  final stations =
      ref.watch(stationsProvider).asData?.value ?? const <Station>[];
  return SearchIntentParser.parse(query, stations: stations);
});
