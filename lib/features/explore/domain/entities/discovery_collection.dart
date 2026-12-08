import 'package:vibora/core/utils/json_parse_utils.dart';

/// Visual presentation style for a discovery collection so categories do not
/// render as identical uniform chips.
enum CollectionTreatment {
  editorialHero,
  moodTint,
  budgetBracket,
  craftSpotlight;

  /// Parses Supabase `treatment` values safely with [moodTint] fallback.
  static CollectionTreatment fromWire(Object? raw) {
    final value = JsonParseUtils.asNullableString(raw)?.toLowerCase();
    return switch (value) {
      'editorial_hero' || 'editorialhero' => CollectionTreatment.editorialHero,
      'budget_bracket' || 'budgetbracket' => CollectionTreatment.budgetBracket,
      'craft_spotlight' ||
      'craftspotlight' => CollectionTreatment.craftSpotlight,
      'mood_tint' || 'moodtint' || _ => CollectionTreatment.moodTint,
    };
  }
}

/// Curated cafe discovery category / collection in VIBORA.
class DiscoveryCollection {
  const DiscoveryCollection({
    required this.id,
    required this.name,
    required this.slug,
    required this.eyebrow,
    required this.tagline,
    required this.editorialNote,
    required this.surfaceHex,
    required this.accentHex,
    required this.treatment,
    this.priorityOrder = 99,
  });

  /// Parses a Supabase `discovery_collections` row safely.
  factory DiscoveryCollection.fromSupabaseJson(Map<String, dynamic> json) {
    final parsedPriority =
        JsonParseUtils.asInt(
          json['priority_order'] ?? json['priorityOrder'],
          fallback: 99,
        ) ??
        99;

    return DiscoveryCollection(
      id: JsonParseUtils.asString(json['id']),
      name: JsonParseUtils.asString(json['name']),
      slug: JsonParseUtils.asString(json['slug']),
      eyebrow: JsonParseUtils.asString(
        json['eyebrow'],
        fallback: 'Curated Collection',
      ),
      tagline: JsonParseUtils.asString(json['tagline']),
      editorialNote: JsonParseUtils.asString(
        json['editorial_note'] ?? json['editorialNote'],
      ),
      surfaceHex: JsonParseUtils.parseHexColor(
        json['surface_hex'] ?? json['surfaceHex'],
        fallback: 0xFFF4ECE0,
      ),
      accentHex: JsonParseUtils.parseHexColor(
        json['accent_hex'] ?? json['accentHex'],
        fallback: 0xFF702638,
      ),
      treatment: CollectionTreatment.fromWire(json['treatment']),
      priorityOrder: parsedPriority > 0 ? parsedPriority : 99,
    );
  }

  final String id;
  final String name;
  final String slug;
  final String eyebrow;
  final String tagline;
  final String editorialNote;
  final int surfaceHex;
  final int accentHex;
  final CollectionTreatment treatment;
  final int priorityOrder;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DiscoveryCollection &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            slug == other.slug;
  }

  @override
  int get hashCode => Object.hash(id, slug);
}
