/// Defensive JSON and hex-colour parsing helpers for Supabase payloads.
abstract final class JsonParseUtils {
  /// Parses `#RRGGBB`, `#AARRGGBB`, `0xAARRGGBB`, or integer colours safely,
  /// returning [fallback] if null or malformed.
  static int parseHexColor(Object? raw, {required int fallback}) {
    if (raw is int) {
      return raw >= 0 && raw <= 0xFFFFFFFF ? raw : fallback;
    }

    if (raw is! String) {
      return fallback;
    }

    var normalized = raw.trim();
    if (normalized.isEmpty) {
      return fallback;
    }

    if (normalized.startsWith('#')) {
      normalized = normalized.substring(1);
    } else if (normalized.toLowerCase().startsWith('0x')) {
      normalized = normalized.substring(2);
    }

    if (normalized.length == 6) {
      normalized = 'FF$normalized';
    } else if (normalized.length != 8) {
      return fallback;
    }

    final parsed = int.tryParse(normalized, radix: 16);
    return parsed ?? fallback;
  }

  /// Returns a typed `Map<String, dynamic>` copy if [raw] is a map.
  static Map<String, dynamic>? asMap(Object? raw) {
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    if (raw is Map) {
      return raw.map(
        (key, value) => MapEntry<String, dynamic>(key.toString(), value),
      );
    }
    return null;
  }

  /// Extracts a single nested map from either a map or a non-empty PostgREST
  /// embedded relation list.
  static Map<String, dynamic>? asFirstMap(Object? raw) {
    final direct = asMap(raw);
    if (direct != null) {
      return direct;
    }
    if (raw is List && raw.isNotEmpty) {
      for (final item in raw) {
        final mapped = asMap(item);
        if (mapped != null) {
          return mapped;
        }
      }
    }
    return null;
  }

  /// Converts a raw JSON list into typed maps, ignoring malformed elements.
  static List<Map<String, dynamic>> asMapList(Object? raw) {
    if (raw is! List) {
      return const <Map<String, dynamic>>[];
    }
    final result = <Map<String, dynamic>>[];
    for (final item in raw) {
      final map = asMap(item);
      if (map != null) {
        result.add(map);
      }
    }
    return result;
  }

  /// Reads a trimmed string or returns [fallback] if null/empty.
  static String asString(Object? raw, {String fallback = ''}) {
    final value = asNullableString(raw);
    return value ?? fallback;
  }

  /// Reads a trimmed non-empty string, or `null` if missing/blank.
  static String? asNullableString(Object? raw) {
    if (raw is! String) {
      return null;
    }
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Reads a list of non-empty trimmed strings safely.
  static List<String> asStringList(Object? raw) {
    if (raw is! List) {
      return const <String>[];
    }
    final result = <String>[];
    for (final item in raw) {
      final str = asNullableString(item);
      if (str != null) {
        result.add(str);
      }
    }
    return result;
  }

  /// Reads a boolean safely with [fallback] for non-bool inputs.
  static bool asBool(Object? raw, {bool fallback = false}) {
    if (raw is bool) {
      return raw;
    }
    if (raw is String) {
      final lower = raw.trim().toLowerCase();
      if (lower == 'true') {
        return true;
      }
      if (lower == 'false') {
        return false;
      }
    }
    return fallback;
  }

  /// Reads an integer safely from ints, nums, or numeric strings.
  static int? asInt(Object? raw, {int? fallback}) {
    if (raw is int) {
      return raw;
    }
    if (raw is num) {
      return raw.isFinite ? raw.toInt() : fallback;
    }
    if (raw is String) {
      return int.tryParse(raw.trim()) ?? fallback;
    }
    return fallback;
  }

  /// Reads a finite double safely from nums or numeric strings.
  static double? asDouble(Object? raw, {double? fallback}) {
    if (raw is num) {
      final value = raw.toDouble();
      return value.isFinite ? value : fallback;
    }
    if (raw is String) {
      final parsed = double.tryParse(raw.trim());
      if (parsed != null && parsed.isFinite) {
        return parsed;
      }
    }
    return fallback;
  }

  /// Formats an ISO timestamp or date string into `YYYY-MM-DD` without
  /// inventing missing dates.
  static String asDateLabel(Object? raw) {
    final text = asNullableString(raw);
    if (text == null) {
      return '';
    }
    final parsed = DateTime.tryParse(text);
    if (parsed != null) {
      final year = parsed.year.toString().padLeft(4, '0');
      final month = parsed.month.toString().padLeft(2, '0');
      final day = parsed.day.toString().padLeft(2, '0');
      return '$year-$month-$day';
    }
    return text.length >= 10 && text[4] == '-' && text[7] == '-'
        ? text.substring(0, 10)
        : text;
  }
}
