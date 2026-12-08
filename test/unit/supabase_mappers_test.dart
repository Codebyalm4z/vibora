import 'package:flutter_test/flutter_test.dart';

import 'package:vibora/core/utils/json_parse_utils.dart';
import 'package:vibora/features/cafes/domain/entities/cafe_preview.dart';
import 'package:vibora/features/explore/domain/entities/discovery_collection.dart';
import 'package:vibora/features/explore/domain/entities/station.dart';

void main() {
  group('JsonParseUtils.parseHexColor', () {
    test('parses #RRGGBB, #AARRGGBB, 0x formats, and integers safely', () {
      expect(
        JsonParseUtils.parseHexColor('#DCCBB5', fallback: 0xFF000000),
        0xFFDCCBB5,
      );
      expect(
        JsonParseUtils.parseHexColor('702638', fallback: 0xFF000000),
        0xFF702638,
      );
      expect(
        JsonParseUtils.parseHexColor('#80702638', fallback: 0xFF000000),
        0x80702638,
      );
      expect(
        JsonParseUtils.parseHexColor('0xFF344C3B', fallback: 0xFF000000),
        0xFF344C3B,
      );
      expect(
        JsonParseUtils.parseHexColor(0xFFA77B39, fallback: 0xFF000000),
        0xFFA77B39,
      );
    });

    test('falls back safely on null, blank, or invalid colour strings', () {
      const fallback = 0xFFDCCBB5;
      expect(JsonParseUtils.parseHexColor(null, fallback: fallback), fallback);
      expect(JsonParseUtils.parseHexColor('', fallback: fallback), fallback);
      expect(
        JsonParseUtils.parseHexColor('#ZZZZZZ', fallback: fallback),
        fallback,
      );
      expect(
        JsonParseUtils.parseHexColor('#1234', fallback: fallback),
        fallback,
      );
      expect(JsonParseUtils.parseHexColor(true, fallback: fallback), fallback);
    });
  });

  group('Station.fromSupabaseJson', () {
    test('maps full station with joined neighbourhood dossier cleanly', () {
      final station = Station.fromSupabaseJson(<String, dynamic>{
        'id': '11111111-1111-1111-1111-111111111111',
        'name': 'Bandra',
        'slug': 'bandra',
        'city': 'Mumbai',
        'corridors': <String>['western', 'harbour'],
        'editorial_persona': 'Queen of the Suburbs',
        'tagline': 'Heritage lanes and specialty coffee.',
        'introduction': 'Bridges old coastal Bombay with creative culture.',
        'palette_json': <String, dynamic>{
          'heroBackgroundHex': '#DCCBB5',
          'surfaceTintHex': '#F3E9DC',
          'accentHex': '#702638',
          'inkHex': '#211713',
          'motifLabel': 'Gaothan Veranda',
        },
        'research_status': 'verified_editorial',
        'is_active': true,
        'neighbourhoods': <Map<String, dynamic>>[
          <String, dynamic>{
            'story_development': 'Mahim Causeway connected Bandra in 1845.',
            'story_culture': 'Cosmopolitan suburban lanes.',
            'story_architecture': 'Heritage cottages with wooden verandahs.',
            'story_landmarks': 'Mount Mary Basilica and Bandra Fort.',
            'story_cafe_culture': 'Roasteries tucked inside quiet courtyards.',
            'known_for': <String>[
              'architecture',
              'street_culture',
              'independent_businesses',
            ],
            'facts_json': <Map<String, dynamic>>[
              <String, dynamic>{
                'title': 'Mahim Causeway Link (1845)',
                'detail': 'Linked Salsette Island to Mahim.',
                'category': 'Urban History',
                'source_name': 'Mumbai Heritage Records',
                'source_url': 'https://en.wikipedia.org/wiki/Bandra',
                'last_verified_date': '2026-12-07',
              },
            ],
            'source_note': 'Mumbai heritage records.',
            'last_verified_at': '2026-12-07T00:00:00Z',
          },
        ],
      });

      expect(station.name, 'Bandra');
      expect(station.corridors, <RailwayCorridor>[
        RailwayCorridor.western,
        RailwayCorridor.harbour,
      ]);
      expect(station.researchStatus, StationResearchStatus.verifiedEditorial);
      expect(station.palette.heroBackgroundHex, 0xFFDCCBB5);
      expect(station.palette.accentHex, 0xFF702638);
      expect(station.palette.motifLabel, 'Gaothan Veranda');
      expect(station.story, isNotNull);
      expect(station.story!.lastVerifiedDate, '2026-12-07');
      expect(station.knownFor, <NeighbourhoodKnownFor>[
        NeighbourhoodKnownFor.architecture,
        NeighbourhoodKnownFor.streetCulture,
        NeighbourhoodKnownFor.independentBusinesses,
      ]);
      expect(station.facts.length, 1);
      expect(station.facts.first.sourceName, 'Mumbai Heritage Records');
    });

    test('handles malformed hex, unknown enums, and null relations safely', () {
      final station = Station.fromSupabaseJson(<String, dynamic>{
        'id': 'st-pending',
        'name': 'Borivali',
        'slug': 'borivali',
        'city': null,
        'corridors': <dynamic>['trans_harbour', 'unknown_line', 42],
        'palette_json': <String, dynamic>{
          'heroBackgroundHex': 'not-a-color',
          'accentHex': null,
        },
        'research_status': 'unexpected_status',
        'neighbourhoods': null,
      });

      expect(station.city, 'Mumbai');
      expect(station.corridors, <RailwayCorridor>[
        RailwayCorridor.transHarbour,
      ]);
      expect(
        station.palette.heroBackgroundHex,
        NeighbourhoodPalette.fallback.heroBackgroundHex,
      );
      expect(station.researchStatus, StationResearchStatus.pendingDossier);
      expect(station.story, isNull);
      expect(station.facts, isEmpty);
      expect(station.knownFor, isEmpty);
    });
  });

  group('DiscoveryCollection.fromSupabaseJson', () {
    test('parses valid rows and falls back cleanly on unknown values', () {
      final valid = DiscoveryCollection.fromSupabaseJson(<String, dynamic>{
        'id': 'col-1',
        'name': 'Under ₹300',
        'slug': 'under-300',
        'eyebrow': 'Everyday Mumbai',
        'tagline': 'Great cups under ₹300.',
        'editorial_note': 'Honest neighbourhood prices.',
        'surface_hex': '#DCCBB5',
        'accent_hex': '#A52D45',
        'treatment': 'budget_bracket',
        'priority_order': 2,
      });

      expect(valid.treatment, CollectionTreatment.budgetBracket);
      expect(valid.surfaceHex, 0xFFDCCBB5);
      expect(valid.accentHex, 0xFFA52D45);
      expect(valid.priorityOrder, 2);

      final malformed = DiscoveryCollection.fromSupabaseJson(<String, dynamic>{
        'id': 'col-2',
        'name': 'Mystery',
        'slug': 'mystery',
        'surface_hex': 'invalid',
        'accent_hex': '',
        'treatment': 'unknown_treatment',
        'priority_order': -5,
      });

      expect(malformed.treatment, CollectionTreatment.moodTint);
      expect(malformed.surfaceHex, 0xFFF4ECE0);
      expect(malformed.accentHex, 0xFF702638);
      expect(malformed.priorityOrder, 99);
    });
  });

  group('CafePreview Supabase mappers', () {
    test('maps multi-station links, facilities, approved photos, and zero reviews safely', () {
      final cafe = CafePreview.fromSupabaseJson(<String, dynamic>{
        'id': 'cafe-1',
        'name': 'Subko Demo',
        'slug': 'subko-demo',
        'cafe_type': 'independent_roastery',
        'budget_bracket': 'premium',
        'food_categories': <String>['coffee', 'matcha', 'unknown_cat'],
        'editorial_summary': 'Specialty cacao & coffee roastery.',
        'verified_address': 'Chapel Road, Bandra West',
        'vibora_rating_avg': 0.0,
        'vibora_review_count': 0,
        'opening_hours_json': <String, dynamic>{
          'summary': '8:00 AM – 10:00 PM',
        },
        'cafe_station_links': <Map<String, dynamic>>[
          <String, dynamic>{
            'is_primary': false,
            'walking_minutes_verified': 12,
            'stations': <String, dynamic>{
              'id': 'st-khar',
              'slug': 'khar-road',
              'name': 'Khar Road',
            },
          },
          <String, dynamic>{
            'is_primary': true,
            'walking_minutes_verified': 8,
            'stations': <String, dynamic>{
              'id': 'st-bandra',
              'slug': 'bandra',
              'name': 'Bandra',
            },
          },
        ],
        'cafe_collection_links': <Map<String, dynamic>>[
          <String, dynamic>{
            'discovery_collections': <String, dynamic>{'slug': 'matcha-spots'},
          },
        ],
        'cafe_facilities': <String, dynamic>{
          'has_wifi': true,
          'has_charging_points': null,
          'quiet_seating': false,
          'pet_friendly': true,
          'seating_note': 'Courtyard + indoor loft tables.',
        },
        'cafe_menus': <Map<String, dynamic>>[
          <String, dynamic>{
            'is_active': true,
            'cafe_menu_items': <Map<String, dynamic>>[
              <String, dynamic>{
                'name': 'V60 Pour Over',
                'category': 'Coffee',
                'price_inr': 320,
                'is_signature': true,
                'notes': 'Single-estate Indian roast.',
              },
            ],
          },
        ],
        'cafe_photos': <Map<String, dynamic>>[
          <String, dynamic>{
            'caption': 'Hidden unapproved upload',
            'is_approved': false,
          },
          <String, dynamic>{
            'caption': 'Roasted beans bar',
            'attribution_text': 'VIBORA Editorial',
            'is_approved': true,
            'is_cover': true,
          },
        ],
        'public_cafe_attributions': <Map<String, dynamic>>[
          <String, dynamic>{
            'source_type': 'vibora_editorial',
            'attribution_required': true,
            'attribution_label': 'Verified by VIBORA curators',
            'last_verified_at': '2026-12-07T00:00:00Z',
          },
        ],
      });

      expect(cafe.isDemoPreview, isFalse);
      expect(cafe.stationSlug, 'bandra');
      expect(cafe.stationName, 'Bandra');
      expect(cafe.stationLinks.length, 2);
      expect(cafe.cafeType, CafeType.independentRoastery);
      expect(cafe.budgetBracket, BudgetBracket.premium);
      expect(cafe.foodCategories, <FoodDrinkCategory>[
        FoodDrinkCategory.coffee,
        FoodDrinkCategory.matcha,
      ]);
      expect(cafe.facilities, <CafeFacility>[
        CafeFacility.wifi,
        CafeFacility.petFriendly,
      ]);
      expect(cafe.sampleMenu.single.samplePriceLabel, '₹320');
      expect(cafe.whatToTry, <String>['V60 Pour Over']);
      expect(cafe.gallery.length, 1);
      expect(cafe.gallery.single.caption, 'Roasted beans bar');
      expect(cafe.verifiedRating, isNull);
      expect(cafe.verifiedReviewCount, isNull);
      expect(cafe.ratingSource, isNull);
      expect(cafe.openingHours, '8:00 AM – 10:00 PM');
      expect(
        cafe.attributions.single.attributionLabel,
        'Verified by VIBORA curators',
      );
    });

    test('maps find_nearby_cafes RPC rows without inventing null fields', () {
      final cafe = CafePreview.fromNearbyRpcJson(<String, dynamic>{
        'cafe_id': 'cafe-nearby-1',
        'name': 'Fort Espresso',
        'slug': 'fort-espresso',
        'cafe_type': 'neighbourhood_cafe',
        'budget_bracket': 'under_300',
        'editorial_summary': 'Calm morning filter coffee.',
        'verified_address': null,
        'latitude': 18.9322,
        'longitude': 72.8316,
        'distance_km': 0.42,
        'vibora_rating_avg': 4.6,
        'vibora_review_count': 14,
        'station_slugs': <String>['churchgate', 'csmt'],
        'station_names': <String>['Churchgate', 'CSMT'],
      });

      expect(cafe.id, 'cafe-nearby-1');
      expect(cafe.stationSlug, 'churchgate');
      expect(cafe.stationLinks.length, 2);
      expect(cafe.distanceKm, 0.42);
      expect(cafe.verifiedAddress, isNull);
      expect(cafe.verifiedRating, 4.6);
      expect(cafe.verifiedReviewCount, 14);
      expect(cafe.ratingSource, 'VIBORA Community');
      expect(cafe.isDemoPreview, isFalse);
    });

    test('keeps null or unknown budget_bracket as null without defaulting', () {
      expect(BudgetBracket.tryParse(null), isNull);
      expect(BudgetBracket.fromWire(null), isNull);
      expect(BudgetBracket.tryParse('luxury'), isNull);
      expect(BudgetBracket.tryParse('under_300'), BudgetBracket.under300);
      expect(BudgetBracket.tryParse('under_500'), BudgetBracket.under500);
      expect(BudgetBracket.tryParse('premium'), BudgetBracket.premium);

      final tableCafe = CafePreview.fromSupabaseJson(<String, dynamic>{
        'id': 'cafe-null-budget',
        'name': 'Unpriced Cafe',
        'slug': 'unpriced-cafe',
        'budget_bracket': null,
      });
      expect(tableCafe.budgetBracket, isNull);
      expect(tableCafe.samplePriceTier, isEmpty);

      final rpcCafe = CafePreview.fromNearbyRpcJson(<String, dynamic>{
        'cafe_id': 'cafe-nearby-null-budget',
        'name': 'Unpriced Nearby Cafe',
        'slug': 'unpriced-nearby-cafe',
        'budget_bracket': null,
        'station_slugs': <String>['bandra'],
        'station_names': <String>['Bandra'],
      });
      expect(rpcCafe.budgetBracket, isNull);
      expect(rpcCafe.samplePriceTier, isEmpty);
    });

    test('filters unapproved/null photos, sorts cover first then display_order, and strips leading slashes', () {
      String? resolveMock(String path) =>
          'https://example.supabase.co/storage/v1/object/public/cafe-photos/$path';

      final cafe = CafePreview.fromSupabaseJson(
        <String, dynamic>{
          'id': 'cafe-photo-sort',
          'name': 'Bandra Brew Lab',
          'slug': 'bandra-brew-lab',
          'cafe_photos': <Map<String, dynamic>>[
            <String, dynamic>{
              'storage_path': '/bandra/lab/03-food.jpg',
              'caption': 'Rejected unapproved photo',
              'is_approved': false,
              'is_cover': true,
              'display_order': 0,
            },
            <String, dynamic>{
              'storage_path': '/bandra/lab/04-null.jpg',
              'caption': 'Null approval status',
              'is_approved': null,
              'is_cover': false,
              'display_order': 0,
            },
            <String, dynamic>{
              'storage_path': 'bandra/lab/02-interior.jpg',
              'caption': 'Interior second',
              'is_approved': true,
              'is_cover': false,
              'display_order': 2,
            },
            <String, dynamic>{
              'storage_path': 'https://cdn.example.com/external-cover.jpg',
              'caption': 'Cover photo wins even with higher order',
              'is_approved': true,
              'is_cover': true,
              'display_order': 99,
            },
            <String, dynamic>{
              'storage_path': '//bandra/lab/01-counter.jpg',
              'caption': 'Counter first non-cover',
              'is_approved': true,
              'is_cover': false,
              'display_order': 1,
            },
          ],
        },
        resolvePhotoUrl: resolveMock,
      );

      expect(cafe.gallery.length, 3);
      expect(cafe.gallery[0].caption, 'Cover photo wins even with higher order');
      expect(
        cafe.gallery[0].imageUrl,
        'https://cdn.example.com/external-cover.jpg',
      );
      expect(cafe.gallery[1].caption, 'Counter first non-cover');
      expect(
        cafe.gallery[1].imageUrl,
        'https://example.supabase.co/storage/v1/object/public/cafe-photos/bandra/lab/01-counter.jpg',
      );
      expect(cafe.gallery[2].caption, 'Interior second');
      expect(
        cafe.gallery[2].imageUrl,
        'https://example.supabase.co/storage/v1/object/public/cafe-photos/bandra/lab/02-interior.jpg',
      );
    });

    test('hydrates approved sorted photos inside fromNearbyRpcJson while stripping leading slashes', () {
      String? resolveMock(String path) =>
          'https://example.supabase.co/storage/v1/object/public/cafe-photos/$path';

      final nearbyCafe = CafePreview.fromNearbyRpcJson(
        <String, dynamic>{
          'cafe_id': 'cafe-nearby-photos',
          'name': 'Chapel Road Roasters',
          'slug': 'chapel-road-roasters',
          'distance_km': 0.35,
          'station_slugs': <String>['bandra'],
          'station_names': <String>['Bandra'],
        },
        photos: <Map<String, dynamic>>[
          <String, dynamic>{
            'storage_path': '/bandra/chapel/pending.jpg',
            'caption': 'Pending cover',
            'is_approved': false,
            'is_cover': true,
            'display_order': 0,
          },
          <String, dynamic>{
            'storage_path': '/bandra/chapel/02-interior.jpg',
            'caption': 'Courtyard view',
            'is_approved': true,
            'is_cover': false,
            'display_order': 1,
          },
          <String, dynamic>{
            'storage_path': '/bandra/chapel/01-cover.jpg',
            'caption': 'Bungalow facade',
            'is_approved': true,
            'is_cover': true,
            'display_order': 3,
          },
        ],
        resolvePhotoUrl: resolveMock,
      );

      expect(nearbyCafe.gallery.length, 2);
      expect(nearbyCafe.gallery[0].caption, 'Bungalow facade');
      expect(
        nearbyCafe.gallery[0].imageUrl,
        'https://example.supabase.co/storage/v1/object/public/cafe-photos/bandra/chapel/01-cover.jpg',
      );
      expect(nearbyCafe.gallery[1].caption, 'Courtyard view');
      expect(
        nearbyCafe.gallery[1].imageUrl,
        'https://example.supabase.co/storage/v1/object/public/cafe-photos/bandra/chapel/02-interior.jpg',
      );
    });
  });
}
