import 'package:vibora/features/explore/domain/entities/station.dart';

/// Repository abstraction for Mumbai suburban railway stations and their
/// associated neighbourhood storytelling dossiers.
abstract interface class StationRepository {
  /// Fetches all active Mumbai & MMR stations ordered for discovery.
  Future<List<Station>> fetchStations();

  /// Fetches a single active station and its neighbourhood dossier by [slug].
  Future<Station?> fetchStationBySlug(String slug);
}
