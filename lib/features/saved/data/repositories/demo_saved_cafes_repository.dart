import 'package:vibora/features/saved/domain/repositories/saved_cafes_repository.dart';

/// Demo-only [SavedCafesRepository] pre-seeding two demo bookmarks strictly in
/// unconfigured/demo mode.
class DemoSavedCafesRepository implements SavedCafesRepository {
  DemoSavedCafesRepository({
    Set<String> initialIds = const <String>{
      'demo-bandra-linen-room',
      'demo-khar-veranda-house',
    },
  }) : _ids = Set<String>.from(initialIds);

  final Set<String> _ids;

  @override
  bool get isCloudSynced => false;

  @override
  Future<Set<String>> fetchSavedCafeIds() async {
    return Set<String>.unmodifiable(_ids);
  }

  @override
  Future<void> saveCafe(String cafeId) async {
    _ids.add(cafeId);
  }

  @override
  Future<void> removeSavedCafe(String cafeId) async {
    _ids.remove(cafeId);
  }

  @override
  Future<Set<String>> migrateGuestBookmarks(Set<String> guestIds) async {
    _ids.addAll(guestIds);
    return Set<String>.unmodifiable(_ids);
  }

  @override
  void clearGuestSession() {
    _ids.clear();
  }
}
