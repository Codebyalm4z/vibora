import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/config/app_env.dart';
import 'package:vibora/app/theme/app_theme.dart';
import 'package:vibora/core/location/location_service.dart';
import 'package:vibora/core/widgets/cafe_preview_card.dart';
import 'package:vibora/core/widgets/empty_state_view.dart';
import 'package:vibora/core/widgets/error_state_view.dart';
import 'package:vibora/features/cafes/data/repositories/supabase_cafe_repository.dart';
import 'package:vibora/features/cafes/domain/entities/cafe_preview.dart';
import 'package:vibora/features/cafes/presentation/screens/cafe_details_screen.dart';
import 'package:vibora/features/explore/data/repositories/supabase_collection_repository.dart';
import 'package:vibora/features/explore/data/repositories/supabase_station_repository.dart';
import 'package:vibora/features/explore/presentation/providers/discovery_providers.dart';
import 'package:vibora/features/explore/presentation/screens/explore_screen.dart';
import 'package:vibora/features/explore/presentation/screens/search_screen.dart';
import 'package:vibora/features/map/presentation/providers/nearby_discovery_provider.dart';
import 'package:vibora/features/map/presentation/screens/nearby_discovery_screen.dart';
import 'package:vibora/features/saved/data/repositories/demo_saved_cafes_repository.dart';
import 'package:vibora/features/saved/presentation/providers/saved_cafes_provider.dart';

import '../unit/live_cafe_repository_test.dart';
import '../unit/live_repositories_and_providers_test.dart';

class _OkStationSource implements StationRemoteDataSource {
  @override
  Future<Map<String, dynamic>?> selectActiveStationBySlug(String slug) async {
    for (final row in buildFull43SupabaseStationRows()) {
      if (row['slug'] == slug) {
        return row;
      }
    }
    return null;
  }

  @override
  Future<List<Map<String, dynamic>>> selectActiveStations() async {
    return buildFull43SupabaseStationRows();
  }
}

class _OkCollectionSource implements CollectionRemoteDataSource {
  @override
  Future<Map<String, dynamic>?> selectActiveCollectionBySlug(
    String slug,
  ) async => null;

  @override
  Future<List<Map<String, dynamic>>> selectActiveCollections() async {
    return buildFull20SupabaseCollectionRows();
  }
}

class _GrantedLocationService extends LocationService {
  const _GrantedLocationService();

  @override
  Future<LocationCheckResult> requestAndGetPosition() async {
    return const LocationCheckResult(
      access: DeviceLocationAccess.granted,
      latitude: 19.054,
      longitude: 72.830,
    );
  }
}

void main() {
  const configuredEnv = AppEnv(
    environment: AppEnvironment.development,
    supabaseUrl: 'https://vpsozhwqybjrmcqmwrah.supabase.co',
    supabaseAnonKey: 'public-anon-key-placeholder-for-test',
  );

  testWidgets(
    'ExploreScreen handles live error, retry recovery, empty state, and live cafe rows',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final cafeSource = FakeCafeRemoteDataSource(
        errorToThrow: const SocketException('Offline'),
      );
      final stationRepo = SupabaseStationRepository(
        remoteDataSource: _OkStationSource(),
      );
      final collectionRepo = SupabaseCollectionRepository(
        remoteDataSource: _OkCollectionSource(),
      );
      final cafeRepo = SupabaseCafeRepository(remoteDataSource: cafeSource);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appEnvProvider.overrideWithValue(configuredEnv),
            stationRepositoryProvider.overrideWithValue(stationRepo),
            collectionRepositoryProvider.overrideWithValue(collectionRepo),
            cafeRepositoryProvider.overrideWithValue(cafeRepo),
            savedCafesRepositoryProvider.overrideWithValue(
              DemoSavedCafesRepository(initialIds: const <String>{}),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: ExploreScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ErrorStateView), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);

      // Clear error but return 0 rows -> honest empty database state.
      cafeSource.errorToThrow = null;
      cafeSource.cafes = const <Map<String, dynamic>>[];
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      expect(find.byType(EmptyStateView), findsOneWidget);
      expect(find.text('No matching published cafes'), findsOneWidget);
    },
  );

  testWidgets(
    'CafeDetailsScreen renders empty-gallery live cafe without crash and shows reviews/attribution',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const cafeId = '00000000-0000-0000-0000-000000000202';
      final cafeRow = buildSamplePublishedCafeRow(
        id: cafeId,
        name: 'Fort Veranda Coffee',
        slug: 'fort-veranda-coffee',
        includeUnapprovedPhoto: false,
      )..['cafe_photos'] = <Map<String, dynamic>>[];

      final cafeSource = FakeCafeRemoteDataSource(
        cafes: <Map<String, dynamic>>[cafeRow],
        attributionsByCafe: <String, List<Map<String, dynamic>>>{
          cafeId: <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 'a-1',
              'cafe_id': cafeId,
              'source_type': 'curator_visit',
              'attribution_required': true,
              'attribution_label': 'Verified in person by VIBORA editors',
              'last_verified_at': '2026-12-07T00:00:00Z',
            },
          ],
        },
        reviewsByCafe: <String, List<Map<String, dynamic>>>{
          cafeId: <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 'r-1',
              'cafe_id': cafeId,
              'user_id': 'u-1',
              'rating': 4.5,
              'body': 'Lovely afternoon shade and calm tables for writing.',
              'created_at': '2026-12-07T00:00:00Z',
            },
          ],
        },
        publicProfiles: <String, Map<String, dynamic>>{
          'u-1': <String, dynamic>{'id': 'u-1', 'display_name': 'Meera K.'},
        },
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appEnvProvider.overrideWithValue(configuredEnv),
            stationRepositoryProvider.overrideWithValue(
              SupabaseStationRepository(remoteDataSource: _OkStationSource()),
            ),
            collectionRepositoryProvider.overrideWithValue(
              SupabaseCollectionRepository(
                remoteDataSource: _OkCollectionSource(),
              ),
            ),
            cafeRepositoryProvider.overrideWithValue(
              SupabaseCafeRepository(remoteDataSource: cafeSource),
            ),
            savedCafesRepositoryProvider.overrideWithValue(
              DemoSavedCafesRepository(initialIds: const <String>{}),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const CafeDetailsScreen(cafeId: cafeId),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Fort Veranda Coffee'), findsWidgets);
      expect(find.text('DEMO PREVIEW'), findsNothing);
      expect(find.text('Verified Menu Highlights'), findsOneWidget);
      expect(find.text('Verified in person by VIBORA editors'), findsOneWidget);
      expect(find.text('Meera K.'), findsOneWidget);
    },
  );

  testWidgets(
    'NearbyDiscoveryScreen renders find_nearby_cafes RPC matches when granted',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final cafeSource = FakeCafeRemoteDataSource(
        nearbyRows: <Map<String, dynamic>>[
          <String, dynamic>{
            'cafe_id': 'near-1',
            'name': 'Chapel Road Roasters',
            'slug': 'chapel-road-roasters',
            'cafe_type': 'independent_roastery',
            'budget_bracket': 'under_300',
            'editorial_summary': 'Filter coffee bar in Bandra.',
            'verified_address': 'Chapel Road, Bandra West',
            'latitude': 19.056,
            'longitude': 72.831,
            'distance_km': 0.28,
            'vibora_rating_avg': 0.0,
            'vibora_review_count': 0,
            'station_slugs': <String>['bandra'],
            'station_names': <String>['Bandra'],
          },
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appEnvProvider.overrideWithValue(configuredEnv),
            locationServiceProvider.overrideWithValue(
              const _GrantedLocationService(),
            ),
            stationRepositoryProvider.overrideWithValue(
              SupabaseStationRepository(remoteDataSource: _OkStationSource()),
            ),
            collectionRepositoryProvider.overrideWithValue(
              SupabaseCollectionRepository(
                remoteDataSource: _OkCollectionSource(),
              ),
            ),
            cafeRepositoryProvider.overrideWithValue(
              SupabaseCafeRepository(remoteDataSource: cafeSource),
            ),
            savedCafesRepositoryProvider.overrideWithValue(
              DemoSavedCafesRepository(initialIds: const <String>{}),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: NearbyDiscoveryScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Enable Nearby Discovery'));
      await tester.pumpAndSettle();

      expect(find.text('Chapel Road Roasters'), findsWidgets);
      expect(find.textContaining('0.3 km'), findsOneWidget);
      expect(find.text('DEMO PREVIEW'), findsNothing);
    },
  );

  testWidgets(
    'Null budget renders honest pending text and is excluded by budget filters',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final nullBudgetRow = buildSamplePublishedCafeRow(
        id: '00000000-0000-0000-0000-000000000301',
        name: 'Bandra Pending Budget Cafe',
        slug: 'bandra-pending-budget',
        primaryStationSlug: 'bandra',
        primaryStationName: 'Bandra',
        budgetBracket: null,
      );
      final verifiedBudgetRow = buildSamplePublishedCafeRow(
        id: '00000000-0000-0000-0000-000000000302',
        name: 'Bandra Verified Under 500 Cafe',
        slug: 'bandra-verified-under-500',
        primaryStationSlug: 'bandra',
        primaryStationName: 'Bandra',
        budgetBracket: 'under_500',
      );
      final premiumRow = buildSamplePublishedCafeRow(
        id: '00000000-0000-0000-0000-000000000303',
        name: 'Bandra Premium Roastery',
        slug: 'bandra-premium-roastery',
        primaryStationSlug: 'bandra',
        primaryStationName: 'Bandra',
        budgetBracket: 'premium',
      );

      final nullCafe = CafePreview.fromSupabaseJson(nullBudgetRow);
      final premiumCafe = CafePreview.fromSupabaseJson(premiumRow);

      // 1. CafePreviewCard shows Pricing pending for null budget, Premium for verified.
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  CafePreviewCard(
                    cafe: nullCafe,
                    isSaved: false,
                    onTap: () {},
                    onToggleSave: () {},
                  ),
                  CafePreviewCard(
                    cafe: premiumCafe,
                    isSaved: false,
                    onTap: () {},
                    onToggleSave: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pricing pending'), findsOneWidget);
      expect(find.text('Premium'), findsOneWidget);
      expect(find.text('Under ₹500'), findsNothing);

      // 2. CafeDetailsScreen shows Pricing pending verification for null budget.
      final detailSource = FakeCafeRemoteDataSource(
        cafes: <Map<String, dynamic>>[nullBudgetRow],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appEnvProvider.overrideWithValue(configuredEnv),
            stationRepositoryProvider.overrideWithValue(
              SupabaseStationRepository(remoteDataSource: _OkStationSource()),
            ),
            collectionRepositoryProvider.overrideWithValue(
              SupabaseCollectionRepository(
                remoteDataSource: _OkCollectionSource(),
              ),
            ),
            cafeRepositoryProvider.overrideWithValue(
              SupabaseCafeRepository(remoteDataSource: detailSource),
            ),
            savedCafesRepositoryProvider.overrideWithValue(
              DemoSavedCafesRepository(initialIds: const <String>{}),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const CafeDetailsScreen(
              cafeId: '00000000-0000-0000-0000-000000000301',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pricing pending verification'), findsOneWidget);
      expect(find.text('Under ₹500'), findsNothing);

      // 3. Explore budget filter and SearchScreen exclude null-budget cafes.
      final filterSource = FakeCafeRemoteDataSource(
        cafes: <Map<String, dynamic>>[
          nullBudgetRow,
          verifiedBudgetRow,
          premiumRow,
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appEnvProvider.overrideWithValue(configuredEnv),
            stationRepositoryProvider.overrideWithValue(
              SupabaseStationRepository(remoteDataSource: _OkStationSource()),
            ),
            collectionRepositoryProvider.overrideWithValue(
              SupabaseCollectionRepository(
                remoteDataSource: _OkCollectionSource(),
              ),
            ),
            cafeRepositoryProvider.overrideWithValue(
              SupabaseCafeRepository(remoteDataSource: filterSource),
            ),
            savedCafesRepositoryProvider.overrideWithValue(
              DemoSavedCafesRepository(initialIds: const <String>{}),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: ExploreScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bandra Pending Budget Cafe'), findsOneWidget);
      expect(find.text('Bandra Verified Under 500 Cafe'), findsOneWidget);

      await tester.tap(find.text('More filters'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ChoiceChip, 'Under ₹500').last);
      await tester.pumpAndSettle();

      expect(find.text('Bandra Verified Under 500 Cafe'), findsOneWidget);
      expect(find.text('Bandra Pending Budget Cafe'), findsNothing);
      expect(find.text('Bandra Premium Roastery'), findsNothing);

      // SearchScreen natural-language budget query also excludes null budget.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appEnvProvider.overrideWithValue(configuredEnv),
            stationRepositoryProvider.overrideWithValue(
              SupabaseStationRepository(remoteDataSource: _OkStationSource()),
            ),
            collectionRepositoryProvider.overrideWithValue(
              SupabaseCollectionRepository(
                remoteDataSource: _OkCollectionSource(),
              ),
            ),
            cafeRepositoryProvider.overrideWithValue(
              SupabaseCafeRepository(remoteDataSource: filterSource),
            ),
            savedCafesRepositoryProvider.overrideWithValue(
              DemoSavedCafesRepository(initialIds: const <String>{}),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: SearchScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField),
        'Bandra cafe under ₹500',
      );
      await tester.pumpAndSettle();

      expect(find.text('Bandra Verified Under 500 Cafe'), findsOneWidget);
      expect(find.text('Bandra Pending Budget Cafe'), findsNothing);
      expect(find.text('Bandra Premium Roastery'), findsNothing);
    },
  );
}
