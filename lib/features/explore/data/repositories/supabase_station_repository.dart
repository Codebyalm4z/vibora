import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:vibora/core/network/supabase_error_mapper.dart';
import 'package:vibora/core/utils/json_parse_utils.dart';
import 'package:vibora/features/explore/domain/entities/station.dart';
import 'package:vibora/features/explore/domain/repositories/station_repository.dart';

/// Remote data source contract for querying `public.stations` and joined
/// `public.neighbourhoods` records.
abstract interface class StationRemoteDataSource {
  Future<List<Map<String, dynamic>>> selectActiveStations();

  Future<Map<String, dynamic>?> selectActiveStationBySlug(String slug);
}

class _SupabaseClientStationDataSource implements StationRemoteDataSource {
  const _SupabaseClientStationDataSource(this._client);

  final SupabaseClient _client;

  static const String _stationSelectQuery =
      'id, name, slug, city, municipality, corridors, editorial_persona, '
      'tagline, introduction, palette_json, research_status, is_active, '
      'neighbourhoods(id, station_id, name, slug, story_development, '
      'story_culture, story_architecture, story_landmarks, story_cafe_culture, '
      'known_for, facts_json, source_note, last_verified_at, is_active)';

  @override
  Future<List<Map<String, dynamic>>> selectActiveStations() async {
    final rows = await _client
        .from('stations')
        .select(_stationSelectQuery)
        .eq('is_active', true)
        .order('research_status', ascending: false)
        .order('name', ascending: true);

    return JsonParseUtils.asMapList(rows);
  }

  @override
  Future<Map<String, dynamic>?> selectActiveStationBySlug(String slug) async {
    final row = await _client
        .from('stations')
        .select(_stationSelectQuery)
        .eq('slug', slug)
        .eq('is_active', true)
        .maybeSingle();

    return JsonParseUtils.asMap(row);
  }
}

/// Live Supabase implementation of [StationRepository].
///
/// Queries active rows from `public.stations` with embedded `neighbourhoods`
/// records through public RLS policies. Never silently falls back to demo data.
class SupabaseStationRepository implements StationRepository {
  SupabaseStationRepository({
    SupabaseClient? client,
    StationRemoteDataSource? remoteDataSource,
  }) : assert(
         client != null || remoteDataSource != null,
         'Either client or remoteDataSource must be provided.',
       ),
       _remoteDataSource =
           remoteDataSource ?? _SupabaseClientStationDataSource(client!);

  final StationRemoteDataSource _remoteDataSource;

  @override
  Future<List<Station>> fetchStations() async {
    try {
      final rows = await _remoteDataSource.selectActiveStations();
      final stations = rows
          .map(Station.fromSupabaseJson)
          .where((s) => s.slug.isNotEmpty && s.name.isNotEmpty)
          .toList(growable: false);
      return List<Station>.unmodifiable(stations);
    } catch (error, stackTrace) {
      throw SupabaseErrorMapper.map(error, stackTrace);
    }
  }

  @override
  Future<Station?> fetchStationBySlug(String slug) async {
    final normalizedSlug = slug.trim();
    if (normalizedSlug.isEmpty) {
      return null;
    }

    try {
      final row = await _remoteDataSource.selectActiveStationBySlug(
        normalizedSlug,
      );
      if (row == null) {
        return null;
      }
      final station = Station.fromSupabaseJson(row);
      return station.slug.isEmpty ? null : station;
    } catch (error, stackTrace) {
      throw SupabaseErrorMapper.map(error, stackTrace);
    }
  }
}
