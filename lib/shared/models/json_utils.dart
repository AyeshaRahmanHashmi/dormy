/// Lenient JSON readers: several accepted key names, and values that may be
/// strings, numbers or lists. This keeps the app working when a data file uses
/// slightly different field names than the seed files.
class J {
  J._();

  static dynamic pick(Map<String, dynamic> j, List<String> keys) {
    for (final k in keys) {
      final v = j[k];
      if (v != null) return v;
    }
    final lower = {for (final e in j.entries) e.key.toLowerCase(): e.value};
    for (final k in keys) {
      final v = lower[k.toLowerCase()];
      if (v != null) return v;
    }
    return null;
  }

  static String str(Map<String, dynamic> j, List<String> keys, [String fallback = '']) {
    final v = pick(j, keys);
    if (v == null) return fallback;
    final s = v.toString().trim();
    return s.isEmpty ? fallback : s;
  }

  static String? strOrNull(Map<String, dynamic> j, List<String> keys) {
    final s = str(j, keys);
    return s.isEmpty ? null : s;
  }

  static double? dbl(Map<String, dynamic> j, List<String> keys) {
    final v = pick(j, keys);
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v.replaceAll(',', '').trim());
    return null;
  }

  static int? integer(Map<String, dynamic> j, List<String> keys) {
    final v = pick(j, keys);
    if (v is num) return v.toInt();
    if (v is String) {
      final m = RegExp(r'\d[\d,]*').firstMatch(v);
      if (m != null) return int.tryParse(m.group(0)!.replaceAll(',', ''));
    }
    return null;
  }

  static bool boolean(Map<String, dynamic> j, List<String> keys, [bool fallback = false]) {
    final v = pick(j, keys);
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) return const ['true', 'yes', '1', 'y'].contains(v.toLowerCase().trim());
    return fallback;
  }

  /// Accepts a list (of strings, numbers or {id: ...} objects) or a
  /// comma / semicolon / pipe separated string.
  static List<String> strList(Map<String, dynamic> j, List<String> keys) {
    final v = pick(j, keys);
    if (v is List) {
      return [
        for (final e in v)
          if (e is Map)
            (e['id'] ?? e['taskId'] ?? e['name'] ?? '').toString().trim()
          else
            e.toString().trim()
      ].where((s) => s.isNotEmpty).toList();
    }
    if (v is String) {
      return v.split(RegExp(r'[,;|]')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    }
    return const [];
  }

  static DateTime? date(Map<String, dynamic> j, List<String> keys) {
    final v = pick(j, keys);
    if (v is! String) return null;
    final d = DateTime.tryParse(v.trim());
    if (d == null) return null;
    return d.isUtc ? d.toLocal() : d;
  }

  static List<Map<String, dynamic>> mapList(Map<String, dynamic> j, List<String> keys) {
    final v = pick(j, keys);
    if (v is! List) return const [];
    return [for (final e in v) if (e is Map) Map<String, dynamic>.from(e)];
  }
}

/// Case/whitespace-insensitive id comparison.
bool sameId(String? a, String? b) {
  if (a == null || b == null) return false;
  return a.trim().toLowerCase() == b.trim().toLowerCase();
}