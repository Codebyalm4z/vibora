import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/config/app_env.dart';
import 'package:vibora/app/theme/app_theme.dart';
import 'package:vibora/core/widgets/error_state_view.dart';
import 'package:vibora/features/explore/data/repositories/supabase_collection_repository.dart';
import 'package:vibora/features/explore/data/repositories/supabase_station_repository.dart';
import 'package:vibora/features/explore/presentation/providers/discovery_providers.dart';
import 'package:vibora/features/explore/presentation/screens/station_discovery_screen.dart';
import 'package:vibora/features/explore/presentation/screens/station_neighbourhood_screen.dart';
import 'package:vibora/features/moods/presentation/screens/moods_screen.dart';

import '../unit/live_repositories_and_providers_test.dart';

class _ToggleableStationDataSource implements StationRemoteDataSource {
  bool shouldFail = false;

  @override
  Future<List<Map<String, dynamic>>> selectActiveStations() async {
    if (shouldFail) {
      throw const SocketException('Network down');
    }
    return buildFull43SupabaseStationRows();
  }

  @override
  Future<Map<String, dynamic>?> selectActiveStationBySlug(String slug) async {
    if (shouldFail) {
      throw const SocketException('Network down');
    }
    for (final row in buildFull43SupabaseStationRows()) {
      if (row['slug'] == slug) {
        return row;
      }
    }
    return null;
  }
}

class _SuccessCollectionDataSource implements CollectionRemoteDataSource {
  @override
  Future<Map<String, dynamic>?> selectActiveCollectionBySlug(
    String slug,
  ) async {
    for (final row in buildFull20SupabaseCollectionRows()) {
      if (row['slug'] == slug) {
        return row;
      }
    }
    return null;
  }

  @override
  Future<List<Map<String, dynamic>>> selectActiveCollections() async {
    return buildFull20SupabaseCollectionRows();
  }
}

void main() {
  const configuredEnv = AppEnv(
    environment: AppEnvironment.development,
    supabaseUrl: 'https://vpsozhwqybjrmcqmwrah.supabase.co',
    supabaseAnonKey: 'public-anon-key-placeholder-for-test',
  );

  testWidgets(
    'StationDiscoveryScreen displays all 43 stations, corridors, and retryable error recovery',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final dataSource = _ToggleableStationDataSource()..shouldFail = true;
      final stationRepo = SupabaseStationRepository(
        remoteDataSource: dataSource,
      );
      final collectionRepo = SupabaseCollectionRepository(
        remoteDataSource: _SuccessCollectionDataSource(),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appEnvProvider.overrideWithValue(configuredEnv),
            stationRepositoryProvider.overrideWithValue(stationRepo),
            collectionRepositoryProvider.overrideWithValue(collectionRepo),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const StationDiscoveryScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Error state appears with Retry (never silently falls back to demo fixtures).
      expect(find.byType(ErrorStateView), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
      expect(find.text('43 Mumbai & MMR Stations'), findsNothing);

      // Recover network and tap Try Again.
      dataSource.shouldFail = false;
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorStateView), findsNothing);
      expect(find.text('43 Mumbai & MMR Stations'), findsOneWidget);
      expect(find.text('Trans-Harbour'), findsOneWidget);

      await tester.tap(find.text('Trans-Harbour'));
      await tester.pumpAndSettle();
      expect(find.text('Vashi'), findsOneWidget);
      expect(find.text('Churchgate'), findsNothing);
    },
  );

  testWidgets(
    'StationNeighbourhoodScreen renders verified dossier vs honest pending station',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final dataSource = _ToggleableStationDataSource();
      final stationRepo = SupabaseStationRepository(
        remoteDataSource: dataSource,
      );
      final collectionRepo = SupabaseCollectionRepository(
        remoteDataSource: _SuccessCollectionDataSource(),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appEnvProvider.overrideWithValue(configuredEnv),
            stationRepositoryProvider.overrideWithValue(stationRepo),
            collectionRepositoryProvider.overrideWithValue(collectionRepo),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const StationNeighbourhoodScreen(stationSlug: 'bandra'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('BANDRA'), findsOneWidget);
      expect(find.text('Bandra · Mumbai'), findsOneWidget);
      expect(find.text('Queen of the Suburbs'), findsOneWidget);
      expect(find.text('INTERESTING LOCAL FACTS'), findsOneWidget);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appEnvProvider.overrideWithValue(configuredEnv),
            stationRepositoryProvider.overrideWithValue(stationRepo),
            collectionRepositoryProvider.overrideWithValue(collectionRepo),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const StationNeighbourhoodScreen(stationSlug: 'airoli'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('AIROLI'), findsOneWidget);
      expect(
        find.text('Airoli Dossier Queued for Local Verification'),
        findsOneWidget,
      );
      expect(find.text('INTERESTING LOCAL FACTS'), findsNothing);
    },
  );

  testWidgets(
    'MoodsScreen renders all 20 discovery collections from live repository',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final stationRepo = SupabaseStationRepository(
        remoteDataSource: _ToggleableStationDataSource(),
      );
      final collectionRepo = SupabaseCollectionRepository(
        remoteDataSource: _SuccessCollectionDataSource(),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appEnvProvider.overrideWithValue(configuredEnv),
            stationRepositoryProvider.overrideWithValue(stationRepo),
            collectionRepositoryProvider.overrideWithValue(collectionRepo),
          ],
          child: MaterialApp(theme: AppTheme.light, home: const MoodsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('DISCOVERY ENGINE · 20 COLLECTIONS'), findsOneWidget);
      expect(find.text('Hidden Gems'), findsWidgets);
      expect(find.text('Under ₹300'), findsOneWidget);
      expect(find.text('Matcha Moments'), findsOneWidget);
    },
  );
}
