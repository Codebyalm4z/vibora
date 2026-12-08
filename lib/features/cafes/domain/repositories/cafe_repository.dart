import 'package:vibora/features/cafes/domain/entities/cafe_preview.dart';

/// Sort options for live location-based nearby discovery.
enum NearbySortOrder {
  distance('Distance'),
  rating('Rating'),
  relevance('Relevance');

  const NearbySortOrder(this.label);

  final String label;
}

/// View mode for nearby cafe results.
enum NearbyViewMode {
  list('List'),
  map('Map');

  const NearbyViewMode(this.label);

  final String label;
}

/// Query passed to a live nearby cafe provider.
class NearbySearchQuery {
  const NearbySearchQuery({
    required this.latitude,
    required this.longitude,
    required this.radiusKm,
    this.sortOrder = NearbySortOrder.distance,
    this.searchKeyword = '',
    this.foodTag,
    this.stationSlugFilter,
    this.collectionSlugFilter,
    this.budgetFilter,
  });

  final double latitude;
  final double longitude;
  final int radiusKm;
  final NearbySortOrder sortOrder;
  final String searchKeyword;
  final String? foodTag;
  final String? stationSlugFilter;
  final String? collectionSlugFilter;
  final BudgetBracket? budgetFilter;
}

/// Status of the nearby verified cafe provider.
enum NearbySearchStatus { unconnectedProvider, ready, error }

/// Item returned by a verified nearby cafe provider with real distance.
class NearbyCafeMatch {
  const NearbyCafeMatch({
    required this.cafe,
    required this.distanceKm,
    this.isOpenNow,
  });

  final CafePreview cafe;
  final double distanceKm;
  final bool? isOpenNow;
}

/// Result returned by [CafeRepository.findNearby].
class NearbySearchResult {
  const NearbySearchResult({
    required this.status,
    this.matches = const <NearbyCafeMatch>[],
    this.providerMessage,
  });

  final NearbySearchStatus status;
  final List<NearbyCafeMatch> matches;
  final String? providerMessage;
}

/// Repository contract separating UI discovery from live Supabase /
/// PostGIS integrations and isolated demo previews.
abstract interface class CafeRepository {
  /// Fetches active, published cafes (or isolated demo previews when
  /// unconfigured), optionally scoped by [stationSlug] or [collectionSlug].
  Future<List<CafePreview>> fetchCafes({
    String? stationSlug,
    String? collectionSlug,
    int limit = 50,
    int offset = 0,
  });

  /// Fetches full venue details for [idOrSlug] including approved photos,
  /// active menus & items, facilities, attributions, and published reviews.
  Future<CafePreview?> fetchCafeById(String idOrSlug);

  /// Queries real cafes near a user's current position via `find_nearby_cafes`.
  ///
  /// Implementations must never fabricate fake nearby matches or distances.
  Future<NearbySearchResult> findNearby(NearbySearchQuery query);
}
