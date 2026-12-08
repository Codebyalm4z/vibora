/// Repository contract for managing bookmarked cafe IDs across local session
/// state and authenticated Supabase `public.saved_cafes` records.
abstract interface class SavedCafesRepository {
  /// Whether persisted saves are synchronized with an authenticated account.
  bool get isCloudSynced;

  /// Loads saved cafe IDs for the current session or authenticated user.
  Future<Set<String>> fetchSavedCafeIds();

  /// Saves [cafeId] to the current shortlist or account.
  Future<void> saveCafe(String cafeId);

  /// Removes [cafeId] from the current shortlist or account.
  Future<void> removeSavedCafe(String cafeId);

  /// Migrates temporary guest session bookmarks into the authenticated user's
  /// cloud account and returns the merged saved ID set.
  Future<Set<String>> migrateGuestBookmarks(Set<String> guestIds);

  /// Clears temporary guest bookmarks (e.g., on account sign-out).
  void clearGuestSession();
}
