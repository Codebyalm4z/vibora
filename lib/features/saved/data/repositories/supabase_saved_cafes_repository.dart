import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:vibora/core/network/supabase_error_mapper.dart';
import 'package:vibora/core/utils/json_parse_utils.dart';
import 'package:vibora/features/saved/domain/repositories/saved_cafes_repository.dart';

/// Remote data source contract for `public.saved_cafes` user bookmarks.
abstract interface class SavedCafesRemoteDataSource {
  String? get currentUserId;

  Future<Set<String>> selectSavedCafeIds(String userId);

  Future<void> upsertSavedCafe({
    required String userId,
    required String cafeId,
  });

  Future<void> deleteSavedCafe({
    required String userId,
    required String cafeId,
  });
}

class _SupabaseClientSavedCafesDataSource
    implements SavedCafesRemoteDataSource {
  const _SupabaseClientSavedCafesDataSource(this._client);

  final SupabaseClient _client;

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  Future<Set<String>> selectSavedCafeIds(String userId) async {
    final rows = await _client
        .from('saved_cafes')
        .select('cafe_id')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    final ids = <String>{};
    for (final row in JsonParseUtils.asMapList(rows)) {
      final cafeId = JsonParseUtils.asNullableString(row['cafe_id']);
      if (cafeId != null) {
        ids.add(cafeId);
      }
    }
    return ids;
  }

  @override
  Future<void> upsertSavedCafe({
    required String userId,
    required String cafeId,
  }) async {
    await _client
        .from('saved_cafes')
        .upsert(
          <String, dynamic>{'user_id': userId, 'cafe_id': cafeId},
          onConflict: 'user_id,cafe_id',
          ignoreDuplicates: true,
        );
  }

  @override
  Future<void> deleteSavedCafe({
    required String userId,
    required String cafeId,
  }) async {
    await _client
        .from('saved_cafes')
        .delete()
        .eq('user_id', userId)
        .eq('cafe_id', cafeId);
  }
}

/// Live [SavedCafesRepository] backed by `public.saved_cafes` when an
/// authenticated Supabase user is present, and clean session storage for guest
/// users with automatic migration upon login.
class SupabaseSavedCafesRepository implements SavedCafesRepository {
  SupabaseSavedCafesRepository({
    SupabaseClient? client,
    SavedCafesRemoteDataSource? remoteDataSource,
  }) : assert(
         client != null || remoteDataSource != null,
         'Either client or remoteDataSource must be provided.',
       ),
       _remoteDataSource =
           remoteDataSource ?? _SupabaseClientSavedCafesDataSource(client!);

  final SavedCafesRemoteDataSource _remoteDataSource;
  final Set<String> _guestSessionIds = <String>{};

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  @override
  bool get isCloudSynced => _remoteDataSource.currentUserId != null;

  @override
  Future<Set<String>> fetchSavedCafeIds() async {
    final userId = _remoteDataSource.currentUserId;
    if (userId == null) {
      return Set<String>.unmodifiable(_guestSessionIds);
    }

    try {
      final ids = await _remoteDataSource.selectSavedCafeIds(userId);
      return Set<String>.unmodifiable(ids);
    } catch (error, stackTrace) {
      throw SupabaseErrorMapper.map(error, stackTrace);
    }
  }

  @override
  Future<void> saveCafe(String cafeId) async {
    final normalized = cafeId.trim();
    if (normalized.isEmpty) {
      return;
    }

    final userId = _remoteDataSource.currentUserId;
    if (userId == null) {
      _guestSessionIds.add(normalized);
      return;
    }

    try {
      await _remoteDataSource.upsertSavedCafe(
        userId: userId,
        cafeId: normalized,
      );
    } catch (error, stackTrace) {
      throw SupabaseErrorMapper.map(error, stackTrace);
    }
  }

  @override
  Future<void> removeSavedCafe(String cafeId) async {
    final normalized = cafeId.trim();
    if (normalized.isEmpty) {
      return;
    }

    final userId = _remoteDataSource.currentUserId;
    if (userId == null) {
      _guestSessionIds.remove(normalized);
      return;
    }

    try {
      await _remoteDataSource.deleteSavedCafe(
        userId: userId,
        cafeId: normalized,
      );
    } catch (error, stackTrace) {
      throw SupabaseErrorMapper.map(error, stackTrace);
    }
  }

  @override
  Future<Set<String>> migrateGuestBookmarks(Set<String> guestIds) async {
    final combinedGuest = <String>{..._guestSessionIds, ...guestIds};
    final userId = _remoteDataSource.currentUserId;
    if (userId == null) {
      _guestSessionIds
        ..clear()
        ..addAll(combinedGuest);
      return Set<String>.unmodifiable(_guestSessionIds);
    }

    try {
      for (final rawId in combinedGuest) {
        final cafeId = rawId.trim();
        if (cafeId.isEmpty || !_uuidPattern.hasMatch(cafeId)) {
          continue;
        }
        try {
          await _remoteDataSource.upsertSavedCafe(
            userId: userId,
            cafeId: cafeId,
          );
        } on PostgrestException catch (error) {
          // Skip FK/non-published edge cases for stale items, but propagate
          // auth/permission/network failures so valid bookmarks are never lost.
          if (error.code != '23503' && error.code != '42501') {
            rethrow;
          }
        }
      }

      _guestSessionIds.clear();
      final remoteIds = await _remoteDataSource.selectSavedCafeIds(userId);
      return Set<String>.unmodifiable(remoteIds);
    } catch (error, stackTrace) {
      throw SupabaseErrorMapper.map(error, stackTrace);
    }
  }

  @override
  void clearGuestSession() {
    _guestSessionIds.clear();
  }
}
