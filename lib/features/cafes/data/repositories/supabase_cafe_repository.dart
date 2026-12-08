import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:vibora/core/network/supabase_error_mapper.dart';
import 'package:vibora/core/utils/json_parse_utils.dart';
import 'package:vibora/features/cafes/domain/entities/cafe_preview.dart';
import 'package:vibora/features/cafes/domain/repositories/cafe_repository.dart';
import 'package:vibora/features/community/domain/entities/community_models.dart';

/// Remote data source contract for querying live cafe tables, provenance views,
/// community reviews, and `find_nearby_cafes` PostGIS RPC.
abstract interface class CafeRemoteDataSource {
  Future<List<Map<String, dynamic>>> selectPublishedCafes({
    String? stationSlug,
    String? collectionSlug,
    required int limit,
    required int offset,
  });

  Future<Map<String, dynamic>?> selectPublishedCafeByIdOrSlug(String idOrSlug);

  Future<List<Map<String, dynamic>>> selectPublicAttributions(String cafeId);

  Future<List<Map<String, dynamic>>> selectPublishedReviews(String cafeId);

  Future<Map<String, Map<String, dynamic>>> selectPublicProfilesByIds(
    List<String> userIds,
  );

  Future<List<Map<String, dynamic>>> callFindNearbyCafesRpc({
    required double userLat,
    required double userLng,
    required int radiusMeters,
    required int maxResults,
    String? stationSlugFilter,
    String? collectionSlugFilter,
    String? budgetFilter,
  });

  /// Fetches approved cafe photos for the given [cafeIds] subject to RLS.
  Future<List<Map<String, dynamic>>> selectApprovedPhotosByCafeIds(
    List<String> cafeIds,
  );

  /// Resolves a Supabase Storage path into a public image URL if supported.
  String? resolvePublicPhotoUrl(String storagePath);
}

class _SupabaseClientCafeDataSource implements CafeRemoteDataSource {
  const _SupabaseClientCafeDataSource(this._client);

  final SupabaseClient _client;

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  static const String _cafeSummarySelect =
      'id, name, slug, cafe_type, budget_bracket, food_categories, '
      'editorial_summary, description, why_people_love_it, best_suited_for, '
      'things_to_know, verified_address, city, municipality, price_level, '
      'opening_hours_json, vibora_rating_avg, vibora_review_count, '
      'official_website_url, is_published, is_verified, is_featured, '
      'is_active, last_verified_at, '
      'cafe_station_links(is_primary, walking_minutes_verified, '
      'distance_meters_verified, stations(id, name, slug)), '
      'cafe_collection_links(curator_note, display_order, '
      'discovery_collections(slug)), '
      'cafe_facilities(has_wifi, has_charging_points, quiet_seating, '
      'outdoor_seating, work_friendly_seating, pet_friendly, '
      'step_free_access, pet_policy_note, accessibility_note, seating_note), '
      'cafe_photos(id, storage_path, caption, attribution_text, '
      'display_order, is_cover, is_approved)';

  static const String _cafeDetailSelect =
      '$_cafeSummarySelect, '
      'cafe_menus(id, title, currency, source_origin, source_attribution, '
      'is_active, cafe_menu_items(id, name, category, price_inr, '
      'is_signature, dietary_tags, notes, display_order, is_available))';

  Future<Set<String>?> _resolveCafeIdsForStation(String stationSlug) async {
    final rows = await _client
        .from('cafe_station_links')
        .select('cafe_id, stations!inner(slug)')
        .eq('stations.slug', stationSlug);

    final ids = <String>{};
    for (final row in JsonParseUtils.asMapList(rows)) {
      final id = JsonParseUtils.asNullableString(row['cafe_id']);
      if (id != null) {
        ids.add(id);
      }
    }
    return ids;
  }

  Future<Set<String>?> _resolveCafeIdsForCollection(
    String collectionSlug,
  ) async {
    final rows = await _client
        .from('cafe_collection_links')
        .select('cafe_id, discovery_collections!inner(slug)')
        .eq('discovery_collections.slug', collectionSlug);

    final ids = <String>{};
    for (final row in JsonParseUtils.asMapList(rows)) {
      final id = JsonParseUtils.asNullableString(row['cafe_id']);
      if (id != null) {
        ids.add(id);
      }
    }
    return ids;
  }

  @override
  Future<List<Map<String, dynamic>>> selectPublishedCafes({
    String? stationSlug,
    String? collectionSlug,
    required int limit,
    required int offset,
  }) async {
    Set<String>? filteredIds;

    if (stationSlug != null && stationSlug.trim().isNotEmpty) {
      filteredIds = await _resolveCafeIdsForStation(stationSlug.trim());
      if (filteredIds!.isEmpty) {
        return const <Map<String, dynamic>>[];
      }
    }

    if (collectionSlug != null && collectionSlug.trim().isNotEmpty) {
      final collectionIds = await _resolveCafeIdsForCollection(
        collectionSlug.trim(),
      );
      if (collectionIds!.isEmpty) {
        return const <Map<String, dynamic>>[];
      }
      filteredIds = filteredIds == null
          ? collectionIds
          : filteredIds.intersection(collectionIds);
      if (filteredIds.isEmpty) {
        return const <Map<String, dynamic>>[];
      }
    }

    var query = _client
        .from('cafes')
        .select(_cafeSummarySelect)
        .eq('is_published', true)
        .eq('is_active', true);

    if (filteredIds != null) {
      query = query.inFilter('id', filteredIds.toList(growable: false));
    }

    final rows = await query
        .order('is_featured', ascending: false)
        .order('vibora_rating_avg', ascending: false)
        .order('name', ascending: true)
        .range(offset, offset + limit - 1);

    return JsonParseUtils.asMapList(rows);
  }

  @override
  Future<Map<String, dynamic>?> selectPublishedCafeByIdOrSlug(
    String idOrSlug,
  ) async {
    final isUuid = _uuidPattern.hasMatch(idOrSlug);
    final row = await _client
        .from('cafes')
        .select(_cafeDetailSelect)
        .eq(isUuid ? 'id' : 'slug', idOrSlug)
        .eq('is_published', true)
        .eq('is_active', true)
        .maybeSingle();

    return JsonParseUtils.asMap(row);
  }

  @override
  Future<List<Map<String, dynamic>>> selectPublicAttributions(
    String cafeId,
  ) async {
    final rows = await _client
        .from('public_cafe_attributions')
        .select(
          'id, cafe_id, source_type, attribution_required, '
          'attribution_label, last_verified_at',
        )
        .eq('cafe_id', cafeId);

    return JsonParseUtils.asMapList(rows);
  }

  @override
  Future<List<Map<String, dynamic>>> selectPublishedReviews(
    String cafeId,
  ) async {
    final rows = await _client
        .from('cafe_reviews')
        .select(
          'id, cafe_id, user_id, rating, title, body, visit_mood, created_at',
        )
        .eq('cafe_id', cafeId)
        .eq('is_published', true)
        .eq('is_flagged', false)
        .order('created_at', ascending: false)
        .limit(20);

    return JsonParseUtils.asMapList(rows);
  }

  @override
  Future<Map<String, Map<String, dynamic>>> selectPublicProfilesByIds(
    List<String> userIds,
  ) async {
    if (userIds.isEmpty) {
      return const <String, Map<String, dynamic>>{};
    }

    final rows = await _client
        .from('public_profiles')
        .select('id, username, display_name, avatar_storage_path')
        .inFilter('id', userIds);

    final byId = <String, Map<String, dynamic>>{};
    for (final row in JsonParseUtils.asMapList(rows)) {
      final id = JsonParseUtils.asNullableString(row['id']);
      if (id != null) {
        byId[id] = row;
      }
    }
    return byId;
  }

  @override
  Future<List<Map<String, dynamic>>> callFindNearbyCafesRpc({
    required double userLat,
    required double userLng,
    required int radiusMeters,
    required int maxResults,
    String? stationSlugFilter,
    String? collectionSlugFilter,
    String? budgetFilter,
  }) async {
    final result = await _client.rpc<dynamic>(
      'find_nearby_cafes',
      params: <String, dynamic>{
        'user_lat': userLat,
        'user_lng': userLng,
        'radius_meters': radiusMeters,
        'max_results': maxResults,
        'station_slug_filter': stationSlugFilter,
        'collection_slug_filter': collectionSlugFilter,
        'budget_filter': budgetFilter,
      },
    );

    return JsonParseUtils.asMapList(result);
  }

  @override
  Future<List<Map<String, dynamic>>> selectApprovedPhotosByCafeIds(
    List<String> cafeIds,
  ) async {
    if (cafeIds.isEmpty) {
      return const <Map<String, dynamic>>[];
    }

    final rows = await _client
        .from('cafe_photos')
        .select(
          'id, cafe_id, storage_path, caption, attribution_text, '
          'display_order, is_cover, is_approved',
        )
        .inFilter('cafe_id', cafeIds)
        .eq('is_approved', true)
        .order('is_cover', ascending: false)
        .order('display_order', ascending: true);

    return JsonParseUtils.asMapList(rows);
  }

  @override
  String? resolvePublicPhotoUrl(String storagePath) {
    final trimmed = storagePath.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final normalized = trimmed.replaceFirst(RegExp(r'^/+'), '');
    if (normalized.isEmpty) {
      return null;
    }
    return _client.storage.from('cafe-photos').getPublicUrl(normalized);
  }
}

/// Live Supabase implementation of [CafeRepository].
///
/// Queries only `is_published = true` and `is_active = true` cafes, enforces
/// `is_approved = true` on photos, reads attribution exclusively from
/// `public_cafe_attributions` (never accessing private `cafe_sources` or
/// `google_place_id`), and calls `public.find_nearby_cafes` PostGIS RPC.
class SupabaseCafeRepository implements CafeRepository {
  SupabaseCafeRepository({
    SupabaseClient? client,
    CafeRemoteDataSource? remoteDataSource,
  }) : assert(
         client != null || remoteDataSource != null,
         'Either client or remoteDataSource must be provided.',
       ),
       _remoteDataSource =
           remoteDataSource ?? _SupabaseClientCafeDataSource(client!);

  final CafeRemoteDataSource _remoteDataSource;

  @override
  Future<List<CafePreview>> fetchCafes({
    String? stationSlug,
    String? collectionSlug,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final rows = await _remoteDataSource.selectPublishedCafes(
        stationSlug: stationSlug,
        collectionSlug: collectionSlug,
        limit: limit.clamp(1, 100),
        offset: offset < 0 ? 0 : offset,
      );

      final cafes = rows
          .map(
            (row) => CafePreview.fromSupabaseJson(
              row,
              resolvePhotoUrl: _remoteDataSource.resolvePublicPhotoUrl,
            ),
          )
          .where((c) => c.id.isNotEmpty && c.name.isNotEmpty)
          .toList(growable: false);

      return List<CafePreview>.unmodifiable(cafes);
    } catch (error, stackTrace) {
      throw SupabaseErrorMapper.map(error, stackTrace);
    }
  }

  @override
  Future<CafePreview?> fetchCafeById(String idOrSlug) async {
    final normalized = idOrSlug.trim();
    if (normalized.isEmpty) {
      return null;
    }

    try {
      final row = await _remoteDataSource.selectPublishedCafeByIdOrSlug(
        normalized,
      );
      if (row == null) {
        return null;
      }

      final cafeId = JsonParseUtils.asNullableString(row['id']) ?? normalized;

      final attributionRows = await _remoteDataSource.selectPublicAttributions(
        cafeId,
      );
      final attributions = attributionRows
          .map(CafeAttribution.fromSupabaseJson)
          .where((a) => a.attributionLabel.isNotEmpty)
          .toList(growable: false);

      final reviewRows = await _remoteDataSource.selectPublishedReviews(cafeId);
      final userIds = reviewRows
          .map((r) => JsonParseUtils.asNullableString(r['user_id']))
          .whereType<String>()
          .toSet()
          .toList(growable: false);
      final profilesById = await _remoteDataSource.selectPublicProfilesByIds(
        userIds,
      );

      final reviews = reviewRows
          .map((r) {
            final uid = JsonParseUtils.asNullableString(r['user_id']);
            final profile = uid == null ? null : profilesById[uid];
            final authorName = JsonParseUtils.asNullableString(
              profile?['display_name'] ?? profile?['username'],
            );
            return CafeReview.fromSupabaseJson(
              r,
              authorNameOverride: authorName,
            );
          })
          .where((r) => r.body.isNotEmpty)
          .toList(growable: false);

      final cafe = CafePreview.fromSupabaseJson(
        row,
        resolvePhotoUrl: _remoteDataSource.resolvePublicPhotoUrl,
        attributionsOverride: attributions,
        reviewsOverride: reviews,
      );

      return cafe.id.isEmpty ? null : cafe;
    } catch (error, stackTrace) {
      throw SupabaseErrorMapper.map(error, stackTrace);
    }
  }

  @override
  Future<NearbySearchResult> findNearby(NearbySearchQuery query) async {
    try {
      final radiusMeters = (query.radiusKm * 1000).clamp(500, 15000);
      final budgetWire = switch (query.budgetFilter) {
        BudgetBracket.under300 => 'under_300',
        BudgetBracket.under500 => 'under_500',
        BudgetBracket.premium => 'premium',
        null => null,
      };

      final rows = await _remoteDataSource.callFindNearbyCafesRpc(
        userLat: query.latitude,
        userLng: query.longitude,
        radiusMeters: radiusMeters,
        maxResults: 50,
        stationSlugFilter: query.stationSlugFilter,
        collectionSlugFilter: query.collectionSlugFilter,
        budgetFilter: budgetWire,
      );

      final cafeIds = rows
          .map(
            (row) => JsonParseUtils.asNullableString(row['cafe_id'] ?? row['id']),
          )
          .whereType<String>()
          .where((id) => id.isNotEmpty)
          .toSet()
          .toList(growable: false);

      final photosByCafe = <String, List<Map<String, dynamic>>>{};
      if (cafeIds.isNotEmpty) {
        try {
          final photoRows = await _remoteDataSource
              .selectApprovedPhotosByCafeIds(cafeIds);
          for (final photoRow in photoRows) {
            final cafeId = JsonParseUtils.asNullableString(photoRow['cafe_id']);
            if (cafeId != null && cafeId.isNotEmpty) {
              photosByCafe
                  .putIfAbsent(cafeId, () => <Map<String, dynamic>>[])
                  .add(photoRow);
            }
          }
        } catch (_) {
          // Optional nearby photo hydration degrades gracefully to fallback
          // artwork rather than failing the nearby discovery response.
        }
      }

      var matches = rows
          .map((row) {
            final cafeId = JsonParseUtils.asString(row['cafe_id'] ?? row['id']);
            return CafePreview.fromNearbyRpcJson(
              row,
              photos: photosByCafe[cafeId],
              resolvePhotoUrl: _remoteDataSource.resolvePublicPhotoUrl,
            );
          })
          .where((cafe) => cafe.id.isNotEmpty && cafe.name.isNotEmpty)
          .toList(growable: false);

      final keyword = query.searchKeyword.trim().toLowerCase();
      final foodTag = query.foodTag?.trim().toLowerCase();

      if (keyword.isNotEmpty || (foodTag != null && foodTag.isNotEmpty)) {
        matches = matches
            .where((cafe) {
              final haystack =
                  '${cafe.name} ${cafe.editorialSummary} ${cafe.cafeType.label} '
                          '${cafe.stationName} ${cafe.verifiedAddress ?? ''}'
                      .toLowerCase();
              final matchesKeyword =
                  keyword.isEmpty || haystack.contains(keyword);
              final matchesFood =
                  foodTag == null ||
                  foodTag.isEmpty ||
                  haystack.contains(foodTag);
              return matchesKeyword && matchesFood;
            })
            .toList(growable: false);
      }

      final sorted = List<CafePreview>.from(matches);
      switch (query.sortOrder) {
        case NearbySortOrder.distance:
          sorted.sort(
            (a, b) => (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999),
          );
        case NearbySortOrder.rating:
          sorted.sort((a, b) {
            final ratingCmp = (b.verifiedRating ?? -1).compareTo(
              a.verifiedRating ?? -1,
            );
            if (ratingCmp != 0) {
              return ratingCmp;
            }
            return (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999);
          });
        case NearbySortOrder.relevance:
          break;
      }

      final nearbyMatches = sorted
          .map(
            (cafe) =>
                NearbyCafeMatch(cafe: cafe, distanceKm: cafe.distanceKm ?? 0.0),
          )
          .toList(growable: false);

      return NearbySearchResult(
        status: NearbySearchStatus.ready,
        matches: List<NearbyCafeMatch>.unmodifiable(nearbyMatches),
        providerMessage: nearbyMatches.isEmpty
            ? 'No published cafes found within ${query.radiusKm} km of your location yet.'
            : null,
      );
    } catch (error, stackTrace) {
      final mapped = SupabaseErrorMapper.map(error, stackTrace);
      return NearbySearchResult(
        status: NearbySearchStatus.error,
        providerMessage: mapped.message,
      );
    }
  }
}
