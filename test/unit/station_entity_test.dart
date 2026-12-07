import 'package:flutter_test/flutter_test.dart';

import 'package:vibora/features/explore/domain/entities/station.dart';

void main() {
  group('Station', () {
    test('serializes and deserializes independent station fields', () {
      const station = Station(
        id: 'st-bandra',
        name: 'Bandra',
        slug: 'bandra',
        city: 'Mumbai',
      );

      final json = station.toJson();
      final decoded = Station.fromJson(json);

      expect(decoded, equals(station));
      expect(json.containsKey('line'), isFalse);
      expect(json.containsKey('latitude'), isFalse);
      expect(json.containsKey('longitude'), isFalse);
    });
  });
}
