import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vibora/core/network/supabase_bootstrap.dart';
import 'package:vibora/features/auth/domain/entities/auth_models.dart';
import 'package:vibora/features/auth/presentation/providers/auth_providers.dart';
import 'package:vibora/features/cafes/domain/entities/cafe_preview.dart';
import 'package:vibora/features/explore/presentation/providers/discovery_providers.dart';
import 'package:vibora/features/saved/data/repositories/demo_saved_cafes_repository.dart';
import 'package:vibora/features/saved/data/repositories/supabase_saved_cafes_repository.dart';
import 'package:vibora/features/saved/domain/repositories/saved_cafes_repository.dart';

/// Repository provider switching between [SupabaseSavedCafesRepository] and
/// [DemoSavedCafesRepository] cleanly.
final savedCafesRepositoryProvider = Provider<SavedCafesRepository>((ref) {
  final mode = ref.watch(discoveryDataSourceModeProvider);
  if (mode == DiscoveryDataSourceMode.liveSupabase) {
    final client = ref.watch(supabaseClientProvider);
    return SupabaseSavedCafesRepository(client: client);
  }
  return DemoSavedCafesRepository();
});

/// Tracks bookmarked cafe IDs across guest session storage and authenticated
/// Supabase `public.saved_cafes`, migrating guest bookmarks on login and
/// clearing user bookmarks safely on logout.
class SavedCafesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    final mode = ref.watch(discoveryDataSourceModeProvider);
    if (mode == DiscoveryDataSourceMode.demoFixtures) {
      return const <String>{
        'demo-bandra-linen-room',
        'demo-khar-veranda-house',
      };
    }

    ref.listen<AuthUserSummary?>(currentAuthUserProvider, (previous, next) {
      unawaited(_handleAuthTransition(previous?.id, next?.id));
    });

    final initialUser = ref.read(currentAuthUserProvider);
    if (initialUser != null) {
      unawaited(_hydrateFromCloud());
    }
    return const <String>{};
  }

  Future<void> _handleAuthTransition(String? prevId, String? nextId) async {
    final repo = ref.read(savedCafesRepositoryProvider);

    if (prevId == null && nextId != null) {
      // Guest -> Authenticated: migrate session bookmarks before replacing state.
      final guestSnapshot = Set<String>.from(state);
      try {
        final merged = await repo.migrateGuestBookmarks(guestSnapshot);
        state = Set<String>.unmodifiable(merged);
      } catch (_) {
        // Keep guest snapshot intact if sync fails transiently.
      }
      return;
    }

    if (prevId != null && nextId == null) {
      // Logged out: wipe user's cached bookmarks cleanly.
      repo.clearGuestSession();
      state = const <String>{};
      return;
    }

    if (prevId != nextId && nextId != null) {
      state = const <String>{};
      await _hydrateFromCloud();
    }
  }

  Future<void> _hydrateFromCloud() async {
    try {
      final repo = ref.read(savedCafesRepositoryProvider);
      if (!repo.isCloudSynced) {
        return;
      }
      final remoteIds = await repo.fetchSavedCafeIds();
      state = Set<String>.unmodifiable(remoteIds);
    } catch (_) {
      // Transient fetch failures keep current safe state until refresh.
    }
  }

  Future<void> refresh() async {
    try {
      final repo = ref.read(savedCafesRepositoryProvider);
      final remoteIds = await repo.fetchSavedCafeIds();
      state = Set<String>.unmodifiable(remoteIds);
    } catch (_) {
      // Errors surface safely when savedCafesProvider refreshes.
    }
  }

  bool isSaved(String cafeId) => state.contains(cafeId);

  void toggle(String cafeId) {
    if (state.contains(cafeId)) {
      remove(cafeId);
    } else {
      add(cafeId);
    }
  }

  void remove(String cafeId) {
    if (!state.contains(cafeId)) {
      return;
    }
    state = Set<String>.from(state)..remove(cafeId);
    unawaited(_persistRemove(cafeId));
  }

  void add(String cafeId) {
    if (state.contains(cafeId)) {
      return;
    }
    state = Set<String>.from(state)..add(cafeId);
    unawaited(_persistAdd(cafeId));
  }

  Future<void> _persistRemove(String cafeId) async {
    try {
      await ref.read(savedCafesRepositoryProvider).removeSavedCafe(cafeId);
    } catch (_) {
      state = Set<String>.from(state)..add(cafeId);
    }
  }

  Future<void> _persistAdd(String cafeId) async {
    try {
      await ref.read(savedCafesRepositoryProvider).saveCafe(cafeId);
    } catch (_) {
      state = Set<String>.from(state)..remove(cafeId);
    }
  }
}

final savedCafeIdsProvider = NotifierProvider<SavedCafesNotifier, Set<String>>(
  SavedCafesNotifier.new,
);

/// Resolves full [CafePreview] objects for all bookmarked cafe IDs from live
/// Supabase data (or demo previews strictly in unconfigured mode).
final savedCafesProvider = FutureProvider<List<CafePreview>>((ref) async {
  final savedIds = ref.watch(savedCafeIdsProvider);
  if (savedIds.isEmpty) {
    return const <CafePreview>[];
  }

  final catalogue = await ref.watch(cafesProvider.future);
  final byId = <String, CafePreview>{
    for (final cafe in catalogue) cafe.id: cafe,
  };

  final resolved = <CafePreview>[];
  final repo = ref.read(cafeRepositoryProvider);

  for (final id in savedIds) {
    final existing = byId[id];
    if (existing != null) {
      resolved.add(existing);
    } else {
      final fetched = await repo.fetchCafeById(id);
      if (fetched != null) {
        resolved.add(fetched);
      }
    }
  }

  return List<CafePreview>.unmodifiable(resolved);
}, retry: (retryCount, error) => null);
