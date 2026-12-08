import 'package:vibora/core/demo/demo_fixtures.dart';
import 'package:vibora/features/cafes/domain/entities/cafe_preview.dart';
import 'package:vibora/features/cafes/domain/repositories/cafe_repository.dart';

/// Demo-only [CafeRepository] used exclusively when Supabase is not configured.
///
/// Serves isolated demo previews and explicitly signals that verified nearby
/// coordinates are unavailable rather than fabricating distances.
class DemoCafeRepository implements CafeRepository {
  const DemoCafeRepository();

  @override
  Future<List<CafePreview>> fetchCafes({
    String? stationSlug,
    String? collectionSlug,
    int limit = 50,
    int offset = 0,
  }) async {
    Iterable<CafePreview> items = DemoFixtures.demoCafes;
    if (stationSlug != null) {
      items = items.where((cafe) => cafe.matchesStationSlug(stationSlug));
    }
    if (collectionSlug != null) {
      items = items.where(
        (cafe) => cafe.collectionSlugs.contains(collectionSlug),
      );
    }
    final list = items.skip(offset).take(limit).toList(growable: false);
    return List<CafePreview>.unmodifiable(list);
  }

  @override
  Future<CafePreview?> fetchCafeById(String idOrSlug) async {
    return DemoFixtures.cafeById(idOrSlug);
  }

  @override
  Future<NearbySearchResult> findNearby(NearbySearchQuery query) async {
    return NearbySearchResult(
      status: NearbySearchStatus.unconnectedProvider,
      providerMessage:
          'Verified live cafe coordinates and opening hours are not connected '
          'yet. Your device position (${query.latitude.toStringAsFixed(3)}, '
          '${query.longitude.toStringAsFixed(3)}) and ${query.radiusKm} km '
          'radius are ready when Supabase is configured.',
    );
  }
}
