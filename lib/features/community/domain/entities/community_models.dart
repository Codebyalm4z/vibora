import 'package:vibora/core/utils/json_parse_utils.dart';

/// Domain models preparing VIBORA for community-driven features.
///
/// No simulated reviews, ratings, or friend lists are shown until real
/// authenticated user content exists in the backend.
class CafeReview {
  const CafeReview({
    required this.id,
    required this.cafeId,
    required this.authorName,
    required this.rating,
    required this.body,
    required this.createdAtIso,
    this.title,
    this.visitMood,
  });

  /// Parses a published, unflagged `cafe_reviews` row safely.
  factory CafeReview.fromSupabaseJson(
    Map<String, dynamic> json, {
    String? authorNameOverride,
  }) {
    final fallbackAuthor = JsonParseUtils.asNullableString(authorNameOverride);
    return CafeReview(
      id: JsonParseUtils.asString(json['id']),
      cafeId: JsonParseUtils.asString(json['cafe_id']),
      authorName: fallbackAuthor ?? 'VIBORA Member',
      rating: JsonParseUtils.asDouble(json['rating'], fallback: 0) ?? 0,
      body: JsonParseUtils.asString(json['body']),
      createdAtIso: JsonParseUtils.asDateLabel(json['created_at']),
      title: JsonParseUtils.asNullableString(json['title']),
      visitMood: JsonParseUtils.asNullableString(json['visit_mood']),
    );
  }

  final String id;
  final String cafeId;
  final String authorName;
  final double rating;
  final String body;
  final String createdAtIso;
  final String? title;
  final String? visitMood;
}

class UserPhotoContribution {
  const UserPhotoContribution({
    required this.id,
    required this.cafeId,
    required this.contributorName,
    required this.imageUrl,
    required this.caption,
  });

  final String id;
  final String cafeId;
  final String contributorName;
  final String imageUrl;
  final String caption;
}

class PublicCafeList {
  const PublicCafeList({
    required this.id,
    required this.title,
    required this.curatorName,
    required this.stationFocus,
    required this.cafeIds,
  });

  final String id;
  final String title;
  final String curatorName;
  final String stationFocus;
  final List<String> cafeIds;
}

class CafeHoppingItinerary {
  const CafeHoppingItinerary({
    required this.id,
    required this.title,
    required this.stationSlug,
    required this.stopCafeIds,
    required this.notes,
  });

  final String id;
  final String title;
  final String stationSlug;
  final List<String> stopCafeIds;
  final String notes;
}
