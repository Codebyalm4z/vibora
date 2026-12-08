import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import 'package:vibora/app/config/app_env.dart';
import 'package:vibora/core/demo/demo_fixtures.dart';
import 'package:vibora/core/errors/app_exception.dart';
import 'package:vibora/features/explore/data/repositories/demo_collection_repository.dart';
import 'package:vibora/features/explore/data/repositories/demo_station_repository.dart';
import 'package:vibora/features/explore/data/repositories/supabase_collection_repository.dart';
import 'package:vibora/features/explore/data/repositories/supabase_station_repository.dart';
import 'package:vibora/features/explore/domain/entities/discovery_collection.dart';
import 'package:vibora/features/explore/domain/entities/station.dart';
import 'package:vibora/features/explore/domain/repositories/collection_repository.dart';
import 'package:vibora/features/explore/domain/repositories/station_repository.dart';
import 'package:vibora/features/explore/presentation/providers/discovery_providers.dart';

String _corridorToWire(RailwayCorridor corridor) {
  return switch (corridor) {
    RailwayCorridor.western => 'western',
    RailwayCorridor.central => 'central',
    RailwayCorridor.harbour => 'harbour',
    RailwayCorridor.transHarbour => 'trans_harbour',
  };
}

String _knownForToWire(NeighbourhoodKnownFor knownFor) {
  return switch (knownFor) {
    NeighbourhoodKnownFor.architecture => 'architecture',
    NeighbourhoodKnownFor.heritage => 'heritage',
    NeighbourhoodKnownFor.streetCulture => 'street_culture',
    NeighbourhoodKnownFor.food => 'food',
    NeighbourhoodKnownFor.beaches => 'beaches',
    NeighbourhoodKnownFor.art => 'art',
    NeighbourhoodKnownFor.nightlife => 'nightlife',
    NeighbourhoodKnownFor.shopping => 'shopping',
    NeighbourhoodKnownFor.independentBusinesses => 'independent_businesses',
    NeighbourhoodKnownFor.nature => 'nature',
  };
}

String _treatmentToWire(CollectionTreatment treatment) {
  return switch (treatment) {
    CollectionTreatment.editorialHero => 'editorial_hero',
    CollectionTreatment.moodTint => 'mood_tint',
    CollectionTreatment.budgetBracket => 'budget_bracket',
    CollectionTreatment.craftSpotlight => 'craft_spotlight',
  };
}

String _toHex(int value) =>
    '#${(value & 0x00FFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

List<Map<String, dynamic>> buildFull43SupabaseStationRows() {
  return DemoFixtures.stations
      .map((s) {
        final story = s.story;
        return <String, dynamic>{
          'id': s.id,
          'name': s.name,
          'slug': s.slug,
          'city': s.city,
          'municipality': s.city == 'Mumbai' ? 'BMC (Mumbai)' : s.city,
          'corridors': s.corridors.map(_corridorToWire).toList(),
          'editorial_persona': s.editorialPersona,
          'tagline': s.tagline,
          'introduction': s.introduction,
          'palette_json': <String, dynamic>{
            'heroBackgroundHex': _toHex(s.palette.heroBackgroundHex),
            'surfaceTintHex': _toHex(s.palette.surfaceTintHex),
            'accentHex': _toHex(s.palette.accentHex),
            'inkHex': _toHex(s.palette.inkHex),
            'motifLabel': s.palette.motifLabel,
          },
          'research_status':
              s.researchStatus == StationResearchStatus.verifiedEditorial
              ? 'verified_editorial'
              : 'pending_dossier',
          'is_active': true,
          'neighbourhoods': story == null
              ? <Map<String, dynamic>>[]
              : <Map<String, dynamic>>[
                  <String, dynamic>{
                    'id': 'nb-${s.slug}',
                    'station_id': s.id,
                    'name': s.name,
                    'slug': s.slug,
                    'story_development': story.development,
                    'story_culture': story.culturalPersonality,
                    'story_architecture': story.architecturalCharacter,
                    'story_landmarks': story.famousStreetsAndLandmarks,
                    'story_cafe_culture': story.cafeCulture,
                    'known_for': s.knownFor.map(_knownForToWire).toList(),
                    'facts_json': s.facts
                        .map(
                          (f) => <String, dynamic>{
                            'title': f.title,
                            'detail': f.detail,
                            'category': f.category,
                            'source_name': f.sourceName,
                            'source_url': f.sourceUrl,
                            'last_verified_date': f.lastVerifiedDate,
                          },
                        )
                        .toList(),
                    'source_note': story.sourceNote,
                    'last_verified_at': '${story.lastVerifiedDate}T00:00:00Z',
                    'is_active': true,
                  },
                ],
        };
      })
      .toList(growable: false);
}

List<Map<String, dynamic>> buildFull20SupabaseCollectionRows() {
  return DemoFixtures.collections
      .map(
        (c) => <String, dynamic>{
          'id': c.id,
          'name': c.name,
          'slug': c.slug,
          'eyebrow': c.eyebrow,
          'tagline': c.tagline,
          'editorial_note': c.editorialNote,
          'surface_hex': _toHex(c.surfaceHex),
          'accent_hex': _toHex(c.accentHex),
          'treatment': _treatmentToWire(c.treatment),
          'priority_order': c.priorityOrder,
          'is_active': true,
        },
      )
      .toList(growable: false);
}

class _FakeStationRemoteDataSource implements StationRemoteDataSource {
  _FakeStationRemoteDataSource({this.rows = const [], this.errorToThrow});

  final List<Map<String, dynamic>> rows;
  final Object? errorToThrow;

  @override
  Future<List<Map<String, dynamic>>> selectActiveStations() async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return rows;
  }

  @override
  Future<Map<String, dynamic>?> selectActiveStationBySlug(String slug) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    for (final row in rows) {
      if (row['slug'] == slug) {
        return row;
      }
    }
    return null;
  }
}

class _FakeCollectionRemoteDataSource implements CollectionRemoteDataSource {
  _FakeCollectionRemoteDataSource({this.rows = const [], this.errorToThrow});

  final List<Map<String, dynamic>> rows;
  final Object? errorToThrow;

  @override
  Future<List<Map<String, dynamic>>> selectActiveCollections() async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return rows;
  }

  @override
  Future<Map<String, dynamic>?> selectActiveCollectionBySlug(
    String slug,
  ) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    for (final row in rows) {
      if (row['slug'] == slug) {
        return row;
      }
    }
    return null;
  }
}

void main() {
  group('Supabase live repositories', () {
    test(
      'parses all 43 stations, 4 corridors, 16 verified & 27 pending dossiers',
      () async {
        final repo = SupabaseStationRepository(
          remoteDataSource: _FakeStationRemoteDataSource(
            rows: buildFull43SupabaseStationRows(),
          ),
        );

        final stations = await repo.fetchStations();
        final verified = stations
            .where(
              (s) =>
                  s.researchStatus == StationResearchStatus.verifiedEditorial,
            )
            .toList();
        final pending = stations
            .where(
              (s) => s.researchStatus == StationResearchStatus.pendingDossier,
            )
            .toList();

        expect(stations.length, 43);
        expect(verified.length, 16);
        expect(pending.length, 27);

        for (final corridor in RailwayCorridor.values) {
          expect(stations.any((s) => s.corridors.contains(corridor)), isTrue);
        }
        for (final s in verified) {
          expect(s.story, isNotNull);
          expect(s.facts, isNotEmpty);
        }
        for (final s in pending) {
          expect(s.story, isNull);
          expect(s.facts, isEmpty);
        }

        final bandra = await repo.fetchStationBySlug('bandra');
        expect(bandra?.story?.development, isNotEmpty);
        expect(bandra?.corridors, contains(RailwayCorridor.western));
        expect(bandra?.corridors, contains(RailwayCorridor.harbour));
      },
    );

    test('parses all 20 discovery collections from Supabase rows', () async {
      final repo = SupabaseCollectionRepository(
        remoteDataSource: _FakeCollectionRemoteDataSource(
          rows: buildFull20SupabaseCollectionRows(),
        ),
      );

      final collections = await repo.fetchCollections();

      expect(collections.length, 20);
      expect(collections.first.slug, 'hidden-gems');
      expect(
        collections.every((c) => c.surfaceHex != 0 && c.accentHex != 0),
        isTrue,
      );
    });

    test(
      'maps query errors to retryable AppException without demo fallback',
      () async {
        final failingStations = SupabaseStationRepository(
          remoteDataSource: _FakeStationRemoteDataSource(
            errorToThrow: const SocketException('Failed host lookup'),
          ),
        );
        final failingCollections = SupabaseCollectionRepository(
          remoteDataSource: _FakeCollectionRemoteDataSource(
            errorToThrow: const supabase.PostgrestException(
              message: 'statement timeout',
              code: '57014',
            ),
          ),
        );

        await expectLater(
          failingStations.fetchStations(),
          throwsA(
            isA<NetworkException>().having(
              (e) => e.isRetryable,
              'retryable',
              true,
            ),
          ),
        );

        await expectLater(
          failingCollections.fetchCollections(),
          throwsA(
            isA<NetworkException>().having(
              (e) => e.isRetryable,
              'retryable',
              true,
            ),
          ),
        );
      },
    );
  });

  group('Riverpod repository selection & data-source mode', () {
    test('unconfigured Supabase uses demo repositories without initializing client', () async {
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

      expect(
        container.read(discoveryDataSourceModeProvider),
        DiscoveryDataSourceMode.demoFixtures,
      );
      expect(
        container.read(stationRepositoryProvider),
        isA<DemoStationRepository>(),
      );
      expect(
        container.read(collectionRepositoryProvider),
        isA<DemoCollectionRepository>(),
      );

      final stations = await container.read(stationsProvider.future);
      final collections = await container.read(
        discoveryCollectionsProvider.future,
      );
      expect(stations.length, 43);
      expect(collections.length, 20);
    });

    test(
      'configured Supabase never silently falls back to demo repositories',
      () {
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

        expect(
          container.read(discoveryDataSourceModeProvider),
          DiscoveryDataSourceMode.liveSupabase,
        );

        // Since SupabaseBootstrap is not initialized in unit tests, accessing
        // the live repository must fail loudly with ConfigException rather than
        // returning DemoStationRepository or DemoCollectionRepository.
        expect(
          () => container.read(stationRepositoryProvider),
          throwsA(anything),
        );
        expect(
          () => container.read(collectionRepositoryProvider),
          throwsA(anything),
        );
        expect(
          container.read(stationsProvider),
          isNot(isA<AsyncData<List<Station>>>()),
        );
        expect(
          container.read(discoveryCollectionsProvider),
          isNot(isA<AsyncData<List<DiscoveryCollection>>>()),
        );
      },
    );

    test(
      'overridden live repositories power FutureProviders cleanly',
      () async {
        final StationRepository stationRepo = SupabaseStationRepository(
          remoteDataSource: _FakeStationRemoteDataSource(
            rows: buildFull43SupabaseStationRows(),
          ),
        );
        final CollectionRepository collectionRepo =
            SupabaseCollectionRepository(
              remoteDataSource: _FakeCollectionRemoteDataSource(
                rows: buildFull20SupabaseCollectionRows(),
              ),
            );

        final container = ProviderContainer(
          overrides: [
            appEnvProvider.overrideWithValue(
              const AppEnv(
                environment: AppEnvironment.development,
                supabaseUrl: 'https://vpsozhwqybjrmcqmwrah.supabase.co',
                supabaseAnonKey: 'public-anon-key-placeholder-for-test',
              ),
            ),
            stationRepositoryProvider.overrideWithValue(stationRepo),
            collectionRepositoryProvider.overrideWithValue(collectionRepo),
          ],
        );
        addTearDown(container.dispose);

        final stations = await container.read(stationsProvider.future);
        final collections = await container.read(
          discoveryCollectionsProvider.future,
        );
        final bandra = await container.read(
          stationDetailProvider('bandra').future,
        );

        expect(stations.length, 43);
        expect(collections.length, 20);
        expect(bandra?.name, 'Bandra');
        expect(bandra?.story, isNotNull);
      },
    );
  });
}
