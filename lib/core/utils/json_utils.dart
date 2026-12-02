class JsonX {
  static String asString(Object? value, [String fallback = '']) {
    if (value == null) return fallback;
    if (value is String) return value;
    return value.toString();
  }

  static String? asStringOrNull(Object? value) {
    if (value == null) return null;
    if (value is String) return value.isEmpty ? null : value;
    return value.toString();
  }

  static int asInt(Object? value, [int fallback = 0]) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  static int? asIntOrNull(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static bool asBool(Object? value, [bool fallback = false]) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == '1') return true;
      if (normalized == 'false' || normalized == '0') return false;
    }
    return fallback;
  }

  static DateTime asDateTime(Object? value, {DateTime? fallback}) {
    if (value is DateTime) return value;
    final parsed = DateTime.tryParse(asString(value));
    return parsed ?? fallback ?? DateTime.now();
  }

  static DateTime? asDateTimeOrNull(Object? value) {
    if (value is DateTime) return value;
    return DateTime.tryParse(asString(value));
  }

  static List<int> asIntList(Object? value) {
    if (value is Iterable) {
      return value.map((item) => asInt(item)).toList();
    }
    return const <int>[];
  }
}
