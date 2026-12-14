import 'package:flutter/services.dart';

class AssetUtils {
  AssetUtils._();

  static Future<Set<String>>? _assets;

  static Future<Set<String>> _load() => _assets ??= AssetManifest
      .loadFromAssetBundle(rootBundle)
      .then((m) => m.listAssets().toSet())
      .catchError((_) => <String>{});

  static Future<String?> firstExisting(Iterable<String> candidates) async {
    final all = await _load();
    for (final c in candidates) {
      if (all.contains(c)) return c;
    }
    return null;
  }
}