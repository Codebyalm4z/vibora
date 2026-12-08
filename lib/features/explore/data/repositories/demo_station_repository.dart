import 'package:vibora/core/demo/demo_fixtures.dart';
import 'package:vibora/features/explore/domain/entities/station.dart';
import 'package:vibora/features/explore/domain/repositories/station_repository.dart';

/// Demo-only [StationRepository] used when Supabase is not configured.
class DemoStationRepository implements StationRepository {
  const DemoStationRepository();

  @override
  Future<List<Station>> fetchStations() async {
    return DemoFixtures.stations;
  }

  @override
  Future<Station?> fetchStationBySlug(String slug) async {
    return DemoFixtures.stationBySlug(slug);
  }
}
