import 'package:vibora/core/demo/demo_fixtures.dart';
import 'package:vibora/features/explore/domain/entities/discovery_collection.dart';
import 'package:vibora/features/explore/domain/repositories/collection_repository.dart';

/// Demo-only [CollectionRepository] used when Supabase is not configured.
class DemoCollectionRepository implements CollectionRepository {
  const DemoCollectionRepository();

  @override
  Future<List<DiscoveryCollection>> fetchCollections() async {
    return DemoFixtures.collections;
  }

  @override
  Future<DiscoveryCollection?> fetchCollectionBySlug(String slug) async {
    return DemoFixtures.collectionBySlug(slug);
  }
}
