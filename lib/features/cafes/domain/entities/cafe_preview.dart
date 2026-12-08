import 'package:vibora/core/utils/json_parse_utils.dart';
import 'package:vibora/features/community/domain/entities/community_models.dart';

/// Venue classification for filtering.
enum CafeType {
  independentRoastery('Independent & Roastery'),
  neighbourhoodCafe('Neighbourhood Cafe'),
  bakeryPatisserie('Bakery & Patisserie'),
  allDayCafe('All-Day Cafe');

  const CafeType(this.label);

  final String label;

  /// Parses Supabase `cafe_type` values safely with [neighbourhoodCafe] default.
  static CafeType fromWire(Object? raw) {
    final value = JsonParseUtils.asNullableString(raw)?.toLowerCase();
    return switch (value) {
      'independent_roastery' ||
      'independentroastery' => CafeType.independentRoastery,
      'bakery_patisserie' || 'bakerypatisserie' => CafeType.bakeryPatisserie,
      'all_day_cafe' || 'alldaycafe' => CafeType.allDayCafe,
      'neighbourhood_cafe' ||
      'neighbourhoodcafe' ||
      _ => CafeType.neighbourhoodCafe,
    };
  }
}

/// Budget bracket filters aligned to Gen-Z Mumbai cafe expectations.
enum BudgetBracket {
  under300('Under ₹300'),
  under500('Under ₹500'),
  premium('Premium');

  const BudgetBracket(this.label);

  final String label;

  /// Parses Supabase `budget_bracket` values safely without inventing defaults.
  static BudgetBracket? fromWire(Object? raw) {
    return tryParse(raw);
  }

  /// Parses a Supabase `budget_bracket` string or returns `null` if unknown.
  static BudgetBracket? tryParse(Object? raw) {
    final value = JsonParseUtils.asNullableString(raw)?.toLowerCase();
    return switch (value) {
      'under_300' || 'under300' => BudgetBracket.under300,
      'under_500' || 'under500' => BudgetBracket.under500,
      'premium' => BudgetBracket.premium,
      _ => null,
    };
  }
}

/// Food and drink discovery tags.
enum FoodDrinkCategory {
  coffee('Coffee'),
  matcha('Matcha'),
  coldBrew('Cold Brew'),
  desserts('Desserts'),
  brunch('Brunch'),
  breakfast('Breakfast');

  const FoodDrinkCategory(this.label);

  final String label;

  /// Parses Supabase `food_categories` values safely; returns `null` if unknown.
  static FoodDrinkCategory? tryParse(Object? raw) {
    final value = JsonParseUtils.asNullableString(raw)?.toLowerCase();
    return switch (value) {
      'coffee' => FoodDrinkCategory.coffee,
      'matcha' => FoodDrinkCategory.matcha,
      'cold_brew' || 'coldbrew' => FoodDrinkCategory.coldBrew,
      'desserts' => FoodDrinkCategory.desserts,
      'brunch' => FoodDrinkCategory.brunch,
      'breakfast' => FoodDrinkCategory.breakfast,
      _ => null,
    };
  }
}

/// Facility attributes displayed on cafe cards and detail sheets.
enum CafeFacility {
  wifi('Wi-Fi'),
  powerOutlets('Charging Points'),
  quietSeating('Quiet Seating'),
  outdoorTables('Outdoor Seating'),
  workTables('Work-Friendly Seating'),
  specialtyBrew('Specialty Brew'),
  petFriendly('Pet Friendly'),
  accessible('Step-Free Access');

  const CafeFacility(this.label);

  final String label;

  /// Maps a Supabase `cafe_facilities` row into active [CafeFacility] badges.
  ///
  /// Only explicit `true` flags are surfaced; `null` remains unverified.
  static List<CafeFacility> listFromSupabaseJson(Map<String, dynamic>? json) {
    if (json == null || json.isEmpty) {
      return const <CafeFacility>[];
    }

    final result = <CafeFacility>[];
    if (JsonParseUtils.asBool(json['has_wifi'])) {
      result.add(CafeFacility.wifi);
    }
    if (JsonParseUtils.asBool(json['has_charging_points'])) {
      result.add(CafeFacility.powerOutlets);
    }
    if (JsonParseUtils.asBool(json['quiet_seating'])) {
      result.add(CafeFacility.quietSeating);
    }
    if (JsonParseUtils.asBool(json['outdoor_seating'])) {
      result.add(CafeFacility.outdoorTables);
    }
    if (JsonParseUtils.asBool(json['work_friendly_seating'])) {
      result.add(CafeFacility.workTables);
    }
    if (JsonParseUtils.asBool(json['specialty_brew'])) {
      result.add(CafeFacility.specialtyBrew);
    }
    if (JsonParseUtils.asBool(json['pet_friendly'])) {
      result.add(CafeFacility.petFriendly);
    }
    if (JsonParseUtils.asBool(json['step_free_access'])) {
      result.add(CafeFacility.accessible);
    }
    return List<CafeFacility>.unmodifiable(result);
  }
}

/// Many-to-many connection between a cafe and a Mumbai railway station.
class CafeStationLink {
  const CafeStationLink({
    required this.stationId,
    required this.stationSlug,
    required this.stationName,
    this.isPrimary = false,
    this.walkingMinutesVerified,
    this.distanceMetersVerified,
  });

  /// Parses a `cafe_station_links` row with optional joined `stations` object.
  factory CafeStationLink.fromSupabaseJson(Map<String, dynamic> json) {
    final station = JsonParseUtils.asFirstMap(
      json['stations'] ?? json['station'],
    );
    return CafeStationLink(
      stationId: JsonParseUtils.asString(station?['id'] ?? json['station_id']),
      stationSlug: JsonParseUtils.asString(
        station?['slug'] ?? json['station_slug'],
      ),
      stationName: JsonParseUtils.asString(
        station?['name'] ?? json['station_name'],
      ),
      isPrimary: JsonParseUtils.asBool(json['is_primary']),
      walkingMinutesVerified: JsonParseUtils.asInt(
        json['walking_minutes_verified'],
      ),
      distanceMetersVerified: JsonParseUtils.asInt(
        json['distance_meters_verified'],
      ),
    );
  }

  final String stationId;
  final String stationSlug;
  final String stationName;
  final bool isPrimary;
  final int? walkingMinutesVerified;
  final int? distanceMetersVerified;
}

/// Public source attribution metadata exposed via `public_cafe_attributions`.
class CafeAttribution {
  const CafeAttribution({
    required this.sourceType,
    required this.attributionRequired,
    required this.attributionLabel,
    this.lastVerifiedDate = '',
  });

  /// Parses a row from `public.public_cafe_attributions` safely.
  factory CafeAttribution.fromSupabaseJson(Map<String, dynamic> json) {
    return CafeAttribution(
      sourceType: JsonParseUtils.asString(json['source_type']),
      attributionRequired: JsonParseUtils.asBool(json['attribution_required']),
      attributionLabel: JsonParseUtils.asString(json['attribution_label']),
      lastVerifiedDate: JsonParseUtils.asDateLabel(json['last_verified_at']),
    );
  }

  final String sourceType;
  final bool attributionRequired;
  final String attributionLabel;
  final String lastVerifiedDate;
}

/// Menu or illustrative preview item displayed in a cafe's menu section.
class SampleMenuItem {
  const SampleMenuItem({
    required this.name,
    required this.category,
    required this.samplePriceLabel,
    required this.note,
  });

  /// Parses a `cafe_menu_items` row without inventing missing prices.
  factory SampleMenuItem.fromSupabaseJson(Map<String, dynamic> json) {
    final priceInr = JsonParseUtils.asInt(json['price_inr']);
    final fallbackLabel = JsonParseUtils.asString(
      json['sample_price_label'],
      fallback: 'Price unavailable',
    );
    return SampleMenuItem(
      name: JsonParseUtils.asString(json['name']),
      category: JsonParseUtils.asString(json['category'], fallback: 'Menu'),
      samplePriceLabel: priceInr != null ? '₹$priceInr' : fallbackLabel,
      note: JsonParseUtils.asString(json['notes'] ?? json['note']),
    );
  }

  final String name;
  final String category;
  final String samplePriceLabel;
  final String note;
}

/// Visual plate specification for editorial gallery frames when no live photo
/// URL is attached yet.
class DemoGalleryPlate {
  const DemoGalleryPlate({
    required this.caption,
    required this.plateTitle,
    required this.toneHex,
    required this.accentHex,
    this.imageUrl,
  });

  /// Parses an approved `cafe_photos` row safely.
  factory DemoGalleryPlate.fromSupabasePhotoJson(
    Map<String, dynamic> json, {
    String? publicImageUrl,
  }) {
    return DemoGalleryPlate(
      caption: JsonParseUtils.asString(json['caption']),
      plateTitle: JsonParseUtils.asString(
        json['attribution_text'],
        fallback: 'VIBORA Gallery',
      ),
      toneHex: JsonParseUtils.parseHexColor(
        json['tone_hex'],
        fallback: 0xFFE3D5C1,
      ),
      accentHex: JsonParseUtils.parseHexColor(
        json['accent_hex'],
        fallback: 0xFF702638,
      ),
      imageUrl:
          publicImageUrl ?? JsonParseUtils.asNullableString(json['image_url']),
    );
  }

  final String caption;
  final String plateTitle;
  final int toneHex;
  final int accentHex;
  final String? imageUrl;
}

/// Cafe preview / venue model keeping verified data strictly separated from
/// clearly marked demo preview content.
class CafePreview {
  const CafePreview({
    required this.id,
    required this.name,
    required this.stationSlug,
    required this.stationName,
    required this.editorialSummary,
    required this.description,
    required this.moodSlugs,
    required this.facilities,
    required this.samplePriceTier,
    required this.samplePriceNote,
    required this.gallery,
    required this.sampleMenu,
    required this.seatingNote,
    this.slug = '',
    this.collectionSlugs = const <String>[],
    this.cafeType = CafeType.neighbourhoodCafe,
    this.budgetBracket,
    this.foodCategories = const <FoodDrinkCategory>[FoodDrinkCategory.coffee],
    this.whyPeopleLoveIt = '',
    this.bestSuitedFor = const <String>[],
    this.whatToTry = const <String>[],
    this.thingsToKnow = const <String>[],
    this.petPolicyNote = 'Pet policy pending venue verification',
    this.accessibilityNote = 'Accessibility details pending venue verification',
    this.verifiedAddress,
    this.verifiedRating,
    this.verifiedReviewCount,
    this.ratingSource,
    this.openingHours,
    this.officialWebsiteUrl,
    this.stationLinks = const <CafeStationLink>[],
    this.attributions = const <CafeAttribution>[],
    this.reviews = const <CafeReview>[],
    this.distanceKm,
    this.latitude,
    this.longitude,
    this.isFeatured = false,
    this.isDemoPreview = true,
  });

  /// Parses a Supabase `cafes` row (plus optional joined relations) into a
  /// live [CafePreview] with `isDemoPreview = false`.
  factory CafePreview.fromSupabaseJson(
    Map<String, dynamic> json, {
    String? Function(String storagePath)? resolvePhotoUrl,
    List<CafeAttribution>? attributionsOverride,
    List<CafeReview>? reviewsOverride,
  }) {
    final stationLinks = JsonParseUtils.asMapList(json['cafe_station_links'])
        .map(CafeStationLink.fromSupabaseJson)
        .where(
          (link) => link.stationSlug.isNotEmpty || link.stationId.isNotEmpty,
        )
        .toList(growable: false);

    CafeStationLink? primaryLink;
    for (final link in stationLinks) {
      if (link.isPrimary) {
        primaryLink = link;
        break;
      }
    }
    primaryLink ??= stationLinks.isNotEmpty ? stationLinks.first : null;

    final collectionSlugs = <String>[];
    for (final linkMap in JsonParseUtils.asMapList(
      json['cafe_collection_links'],
    )) {
      final colMap = JsonParseUtils.asFirstMap(
        linkMap['discovery_collections'] ?? linkMap['collection'],
      );
      final slug = JsonParseUtils.asNullableString(
        colMap?['slug'] ?? linkMap['collection_slug'],
      );
      if (slug != null && !collectionSlugs.contains(slug)) {
        collectionSlugs.add(slug);
      }
    }

    final foodCategories = <FoodDrinkCategory>[];
    final rawFood = json['food_categories'];
    if (rawFood is List) {
      for (final item in rawFood) {
        final parsed = FoodDrinkCategory.tryParse(item);
        if (parsed != null && !foodCategories.contains(parsed)) {
          foodCategories.add(parsed);
        }
      }
    }

    final facilitiesMap = JsonParseUtils.asFirstMap(json['cafe_facilities']);
    final facilities = CafeFacility.listFromSupabaseJson(facilitiesMap);

    final menuItems = <SampleMenuItem>[];
    final signatureItems = <String>[];
    for (final menuMap in JsonParseUtils.asMapList(json['cafe_menus'])) {
      if (!JsonParseUtils.asBool(menuMap['is_active'], fallback: true)) {
        continue;
      }
      final menuItemMaps = JsonParseUtils.asMapList(menuMap['cafe_menu_items']);
      menuItemMaps.sort((a, b) {
        final aOrder =
            JsonParseUtils.asInt(a['display_order'], fallback: 0) ?? 0;
        final bOrder =
            JsonParseUtils.asInt(b['display_order'], fallback: 0) ?? 0;
        return aOrder.compareTo(bOrder);
      });
      for (final itemMap in menuItemMaps) {
        if (!JsonParseUtils.asBool(itemMap['is_available'], fallback: true)) {
          continue;
        }
        final item = SampleMenuItem.fromSupabaseJson(itemMap);
        if (item.name.isNotEmpty) {
          menuItems.add(item);
          if (JsonParseUtils.asBool(itemMap['is_signature'])) {
            signatureItems.add(item.name);
          }
        }
      }
    }

    final gallery = _parseApprovedGallery(
      json['cafe_photos'],
      resolvePhotoUrl: resolvePhotoUrl,
    );

    final attributions =
        attributionsOverride ??
        JsonParseUtils.asMapList(json['public_cafe_attributions'])
            .map(CafeAttribution.fromSupabaseJson)
            .where((a) => a.attributionLabel.isNotEmpty)
            .toList(growable: false);

    final reviews =
        reviewsOverride ??
        JsonParseUtils.asMapList(json['cafe_reviews'])
            .where(
              (r) =>
                  JsonParseUtils.asBool(r['is_published'], fallback: true) &&
                  !JsonParseUtils.asBool(r['is_flagged'], fallback: false),
            )
            .map((r) => CafeReview.fromSupabaseJson(r))
            .where((r) => r.body.isNotEmpty)
            .toList(growable: false);

    final reviewCount =
        JsonParseUtils.asInt(json['vibora_review_count'], fallback: 0) ?? 0;
    final rawRating = JsonParseUtils.asDouble(json['vibora_rating_avg']);
    final hasReviews = reviewCount > 0 && rawRating != null;

    final budget = BudgetBracket.tryParse(json['budget_bracket']);

    return CafePreview(
      id: JsonParseUtils.asString(json['id']),
      slug: JsonParseUtils.asString(json['slug']),
      name: JsonParseUtils.asString(json['name']),
      stationSlug: primaryLink?.stationSlug ?? '',
      stationName: primaryLink?.stationName ?? 'Mumbai',
      editorialSummary: JsonParseUtils.asString(json['editorial_summary']),
      description: JsonParseUtils.asString(json['description']),
      moodSlugs: List<String>.unmodifiable(collectionSlugs),
      collectionSlugs: List<String>.unmodifiable(collectionSlugs),
      facilities: facilities,
      cafeType: CafeType.fromWire(json['cafe_type']),
      budgetBracket: budget,
      foodCategories: foodCategories.isEmpty
          ? const <FoodDrinkCategory>[FoodDrinkCategory.coffee]
          : List<FoodDrinkCategory>.unmodifiable(foodCategories),
      samplePriceTier: budget?.label ?? '',
      samplePriceNote: JsonParseUtils.asString(json['sample_price_note']),
      gallery: List<DemoGalleryPlate>.unmodifiable(gallery),
      sampleMenu: List<SampleMenuItem>.unmodifiable(menuItems),
      seatingNote: JsonParseUtils.asString(
        facilitiesMap?['seating_note'],
        fallback: 'Seating details pending venue verification.',
      ),
      whyPeopleLoveIt: JsonParseUtils.asString(json['why_people_love_it']),
      bestSuitedFor: List<String>.unmodifiable(
        JsonParseUtils.asStringList(json['best_suited_for']),
      ),
      whatToTry: List<String>.unmodifiable(signatureItems),
      thingsToKnow: List<String>.unmodifiable(
        JsonParseUtils.asStringList(json['things_to_know']),
      ),
      petPolicyNote: JsonParseUtils.asString(
        facilitiesMap?['pet_policy_note'],
        fallback: 'Pet policy pending venue verification',
      ),
      accessibilityNote: JsonParseUtils.asString(
        facilitiesMap?['accessibility_note'],
        fallback: 'Accessibility details pending venue verification',
      ),
      verifiedAddress: JsonParseUtils.asNullableString(
        json['verified_address'],
      ),
      verifiedRating: hasReviews ? rawRating : null,
      verifiedReviewCount: hasReviews ? reviewCount : null,
      ratingSource: hasReviews ? 'VIBORA Community' : null,
      openingHours: _parseOpeningHours(json['opening_hours_json']),
      officialWebsiteUrl: JsonParseUtils.asNullableString(
        json['official_website_url'],
      ),
      stationLinks: List<CafeStationLink>.unmodifiable(stationLinks),
      attributions: List<CafeAttribution>.unmodifiable(attributions),
      reviews: List<CafeReview>.unmodifiable(reviews),
      distanceKm: JsonParseUtils.asDouble(json['distance_km']),
      latitude: JsonParseUtils.asDouble(json['latitude']),
      longitude: JsonParseUtils.asDouble(json['longitude']),
      isFeatured: JsonParseUtils.asBool(json['is_featured']),
      isDemoPreview: false,
    );
  }

  /// Parses one row returned by `public.find_nearby_cafes` PostGIS RPC safely.
  factory CafePreview.fromNearbyRpcJson(
    Map<String, dynamic> json, {
    List<Map<String, dynamic>>? photos,
    String? Function(String storagePath)? resolvePhotoUrl,
  }) {
    final stationSlugs = JsonParseUtils.asStringList(json['station_slugs']);
    final stationNames = JsonParseUtils.asStringList(json['station_names']);

    final links = <CafeStationLink>[];
    for (var i = 0; i < stationSlugs.length; i++) {
      final name = i < stationNames.length ? stationNames[i] : stationSlugs[i];
      links.add(
        CafeStationLink(
          stationId: '',
          stationSlug: stationSlugs[i],
          stationName: name,
          isPrimary: i == 0,
        ),
      );
    }

    final reviewCount =
        JsonParseUtils.asInt(json['vibora_review_count'], fallback: 0) ?? 0;
    final rawRating = JsonParseUtils.asDouble(json['vibora_rating_avg']);
    final hasReviews = reviewCount > 0 && rawRating != null;
    final budget = BudgetBracket.tryParse(json['budget_bracket']);
    final gallery = _parseApprovedGallery(
      photos ?? json['cafe_photos'],
      resolvePhotoUrl: resolvePhotoUrl,
    );

    return CafePreview(
      id: JsonParseUtils.asString(json['cafe_id'] ?? json['id']),
      slug: JsonParseUtils.asString(json['slug']),
      name: JsonParseUtils.asString(json['name']),
      stationSlug: stationSlugs.isNotEmpty ? stationSlugs.first : '',
      stationName: stationNames.isNotEmpty ? stationNames.first : 'Mumbai',
      editorialSummary: JsonParseUtils.asString(json['editorial_summary']),
      description: JsonParseUtils.asString(json['editorial_summary']),
      moodSlugs: const <String>[],
      facilities: const <CafeFacility>[],
      cafeType: CafeType.fromWire(json['cafe_type']),
      budgetBracket: budget,
      samplePriceTier: budget?.label ?? '',
      samplePriceNote: '',
      gallery: List<DemoGalleryPlate>.unmodifiable(gallery),
      sampleMenu: const <SampleMenuItem>[],
      seatingNote: 'Seating details pending venue verification.',
      verifiedAddress: JsonParseUtils.asNullableString(
        json['verified_address'],
      ),
      verifiedRating: hasReviews ? rawRating : null,
      verifiedReviewCount: hasReviews ? reviewCount : null,
      ratingSource: hasReviews ? 'VIBORA Community' : null,
      stationLinks: List<CafeStationLink>.unmodifiable(links),
      distanceKm: JsonParseUtils.asDouble(json['distance_km']),
      latitude: JsonParseUtils.asDouble(json['latitude']),
      longitude: JsonParseUtils.asDouble(json['longitude']),
      isDemoPreview: false,
    );
  }

  static List<DemoGalleryPlate> _parseApprovedGallery(
    Object? rawPhotos, {
    String? Function(String storagePath)? resolvePhotoUrl,
  }) {
    final photoMaps = JsonParseUtils.asMapList(rawPhotos)
        .where((p) => JsonParseUtils.asBool(p['is_approved'], fallback: false))
        .toList();
    photoMaps.sort((a, b) {
      final aCover = JsonParseUtils.asBool(a['is_cover']) ? 0 : 1;
      final bCover = JsonParseUtils.asBool(b['is_cover']) ? 0 : 1;
      if (aCover != bCover) {
        return aCover.compareTo(bCover);
      }
      final aOrder = JsonParseUtils.asInt(a['display_order'], fallback: 0) ?? 0;
      final bOrder = JsonParseUtils.asInt(b['display_order'], fallback: 0) ?? 0;
      return aOrder.compareTo(bOrder);
    });
    return photoMaps
        .map((photoMap) {
          final storagePath = JsonParseUtils.asNullableString(
            photoMap['storage_path'],
          );
          final resolvedUrl = _resolveGalleryImageUrl(
            storagePath,
            resolvePhotoUrl: resolvePhotoUrl,
          );
          return DemoGalleryPlate.fromSupabasePhotoJson(
            photoMap,
            publicImageUrl: resolvedUrl,
          );
        })
        .toList(growable: false);
  }

  static String? _resolveGalleryImageUrl(
    String? storagePath, {
    String? Function(String storagePath)? resolvePhotoUrl,
  }) {
    if (storagePath == null) {
      return null;
    }
    final trimmed = storagePath.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final normalized = trimmed.replaceFirst(RegExp(r'^/+'), '');
    if (normalized.isEmpty) {
      return null;
    }
    return resolvePhotoUrl?.call(normalized);
  }

  static String? _parseOpeningHours(Object? raw) {
    final direct = JsonParseUtils.asNullableString(raw);
    if (direct != null) {
      return direct;
    }
    final map = JsonParseUtils.asMap(raw);
    if (map == null || map.isEmpty) {
      return null;
    }
    final summary = JsonParseUtils.asNullableString(map['summary']);
    if (summary != null) {
      return summary;
    }
    final weekdayText = JsonParseUtils.asStringList(map['weekday_text']);
    if (weekdayText.isNotEmpty) {
      return weekdayText.join(' · ');
    }
    return null;
  }

  final String id;
  final String slug;
  final String name;
  final String stationSlug;
  final String stationName;
  final String editorialSummary;
  final String description;
  final List<String> moodSlugs;
  final List<String> collectionSlugs;
  final List<CafeFacility> facilities;
  final CafeType cafeType;
  final BudgetBracket? budgetBracket;
  final List<FoodDrinkCategory> foodCategories;
  final String samplePriceTier;
  final String samplePriceNote;
  final List<DemoGalleryPlate> gallery;
  final List<SampleMenuItem> sampleMenu;
  final String seatingNote;

  // Editorial guidance & transparent verification fields
  final String whyPeopleLoveIt;
  final List<String> bestSuitedFor;
  final List<String> whatToTry;
  final List<String> thingsToKnow;
  final String petPolicyNote;
  final String accessibilityNote;

  // Strictly populated only when real verified third-party/database data exists
  final String? verifiedAddress;
  final double? verifiedRating;
  final int? verifiedReviewCount;
  final String? ratingSource;
  final String? openingHours;
  final String? officialWebsiteUrl;

  final List<CafeStationLink> stationLinks;
  final List<CafeAttribution> attributions;
  final List<CafeReview> reviews;
  final double? distanceKm;
  final double? latitude;
  final double? longitude;

  final bool isFeatured;
  final bool isDemoPreview;

  /// Returns `true` if this cafe connects to [slug] via its primary station or
  /// any linked Mumbai suburban station.
  bool matchesStationSlug(String slug) {
    if (stationSlug == slug) {
      return true;
    }
    for (final link in stationLinks) {
      if (link.stationSlug == slug) {
        return true;
      }
    }
    return false;
  }

  /// Creates an updated copy preserving existing fields while optionally
  /// attaching detail-only provenance or community reviews.
  CafePreview copyWith({
    List<CafeAttribution>? attributions,
    List<CafeReview>? reviews,
  }) {
    return CafePreview(
      id: id,
      slug: slug,
      name: name,
      stationSlug: stationSlug,
      stationName: stationName,
      editorialSummary: editorialSummary,
      description: description,
      moodSlugs: moodSlugs,
      collectionSlugs: collectionSlugs,
      facilities: facilities,
      cafeType: cafeType,
      budgetBracket: budgetBracket,
      foodCategories: foodCategories,
      samplePriceTier: samplePriceTier,
      samplePriceNote: samplePriceNote,
      gallery: gallery,
      sampleMenu: sampleMenu,
      seatingNote: seatingNote,
      whyPeopleLoveIt: whyPeopleLoveIt,
      bestSuitedFor: bestSuitedFor,
      whatToTry: whatToTry,
      thingsToKnow: thingsToKnow,
      petPolicyNote: petPolicyNote,
      accessibilityNote: accessibilityNote,
      verifiedAddress: verifiedAddress,
      verifiedRating: verifiedRating,
      verifiedReviewCount: verifiedReviewCount,
      ratingSource: ratingSource,
      openingHours: openingHours,
      officialWebsiteUrl: officialWebsiteUrl,
      stationLinks: stationLinks,
      attributions: attributions ?? this.attributions,
      reviews: reviews ?? this.reviews,
      distanceKm: distanceKm,
      latitude: latitude,
      longitude: longitude,
      isFeatured: isFeatured,
      isDemoPreview: isDemoPreview,
    );
  }
}
