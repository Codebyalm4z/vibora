import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:vibora/core/network/supabase_error_mapper.dart';
import 'package:vibora/core/utils/json_parse_utils.dart';
import 'package:vibora/features/explore/domain/entities/discovery_collection.dart';
import 'package:vibora/features/explore/domain/repositories/collection_repository.dart';

/// Remote data source contract for querying `public.discovery_collections`.
abstract interface class CollectionRemoteDataSource {
  Future<List<Map<String, dynamic>>> selectActiveCollections();

  Future<Map<String, dynamic>?> selectActiveCollectionBySlug(String slug);
}

class _SupabaseClientCollectionDataSource
    implements CollectionRemoteDataSource {
  const _SupabaseClientCollectionDataSource(this._client);

  final SupabaseClient _client;

  static const String _collectionSelectQuery =
      'id, name, slug, eyebrow, tagline, editorial_note, '
      'surface_hex, accent_hex, treatment, priority_order, is_active';

  @override
  Future<List<Map<String, dynamic>>> selectActiveCollections() async {
    final rows = await _client
        .from('discovery_collections')
        .select(_collectionSelectQuery)
        .eq('is_active', true)
        .order('priority_order', ascending: true);

    return JsonParseUtils.asMapList(rows);
  }

  @override
  Future<Map<String, dynamic>?> selectActiveCollectionBySlug(
    String slug,
  ) async {
    final row = await _client
        .from('discovery_collections')
        .select(_collectionSelectQuery)
        .eq('slug', slug)
        .eq('is_active', true)
        .maybeSingle();

    return JsonParseUtils.asMap(row);
  }
}

/// Live Supabase implementation of [CollectionRepository].
///
/// Queries active rows from `public.discovery_collections` ordered by
/// `priority_order`. Never silently falls back to demo data.
class SupabaseCollectionRepository implements CollectionRepository {
  SupabaseCollectionRepository({
    SupabaseClient? client,
    CollectionRemoteDataSource? remoteDataSource,
  }) : assert(
         client != null || remoteDataSource != null,
         'Either client or remoteDataSource must be provided.',
       ),
       _remoteDataSource =
           remoteDataSource ?? _SupabaseClientCollectionDataSource(client!);

  final CollectionRemoteDataSource _remoteDataSource;

  @override
  Future<List<DiscoveryCollection>> fetchCollections() async {
    try {
      final rows = await _remoteDataSource.selectActiveCollections();
      final collections = rows
          .map(DiscoveryCollection.fromSupabaseJson)
          .where((c) => c.slug.isNotEmpty && c.name.isNotEmpty)
          .toList(growable: false);
      return List<DiscoveryCollection>.unmodifiable(collections);
    } catch (error, stackTrace) {
      throw SupabaseErrorMapper.map(error, stackTrace);
    }
  }

  @override
  Future<DiscoveryCollection?> fetchCollectionBySlug(String slug) async {
    final normalizedSlug = slug.trim();
    if (normalizedSlug.isEmpty) {
      return null;
    }

    try {
      final row = await _remoteDataSource.selectActiveCollectionBySlug(
        normalizedSlug,
      );
      if (row == null) {
        return null;
      }
      final collection = DiscoveryCollection.fromSupabaseJson(row);
      return collection.slug.isEmpty ? null : collection;
    } catch (error, stackTrace) {
      throw SupabaseErrorMapper.map(error, stackTrace);
    }
  }
}
