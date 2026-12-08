import 'package:flutter_test/flutter_test.dart';

import 'package:vibora/core/demo/demo_fixtures.dart';
import 'package:vibora/features/cafes/data/repositories/demo_cafe_repository.dart';
import 'package:vibora/features/cafes/domain/entities/cafe_preview.dart';
import 'package:vibora/features/cafes/domain/repositories/cafe_repository.dart';
import 'package:vibora/features/explore/domain/entities/station.dart';
import 'package:vibora/features/explore/domain/services/search_intent_parser.dart';

void main() {
  group('Mumbai Stations & Collections', () {
    test('covers Western, Central, Harbour, and Trans-Harbour stations', () {
      final names = DemoFixtures.stations.map((s) => s.name).toSet();
      const requiredStations = <String>[
        'Churchgate',
        'Marine Lines',
        'Lower Parel',
        'Dadar',
        'Bandra',
        'Khar Road',
        'Vile Parle',
        'Andheri',
        'Borivali',
        'CSMT',
        'Byculla',
        'Matunga',
        'Ghatkopar',
        'Kanjurmarg',
        'Thane',
        'Chembur',
        'Vashi',
        'Panvel',
        'Airoli',
      ];

      for (final stationName in requiredStations) {
        expect(names, contains(stationName));
      }

      for (final corridor in RailwayCorridor.values) {
        expect(
          DemoFixtures.stations.any((s) => s.corridors.contains(corridor)),
          isTrue,
        );
      }
    });

    test(
      'verified neighbourhood dossiers include sources and verified dates',
      () {
        final verifiedStations = DemoFixtures.stations.where(
          (s) => s.researchStatus == StationResearchStatus.verifiedEditorial,
        );

        expect(verifiedStations, isNotEmpty);
        for (final station in verifiedStations) {
          expect(station.story, isNotNull);
          expect(station.facts, isNotEmpty);
          for (final fact in station.facts) {
            expect(fact.sourceName, isNotEmpty);
            expect(fact.sourceUrl, startsWith('https://'));
            expect(fact.lastVerifiedDate, isNotEmpty);
          }
        }
      },
    );

    test('contains all 20 prioritized cafe discovery collections', () {
      expect(DemoFixtures.collections.length, equals(20));
      final names = DemoFixtures.collections.map((c) => c.name).toSet();
      expect(names, contains('Hidden Gems'));
      expect(names, contains('Date Night Worthy'));
      expect(names, contains('Viral This Week'));
      expect(names, contains('Work From Cafe'));
      expect(names, contains('Matcha Moments'));
      expect(names, contains('Under ₹300'));
      expect(names, contains('Under ₹500'));
      expect(names, contains('Independent Homegrown Cafes'));
    });

    test(
      'marks all demo cafes explicitly as demo previews without fake ratings',
      () {
        expect(DemoFixtures.demoCafes, isNotEmpty);
        for (final cafe in DemoFixtures.demoCafes) {
          expect(cafe.isDemoPreview, isTrue);
          expect(cafe.verifiedRating, isNull);
          expect(cafe.verifiedAddress, isNull);
          expect(cafe.openingHours, isNull);
        }
      },
    );
  });

  group('SearchIntentParser & DemoCafeRepository', () {
    test('extracts station, budget, and collections from natural query', () {
      final parsed = SearchIntentParser.parse(
        'Find me a cute cafe near Bandra under ₹500 for a first date',
        stations: DemoFixtures.stations,
      );

      expect(parsed.station?.slug, equals('bandra'));
      expect(parsed.budgetBracket, equals(BudgetBracket.under500));
      expect(parsed.collectionSlugs, contains('pretty-little-cafes'));
      expect(parsed.collectionSlugs, contains('date-night-worthy'));
    });

    test('nearby repository never fabricates fake nearby cafes', () async {
      const repo = DemoCafeRepository();
      final result = await repo.findNearby(
        const NearbySearchQuery(
          latitude: 19.054,
          longitude: 72.840,
          radiusKm: 3,
        ),
      );

      expect(result.status, equals(NearbySearchStatus.unconnectedProvider));
      expect(result.matches, isEmpty);
    });
  });
}
