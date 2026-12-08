import 'package:vibora/core/utils/json_parse_utils.dart';

/// Suburban railway corridor tag for network coverage metadata.
///
/// VIBORA uses corridors only to ensure complete Mumbai suburban coverage across
/// Western, Central, Harbour, and Trans-Harbour lines while treating each station
/// as its own independent neighbourhood entry point.
enum RailwayCorridor {
  western('Western'),
  central('Central'),
  harbour('Harbour'),
  transHarbour('Trans-Harbour');

  const RailwayCorridor(this.label);

  final String label;

  /// Parses Supabase `corridors` text values safely; returns `null` if unknown.
  static RailwayCorridor? tryParse(Object? raw) {
    final value = JsonParseUtils.asNullableString(raw)?.toLowerCase();
    return switch (value) {
      'western' => RailwayCorridor.western,
      'central' => RailwayCorridor.central,
      'harbour' => RailwayCorridor.harbour,
      'trans_harbour' ||
      'transharbour' ||
      'trans-harbour' => RailwayCorridor.transHarbour,
      _ => null,
    };
  }
}

/// Indicates whether a station already has a source-verified neighbourhood
/// storytelling dossier or is queued for local research.
enum StationResearchStatus {
  verifiedEditorial('Verified Neighbourhood Dossier'),
  pendingDossier('Research Dossier In Progress');

  const StationResearchStatus(this.label);

  final String label;

  /// Parses Supabase `research_status` safely, defaulting to [pendingDossier].
  static StationResearchStatus fromWire(Object? raw) {
    final value = JsonParseUtils.asNullableString(raw)?.toLowerCase();
    return switch (value) {
      'verified_editorial' ||
      'verifiededitorial' => StationResearchStatus.verifiedEditorial,
      _ => StationResearchStatus.pendingDossier,
    };
  }
}

/// Categories supported by verifiable local neighbourhood research.
enum NeighbourhoodKnownFor {
  architecture('Architecture'),
  heritage('Heritage'),
  streetCulture('Street Culture'),
  food('Food & Cafes'),
  beaches('Coastal & Seafront'),
  art('Art & Design'),
  nightlife('Evening Culture'),
  shopping('Markets & Shopping'),
  independentBusinesses('Independent Spaces'),
  nature('Parks & Ecology');

  const NeighbourhoodKnownFor(this.label);

  final String label;

  /// Parses Supabase `known_for` values safely; returns `null` if unknown.
  static NeighbourhoodKnownFor? tryParse(Object? raw) {
    final value = JsonParseUtils.asNullableString(raw)?.toLowerCase();
    return switch (value) {
      'architecture' => NeighbourhoodKnownFor.architecture,
      'heritage' => NeighbourhoodKnownFor.heritage,
      'street_culture' ||
      'streetculture' => NeighbourhoodKnownFor.streetCulture,
      'food' => NeighbourhoodKnownFor.food,
      'beaches' => NeighbourhoodKnownFor.beaches,
      'art' => NeighbourhoodKnownFor.art,
      'nightlife' => NeighbourhoodKnownFor.nightlife,
      'shopping' => NeighbourhoodKnownFor.shopping,
      'independent_businesses' ||
      'independentbusinesses' => NeighbourhoodKnownFor.independentBusinesses,
      'nature' => NeighbourhoodKnownFor.nature,
      _ => null,
    };
  }
}

/// Source-backed local fact shown inside a neighbourhood dossier.
class VerifiedFact {
  const VerifiedFact({
    required this.title,
    required this.detail,
    required this.category,
    required this.sourceName,
    required this.sourceUrl,
    required this.lastVerifiedDate,
  });

  /// Parses a verified fact item from Supabase `facts_json` safely.
  factory VerifiedFact.fromJson(Map<String, dynamic> json) {
    return VerifiedFact(
      title: JsonParseUtils.asString(json['title']),
      detail: JsonParseUtils.asString(json['detail']),
      category: JsonParseUtils.asString(
        json['category'],
        fallback: 'Local Fact',
      ),
      sourceName: JsonParseUtils.asString(
        json['source_name'] ?? json['sourceName'],
      ),
      sourceUrl: JsonParseUtils.asString(
        json['source_url'] ?? json['sourceUrl'],
      ),
      lastVerifiedDate: JsonParseUtils.asDateLabel(
        json['last_verified_date'] ?? json['lastVerifiedDate'],
      ),
    );
  }

  final String title;
  final String detail;
  final String category;
  final String sourceName;
  final String sourceUrl;
  final String lastVerifiedDate;
}

/// Distinct visual identity tokens assigned to each station's editorial page.
class NeighbourhoodPalette {
  const NeighbourhoodPalette({
    required this.heroBackgroundHex,
    required this.surfaceTintHex,
    required this.accentHex,
    required this.inkHex,
    required this.motifLabel,
  });

  /// Default palette used when remote palette tokens are missing or malformed.
  static const NeighbourhoodPalette fallback = NeighbourhoodPalette(
    heroBackgroundHex: 0xFFDCCBB5,
    surfaceTintHex: 0xFFF4ECE0,
    accentHex: 0xFF702638,
    inkHex: 0xFF211713,
    motifLabel: 'Editorial Plate',
  );

  /// Parses Supabase `palette_json` safely, handling `#RRGGBB` strings and ints.
  factory NeighbourhoodPalette.fromJson(Map<String, dynamic>? json) {
    if (json == null || json.isEmpty) {
      return fallback;
    }

    return NeighbourhoodPalette(
      heroBackgroundHex: JsonParseUtils.parseHexColor(
        json['heroBackgroundHex'] ?? json['hero_background_hex'],
        fallback: fallback.heroBackgroundHex,
      ),
      surfaceTintHex: JsonParseUtils.parseHexColor(
        json['surfaceTintHex'] ?? json['surface_tint_hex'],
        fallback: fallback.surfaceTintHex,
      ),
      accentHex: JsonParseUtils.parseHexColor(
        json['accentHex'] ?? json['accent_hex'],
        fallback: fallback.accentHex,
      ),
      inkHex: JsonParseUtils.parseHexColor(
        json['inkHex'] ?? json['ink_hex'],
        fallback: fallback.inkHex,
      ),
      motifLabel: JsonParseUtils.asString(
        json['motifLabel'] ?? json['motif_label'],
        fallback: fallback.motifLabel,
      ),
    );
  }

  final int heroBackgroundHex;
  final int surfaceTintHex;
  final int accentHex;
  final int inkHex;
  final String motifLabel;
}

/// Narrative chapters describing how a Mumbai neighbourhood evolved.
class NeighbourhoodStory {
  const NeighbourhoodStory({
    required this.development,
    required this.culturalPersonality,
    required this.architecturalCharacter,
    required this.famousStreetsAndLandmarks,
    required this.cafeCulture,
    required this.sourceNote,
    required this.lastVerifiedDate,
  });

  /// Parses a joined `neighbourhoods` row into a [NeighbourhoodStory], or
  /// returns `null` when no verified narrative text exists.
  static NeighbourhoodStory? fromSupabaseJson(Map<String, dynamic>? json) {
    if (json == null || json.isEmpty) {
      return null;
    }

    final development = JsonParseUtils.asString(
      json['story_development'] ?? json['development'],
    );
    final culture = JsonParseUtils.asString(
      json['story_culture'] ?? json['culturalPersonality'],
    );
    final architecture = JsonParseUtils.asString(
      json['story_architecture'] ?? json['architecturalCharacter'],
    );
    final landmarks = JsonParseUtils.asString(
      json['story_landmarks'] ?? json['famousStreetsAndLandmarks'],
    );
    final cafeCulture = JsonParseUtils.asString(
      json['story_cafe_culture'] ?? json['cafeCulture'],
    );

    if (development.isEmpty &&
        culture.isEmpty &&
        architecture.isEmpty &&
        landmarks.isEmpty &&
        cafeCulture.isEmpty) {
      return null;
    }

    return NeighbourhoodStory(
      development: development,
      culturalPersonality: culture,
      architecturalCharacter: architecture,
      famousStreetsAndLandmarks: landmarks,
      cafeCulture: cafeCulture,
      sourceNote: JsonParseUtils.asString(
        json['source_note'] ?? json['sourceNote'],
      ),
      lastVerifiedDate: JsonParseUtils.asDateLabel(
        json['last_verified_at'] ?? json['lastVerifiedDate'],
      ),
    );
  }

  final String development;
  final String culturalPersonality;
  final String architecturalCharacter;
  final String famousStreetsAndLandmarks;
  final String cafeCulture;
  final String sourceNote;
  final String lastVerifiedDate;
}

/// Independent domain entity representing a Mumbai suburban railway station
/// and its neighbourhood editorial identity.
class Station {
  const Station({
    required this.id,
    required this.name,
    required this.slug,
    required this.city,
    this.isActive = true,
    this.corridors = const <RailwayCorridor>[RailwayCorridor.western],
    this.editorialPersona = 'Mumbai Neighbourhood',
    this.tagline = 'Independent station discovery zone.',
    this.introduction = '',
    this.palette = NeighbourhoodPalette.fallback,
    this.story,
    this.facts = const <VerifiedFact>[],
    this.knownFor = const <NeighbourhoodKnownFor>[],
    this.researchStatus = StationResearchStatus.pendingDossier,
  });

  /// Parses minimal or full Supabase `stations` payloads (with optional joined
  /// `neighbourhoods` dossier data).
  factory Station.fromJson(Map<String, dynamic> json) {
    return Station.fromSupabaseJson(json);
  }

  /// Parses a Supabase `stations` row (optionally embedding `neighbourhoods`)
  /// into a domain [Station] without inventing missing verified facts.
  factory Station.fromSupabaseJson(Map<String, dynamic> json) {
    final parsedCorridors = <RailwayCorridor>[];
    final rawCorridors = json['corridors'];
    if (rawCorridors is List) {
      for (final item in rawCorridors) {
        final corridor = RailwayCorridor.tryParse(item);
        if (corridor != null && !parsedCorridors.contains(corridor)) {
          parsedCorridors.add(corridor);
        }
      }
    }

    final neighbourhood = JsonParseUtils.asFirstMap(
      json['neighbourhoods'] ?? json['neighbourhood'],
    );

    final knownForRaw = neighbourhood?['known_for'] ?? json['known_for'];
    final parsedKnownFor = <NeighbourhoodKnownFor>[];
    if (knownForRaw is List) {
      for (final item in knownForRaw) {
        final tag = NeighbourhoodKnownFor.tryParse(item);
        if (tag != null && !parsedKnownFor.contains(tag)) {
          parsedKnownFor.add(tag);
        }
      }
    }

    final rawFacts = JsonParseUtils.asMapList(
      neighbourhood?['facts_json'] ?? json['facts_json'],
    );
    final parsedFacts = <VerifiedFact>[];
    for (final factMap in rawFacts) {
      final fact = VerifiedFact.fromJson(factMap);
      if (fact.title.isNotEmpty && fact.detail.isNotEmpty) {
        parsedFacts.add(fact);
      }
    }

    return Station(
      id: JsonParseUtils.asString(json['id']),
      name: JsonParseUtils.asString(json['name']),
      slug: JsonParseUtils.asString(json['slug']),
      city: JsonParseUtils.asString(json['city'], fallback: 'Mumbai'),
      isActive: JsonParseUtils.asBool(json['is_active'], fallback: true),
      corridors: parsedCorridors.isEmpty
          ? const <RailwayCorridor>[RailwayCorridor.western]
          : List<RailwayCorridor>.unmodifiable(parsedCorridors),
      editorialPersona: JsonParseUtils.asString(
        json['editorial_persona'] ?? json['editorialPersona'],
        fallback: 'Mumbai Neighbourhood',
      ),
      tagline: JsonParseUtils.asString(
        json['tagline'],
        fallback: 'Independent station discovery zone.',
      ),
      introduction: JsonParseUtils.asString(json['introduction']),
      palette: NeighbourhoodPalette.fromJson(
        JsonParseUtils.asMap(json['palette_json'] ?? json['palette']),
      ),
      story: NeighbourhoodStory.fromSupabaseJson(neighbourhood),
      facts: List<VerifiedFact>.unmodifiable(parsedFacts),
      knownFor: List<NeighbourhoodKnownFor>.unmodifiable(parsedKnownFor),
      researchStatus: StationResearchStatus.fromWire(
        json['research_status'] ?? json['researchStatus'],
      ),
    );
  }

  final String id;
  final String name;
  final String slug;
  final String city;
  final bool isActive;
  final List<RailwayCorridor> corridors;

  /// Creative editorial persona (not an official civic nickname).
  final String editorialPersona;

  /// Editorial tagline (not an official station title).
  final String tagline;

  final String introduction;
  final NeighbourhoodPalette palette;
  final NeighbourhoodStory? story;
  final List<VerifiedFact> facts;
  final List<NeighbourhoodKnownFor> knownFor;
  final StationResearchStatus researchStatus;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'slug': slug,
      'city': city,
      'is_active': isActive,
    };
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Station &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            name == other.name &&
            slug == other.slug &&
            city == other.city &&
            isActive == other.isActive;
  }

  @override
  int get hashCode => Object.hash(id, name, slug, city, isActive);
}
