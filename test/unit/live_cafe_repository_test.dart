import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import 'package:vibora/app/config/app_env.dart';
import 'package:vibora/core/errors/app_exception.dart';
import 'package:vibora/features/cafes/data/repositories/demo_cafe_repository.dart';
import 'package:vibora/features/cafes/data/repositories/supabase_cafe_repository.dart';
import 'package:vibora/features/cafes/domain/entities/cafe_preview.dart';
import 'package:vibora/features/cafes/domain/repositories/cafe_repository.dart';
import 'package:vibora/features/explore/presentation/providers/discovery_providers.dart';
import 'package:vibora/features/saved/data/repositories/demo_saved_cafes_repository.dart';
import 'package:vibora/features/saved/data/repositories/supabase_saved_cafes_repository.dart';
import 'package:vibora/features/saved/presentation/providers/saved_cafes_provider.dart';

Map<String, dynamic> buildSamplePublishedCafeRow({
  String id = '00000000-0000-0000-0000-000000000101',
  String name = 'Kala Ghoda Roast House',
  String slug = 'kala-ghoda-roast-house',
  String primaryStationSlug = 'churchgate',
  String primaryStationName = 'Churchgate',
  String? secondaryStationSlug = 'csmt',
  String? secondaryStationName = 'CSMT',
  String collectionSlug = 'hidden-gems',
  String? budgetBracket = 'under_500',
  int reviewCount = 2,
  double ratingAvg = 4.7,
  bool includeUnapprovedPhoto = true,
}) {
  return <String, dynamic>{
    'id': id,
    'name': name,
    'slug': slug,
    'cafe_type': 'independent_roastery',
    'budget_bracket': budgetBracket,
    'food_categories': <String>['coffee', 'desserts'],
    'editorial_summary': 'Stone-walled specialty pour-over room in Fort.',
    'description':
        'Restored heritage facade pouring single-estate Chikmagalur beans.',
    'why_people_love_it': 'Quiet vaulted corners away from main-road traffic.',
    'best_suited_for': <String>['Quiet reading', 'Morning filter coffee'],
    'things_to_know': <String>['Peak rush between 5–7 PM'],
    'verified_address': 'Ropewalk Lane, Kala Ghoda, Fort, Mumbai',
    'city': 'Mumbai',
    'municipality': 'BMC (Mumbai)',
    'opening_hours_json': <String, dynamic>{'summary': '8:30 AM – 9:30 PM'},
    'vibora_rating_avg': ratingAvg,
    'vibora_review_count': reviewCount,
    'official_website_url': 'https://example.com/kg-roast',
    'is_published': true,
    'is_verified': true,
    'is_featured': true,
    'is_active': true,
    'cafe_station_links': <Map<String, dynamic>>[
      if (secondaryStationSlug != null)
        <String, dynamic>{
          'is_primary': false,
          'walking_minutes_verified': 9,
          'stations': <String, dynamic>{
            'id': 'st-$secondaryStationSlug',
            'name': secondaryStationName ?? secondaryStationSlug,
            'slug': secondaryStationSlug,
          },
        },
      <String, dynamic>{
        'is_primary': true,
        'walking_minutes_verified': 6,
        'stations': <String, dynamic>{
          'id': 'st-$primaryStationSlug',
          'name': primaryStationName,
          'slug': primaryStationSlug,
        },
      },
    ],
    'cafe_collection_links': <Map<String, dynamic>>[
      <String, dynamic>{
        'display_order': 1,
        'discovery_collections': <String, dynamic>{'slug': collectionSlug},
      },
    ],
    'cafe_facilities': <String, dynamic>{
      'has_wifi': true,
      'has_charging_points': true,
      'quiet_seating': true,
      'outdoor_seating': false,
      'work_friendly_seating': true,
      'pet_friendly': false,
      'step_free_access': null,
      'seating_note': 'Long communal teak table and window two-tops.',
    },
    'cafe_photos': <Map<String, dynamic>>[
      if (includeUnapprovedPhoto)
        <String, dynamic>{
          'id': 'ph-unapproved',
          'storage_path': 'cafes/unapproved.jpg',
          'caption': 'Should never render',
          'is_approved': false,
          'is_cover': true,
          'display_order': 0,
        },
      <String, dynamic>{
        'id': 'ph-approved',
        'storage_path': 'cafes/kg-roast/cover.jpg',
        'caption': 'Espresso bar counter',
        'attribution_text': 'VIBORA Editorial',
        'is_approved': true,
        'is_cover': true,
        'display_order': 1,
      },
    ],
    'cafe_menus': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'menu-1',
        'is_active': true,
        'cafe_menu_items': <Map<String, dynamic>>[
          <String, dynamic>{
            'name': 'Almond Croissant',
            'category': 'Bakery',
            'price_inr': 280,
            'is_signature': false,
            'display_order': 2,
            'is_available': true,
          },
          <String, dynamic>{
            'name': 'Monsoon Malabar Pour Over',
            'category': 'Coffee',
            'price_inr': 310,
            'is_signature': true,
            'notes': 'Balanced caramel finish.',
            'display_order': 1,
            'is_available': true,
          },
          <String, dynamic>{
            'name': 'Sold Out Seasonal Tart',
            'category': 'Desserts',
            'price_inr': 350,
            'is_available': false,
          },
        ],
      },
    ],
  };
}

class FakeCafeRemoteDataSource implements CafeRemoteDataSource {
  FakeCafeRemoteDataSource({
    this.cafes = const <Map<String, dynamic>>[],
    this.nearbyRows = const <Map<String, dynamic>>[],
    this.attributionsByCafe = const <String, List<Map<String, dynamic>>>{},
    this.reviewsByCafe = const <String, List<Map<String, dynamic>>>{},
    this.photosByCafe = const <String, List<Map<String, dynamic>>>{},
    this.publicProfiles = const <String, Map<String, dynamic>>{},
    this.errorToThrow,
    this.photoErrorToThrow,
  });

  List<Map<String, dynamic>> cafes;
  List<Map<String, dynamic>> nearbyRows;
  final Map<String, List<Map<String, dynamic>>> attributionsByCafe;
  final Map<String, List<Map<String, dynamic>>> reviewsByCafe;
  final Map<String, List<Map<String, dynamic>>> photosByCafe;
  final Map<String, Map<String, dynamic>> publicProfiles;
  Object? errorToThrow;
  Object? photoErrorToThrow;

  String? lastRpcStationFilter;
  String? lastRpcCollectionFilter;
  int? lastRpcRadiusMeters;
  int photoFetchCallCount = 0;
  List<String> lastPhotoLookupCafeIds = const <String>[];

  @override
  Future<List<Map<String, dynamic>>> selectPublishedCafes({
    String? stationSlug,
    String? collectionSlug,
    required int limit,
    required int offset,
  }) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    final filtered = cafes.where((row) {
      final isPub = row['is_published'] == true && row['is_active'] == true;
      if (!isPub) {
        return false;
      }
      if (stationSlug != null) {
        final links = row['cafe_station_links'] as List? ?? const [];
        final matchesStation = links.any((l) {
          final st = (l as Map)['stations'] as Map?;
          return st?['slug'] == stationSlug;
        });
        if (!matchesStation) {
          return false;
        }
      }
      if (collectionSlug != null) {
        final links = row['cafe_collection_links'] as List? ?? const [];
        final matchesCol = links.any((l) {
          final col = (l as Map)['discovery_collections'] as Map?;
          return col?['slug'] == collectionSlug;
        });
        if (!matchesCol) {
          return false;
        }
      }
      return true;
    });

    return filtered.skip(offset).take(limit).toList(growable: false);
  }

  @override
  Future<Map<String, dynamic>?> selectPublishedCafeByIdOrSlug(
    String idOrSlug,
  ) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    for (final row in cafes) {
      if ((row['id'] == idOrSlug || row['slug'] == idOrSlug) &&
          row['is_published'] == true &&
          row['is_active'] == true) {
        return row;
      }
    }
    return null;
  }

  @override
  Future<List<Map<String, dynamic>>> selectPublicAttributions(
    String cafeId,
  ) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return attributionsByCafe[cafeId] ?? const <Map<String, dynamic>>[];
  }

  @override
  Future<List<Map<String, dynamic>>> selectPublishedReviews(
    String cafeId,
  ) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return reviewsByCafe[cafeId] ?? const <Map<String, dynamic>>[];
  }

  @override
  Future<Map<String, Map<String, dynamic>>> selectPublicProfilesByIds(
    List<String> userIds,
  ) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return <String, Map<String, dynamic>>{
      for (final id in userIds)
        if (publicProfiles[id] != null) id: publicProfiles[id]!,
    };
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
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    lastRpcRadiusMeters = radiusMeters;
    lastRpcStationFilter = stationSlugFilter;
    lastRpcCollectionFilter = collectionSlugFilter;
    return nearbyRows;
  }

  @override
  Future<List<Map<String, dynamic>>> selectApprovedPhotosByCafeIds(
    List<String> cafeIds,
  ) async {
    photoFetchCallCount += 1;
    lastPhotoLookupCafeIds = List<String>.unmodifiable(cafeIds);
    if (photoErrorToThrow != null) {
      throw photoErrorToThrow!;
    }
    return <Map<String, dynamic>>[
      for (final cafeId in cafeIds)
        for (final row in (photosByCafe[cafeId] ?? const <Map<String, dynamic>>[]))
          if (row['is_approved'] == true)
            <String, dynamic>{'cafe_id': cafeId, ...row},
    ];
  }

  @override
  String? resolvePublicPhotoUrl(String storagePath) {
    final normalized = storagePath.trim().replaceFirst(RegExp(r'^/+'), '');
    if (normalized.isEmpty) {
      return null;
    }
    if (normalized.startsWith('http://') || normalized.startsWith('https://')) {
      return normalized;
    }
    return 'https://example.supabase.co/storage/v1/object/public/cafe-photos/$normalized';
  }
}

class _FakeSavedRemoteDataSource implements SavedCafesRemoteDataSource {
  _FakeSavedRemoteDataSource({this.userId, Set<String>? seedIds})
    : _stored = Set<String>.from(seedIds ?? const <String>{});

  final String? userId;
  final Set<String> _stored;

  @override
  String? get currentUserId => userId;

  @override
  Future<Set<String>> selectSavedCafeIds(String userId) async {
    return Set<String>.unmodifiable(_stored);
  }

  @override
  Future<void> upsertSavedCafe({
    required String userId,
    required String cafeId,
  }) async {
    _stored.add(cafeId);
  }

  @override
  Future<void> deleteSavedCafe({
    required String userId,
    required String cafeId,
  }) async {
    _stored.remove(cafeId);
  }
}

void main() {
  group('SupabaseCafeRepository', () {
    test('maps live cafes, filters by multi-station & collection, and resolves approved photos', () async {
      final bandraCafe = buildSamplePublishedCafeRow(
        id: 'cafe-bandra-1',
        name: 'Pali Hill Espresso',
        slug: 'pali-hill-espresso',
        primaryStationSlug: 'bandra',
        primaryStationName: 'Bandra',
        secondaryStationSlug: 'khar-road',
        secondaryStationName: 'Khar Road',
        collectionSlug: 'matcha-moments',
      );
      final fortCafe = buildSamplePublishedCafeRow();

      final ds = FakeCafeRemoteDataSource(
        cafes: <Map<String, dynamic>>[fortCafe, bandraCafe],
      );
      final repo = SupabaseCafeRepository(remoteDataSource: ds);

      final allCafes = await repo.fetchCafes();
      expect(allCafes.length, 2);
      expect(allCafes.every((c) => !c.isDemoPreview), isTrue);

      // Multi-station query matches secondary link (`khar-road`).
      final kharCafes = await repo.fetchCafes(stationSlug: 'khar-road');
      expect(kharCafes.length, 1);
      expect(kharCafes.single.id, 'cafe-bandra-1');
      expect(kharCafes.single.matchesStationSlug('khar-road'), isTrue);
      expect(kharCafes.single.matchesStationSlug('bandra'), isTrue);

      // Collection filter works cleanly.
      final matchaCafes = await repo.fetchCafes(
        collectionSlug: 'matcha-moments',
      );
      expect(matchaCafes.length, 1);
      expect(matchaCafes.single.name, 'Pali Hill Espresso');

      // Only approved photos appear; storage_path resolved to public URL.
      final gallery = matchaCafes.single.gallery;
      expect(gallery.length, 1);
      expect(gallery.single.caption, 'Espresso bar counter');
      expect(
        gallery.single.imageUrl,
        'https://example.supabase.co/storage/v1/object/public/cafe-photos/cafes/kg-roast/cover.jpg',
      );
    });

    test('fetchCafeById attaches sorted menu items, public attributions, and published reviews safely', () async {
      const cafeId = '00000000-0000-0000-0000-000000000101';
      final ds = FakeCafeRemoteDataSource(
        cafes: <Map<String, dynamic>>[buildSamplePublishedCafeRow(id: cafeId)],
        attributionsByCafe: <String, List<Map<String, dynamic>>>{
          cafeId: <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 'attr-1',
              'cafe_id': cafeId,
              'source_type': 'vibora_editorial',
              'attribution_required': true,
              'attribution_label': 'Verified by VIBORA curators',
              'last_verified_at': '2026-12-07T00:00:00Z',
            },
          ],
        },
        reviewsByCafe: <String, List<Map<String, dynamic>>>{
          cafeId: <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 'rev-1',
              'cafe_id': cafeId,
              'user_id': 'user-1',
              'rating': 5,
              'title': 'Quiet morning sanctuary',
              'body':
                  'Super steady Wi-Fi and great Monsoon Malabar filter coffee.',
              'visit_mood': 'Work-Friendly',
              'created_at': '2026-12-07T09:15:00Z',
            },
          ],
        },
        publicProfiles: <String, Map<String, dynamic>>{
          'user-1': <String, dynamic>{
            'id': 'user-1',
            'display_name': 'Aarav M.',
          },
        },
      );

      final repo = SupabaseCafeRepository(remoteDataSource: ds);
      final cafe = await repo.fetchCafeById(cafeId);

      expect(cafe, isNotNull);
      expect(cafe!.sampleMenu.length, 2);
      expect(cafe.sampleMenu.first.name, 'Monsoon Malabar Pour Over');
      expect(cafe.whatToTry, <String>['Monsoon Malabar Pour Over']);
      expect(
        cafe.attributions.single.attributionLabel,
        'Verified by VIBORA curators',
      );
      expect(cafe.reviews.single.authorName, 'Aarav M.');
      expect(cafe.reviews.single.rating, 5.0);
    });

    test('findNearby invokes find_nearby_cafes RPC and handles results & errors cleanly', () async {
      final ds = FakeCafeRemoteDataSource(
        nearbyRows: <Map<String, dynamic>>[
          <String, dynamic>{
            'cafe_id': 'cafe-near-1',
            'name': 'Veranda Matcha Room',
            'slug': 'veranda-matcha-room',
            'cafe_type': 'neighbourhood_cafe',
            'budget_bracket': 'under_500',
            'editorial_summary': 'Calm garden matcha & espresso.',
            'verified_address': 'Pali Mala Road, Bandra West',
            'latitude': 19.0612,
            'longitude': 72.8285,
            'distance_km': 0.55,
            'vibora_rating_avg': 4.8,
            'vibora_review_count': 12,
            'station_slugs': <String>['bandra'],
            'station_names': <String>['Bandra'],
          },
          <String, dynamic>{
            'cafe_id': 'cafe-near-2',
            'name': 'Hill Road Espresso',
            'slug': 'hill-road-espresso',
            'cafe_type': 'independent_roastery',
            'budget_bracket': 'under_300',
            'editorial_summary': 'Quick morning espresso bar.',
            'verified_address': 'Hill Road, Bandra West',
            'latitude': 19.0551,
            'longitude': 72.8321,
            'distance_km': 0.35,
            'vibora_rating_avg': 4.2,
            'vibora_review_count': 4,
            'station_slugs': <String>['bandra'],
            'station_names': <String>['Bandra'],
          },
        ],
      );
      final repo = SupabaseCafeRepository(remoteDataSource: ds);

      final result = await repo.findNearby(
        const NearbySearchQuery(
          latitude: 19.054,
          longitude: 72.830,
          radiusKm: 3,
          sortOrder: NearbySortOrder.rating,
          foodTag: 'Matcha',
        ),
      );

      expect(ds.lastRpcRadiusMeters, 3000);
      expect(result.status, NearbySearchStatus.ready);
      expect(result.matches.length, 1);
      expect(result.matches.single.cafe.name, 'Veranda Matcha Room');
      expect(result.matches.single.distanceKm, 0.55);

      ds.errorToThrow = const SocketException('Offline');
      final errResult = await repo.findNearby(
        const NearbySearchQuery(
          latitude: 19.054,
          longitude: 72.830,
          radiusKm: 3,
        ),
      );
      expect(errResult.status, NearbySearchStatus.error);
      expect(errResult.matches, isEmpty);
    });

    test('findNearby hydrates approved sorted photos and preserves nearby cafes when photo lookup fails', () async {
      final ds = FakeCafeRemoteDataSource(
        nearbyRows: <Map<String, dynamic>>[
          <String, dynamic>{
            'cafe_id': 'cafe-bandra-1',
            'name': 'Subko Mary Lodge',
            'slug': 'subko-mary-lodge-bandra',
            'cafe_type': 'independent_roastery',
            'budget_bracket': null,
            'editorial_summary': 'Chapel Road roastery.',
            'distance_km': 0.40,
            'station_slugs': <String>['bandra'],
            'station_names': <String>['Bandra'],
          },
          <String, dynamic>{
            'cafe_id': 'cafe-bandra-2',
            'name': 'Veronicas Bandra',
            'slug': 'veronicas-bandra',
            'cafe_type': 'all_day_cafe',
            'budget_bracket': 'premium',
            'editorial_summary': 'Waroda Road all-day cafe.',
            'distance_km': 0.65,
            'station_slugs': <String>['bandra'],
            'station_names': <String>['Bandra'],
          },
        ],
        photosByCafe: <String, List<Map<String, dynamic>>>{
          'cafe-bandra-1': <Map<String, dynamic>>[
            <String, dynamic>{
              'storage_path': '/bandra/mary-lodge/unapproved.jpg',
              'caption': 'Hidden pending shot',
              'is_approved': false,
              'is_cover': true,
              'display_order': 0,
            },
            <String, dynamic>{
              'storage_path': 'bandra/mary-lodge/02-courtyard.jpg',
              'caption': 'Courtyard shot',
              'is_approved': true,
              'is_cover': false,
              'display_order': 1,
            },
            <String, dynamic>{
              'storage_path': '/bandra/mary-lodge/01-cover.jpg',
              'caption': 'Chapel Road entrance',
              'is_approved': true,
              'is_cover': true,
              'display_order': 5,
            },
          ],
          'cafe-bandra-2': <Map<String, dynamic>>[
            <String, dynamic>{
              'storage_path': 'bandra/veronicas/null-approved.jpg',
              'caption': 'Null approval ignored',
              'is_approved': null,
              'is_cover': true,
              'display_order': 1,
            },
          ],
        },
      );
      final repo = SupabaseCafeRepository(remoteDataSource: ds);

      final hydrated = await repo.findNearby(
        const NearbySearchQuery(
          latitude: 19.054,
          longitude: 72.830,
          radiusKm: 3,
        ),
      );

      expect(hydrated.status, NearbySearchStatus.ready);
      expect(ds.photoFetchCallCount, 1);
      expect(ds.lastPhotoLookupCafeIds, <String>[
        'cafe-bandra-1',
        'cafe-bandra-2',
      ]);
      expect(hydrated.matches.length, 2);

      // Cover photo sorts first; leading slashes stripped; unapproved ignored.
      final firstGallery = hydrated.matches[0].cafe.gallery;
      expect(firstGallery.length, 2);
      expect(firstGallery[0].caption, 'Chapel Road entrance');
      expect(
        firstGallery[0].imageUrl,
        'https://example.supabase.co/storage/v1/object/public/cafe-photos/bandra/mary-lodge/01-cover.jpg',
      );
      expect(firstGallery[1].caption, 'Courtyard shot');

      // Cafe with only null-approved row keeps empty fallback gallery.
      expect(hydrated.matches[1].cafe.gallery, isEmpty);

      // When photo lookup fails, nearby cafes still return ready with fallback.
      ds.photoErrorToThrow = const SocketException('Storage metadata unavailable');
      final fallbackResult = await repo.findNearby(
        const NearbySearchQuery(
          latitude: 19.054,
          longitude: 72.830,
          radiusKm: 3,
        ),
      );
      expect(fallbackResult.status, NearbySearchStatus.ready);
      expect(fallbackResult.matches.length, 2);
      expect(fallbackResult.matches[0].cafe.gallery, isEmpty);
      expect(fallbackResult.matches[1].cafe.gallery, isEmpty);

      // When no cafes are returned by RPC, photo lookup is skipped completely.
      final callsBeforeEmpty = ds.photoFetchCallCount;
      ds.nearbyRows = const <Map<String, dynamic>>[];
      ds.photoErrorToThrow = null;
      final emptyResult = await repo.findNearby(
        const NearbySearchQuery(
          latitude: 19.054,
          longitude: 72.830,
          radiusKm: 3,
        ),
      );
      expect(emptyResult.status, NearbySearchStatus.ready);
      expect(emptyResult.matches, isEmpty);
      expect(ds.photoFetchCallCount, callsBeforeEmpty);
    });

    test('propagates repository query errors as retryable AppExceptions without demo fallback', () async {
      final ds = FakeCafeRemoteDataSource(
        errorToThrow: const supabase.PostgrestException(
          message: 'timeout',
          code: '57014',
        ),
      );
      final repo = SupabaseCafeRepository(remoteDataSource: ds);

      await expectLater(
        repo.fetchCafes(),
        throwsA(
          isA<NetworkException>().having(
            (e) => e.isRetryable,
            'retryable',
            true,
          ),
        ),
      );
    });
  });

  group('SavedCafesRepository & Riverpod Cafe Providers', () {
    test('unconfigured Supabase uses DemoCafeRepository & DemoSavedCafesRepository', () async {
      final container = ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(
            const AppEnv(
              environment: AppEnvironment.development,
              supabaseUrl: 'https://your-project-ref.supabase.co',
              supabaseAnonKey: 'your-supabase-anon-public-key',
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(cafeRepositoryProvider), isA<DemoCafeRepository>());
      expect(
        container.read(savedCafesRepositoryProvider),
        isA<DemoSavedCafesRepository>(),
      );

      final savedCafes = await container.read(savedCafesProvider.future);
      expect(savedCafes.length, 2);
    });

    test('configured Supabase never falls back silently to demo cafes', () {
      final container = ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(
            const AppEnv(
              environment: AppEnvironment.development,
              supabaseUrl: 'https://vpsozhwqybjrmcqmwrah.supabase.co',
              supabaseAnonKey: 'public-anon-key-placeholder-for-test',
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      expect(() => container.read(cafeRepositoryProvider), throwsA(anything));
      expect(
        container.read(cafesProvider),
        isNot(isA<AsyncData<List<CafePreview>>>()),
      );
    });

    test('SupabaseSavedCafesRepository persists when authenticated and stays clean when guest', () async {
      final guestRepo = SupabaseSavedCafesRepository(
        remoteDataSource: _FakeSavedRemoteDataSource(userId: null),
      );
      expect(guestRepo.isCloudSynced, isFalse);
      expect(await guestRepo.fetchSavedCafeIds(), isEmpty);
      await guestRepo.saveCafe('cafe-1');
      expect(await guestRepo.fetchSavedCafeIds(), <String>{'cafe-1'});

      final authRepo = SupabaseSavedCafesRepository(
        remoteDataSource: _FakeSavedRemoteDataSource(
          userId: 'user-1',
          seedIds: <String>{'cafe-bandra-1'},
        ),
      );
      expect(authRepo.isCloudSynced, isTrue);
      expect(await authRepo.fetchSavedCafeIds(), <String>{'cafe-bandra-1'});
      await authRepo.removeSavedCafe('cafe-bandra-1');
      expect(await authRepo.fetchSavedCafeIds(), isEmpty);
    });
  });
}
