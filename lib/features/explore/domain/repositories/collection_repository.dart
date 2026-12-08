import 'package:vibora/features/explore/domain/entities/discovery_collection.dart';

/// Repository abstraction for curated VIBORA discovery collections.
abstract interface class CollectionRepository {
  /// Fetches all active discovery collections ordered by priority.
  Future<List<DiscoveryCollection>> fetchCollections();

  /// Fetches a single active collection by [slug].
  Future<DiscoveryCollection?> fetchCollectionBySlug(String slug);
}
