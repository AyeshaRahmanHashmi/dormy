import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../../shared/models/user_profile.dart';
import '../config/constants.dart';

/// Local-first persistence (profile + simple cache). Stores JSON strings so no
/// generated Hive adapters are needed.
class HiveService {
  late final Box<String> _profile;
  late final Box<String> _cache;

  Future<void> init() async {
    await Hive.initFlutter();
    _profile = await Hive.openBox<String>(Constants.profileBox);
    _cache = await Hive.openBox<String>(Constants.cacheBox);
  }

  UserProfile? readProfile() {
    final raw = _profile.get(Constants.profileKey);
    if (raw == null) return null;
    return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveProfile(UserProfile p) =>
      _profile.put(Constants.profileKey, jsonEncode(p.toJson()));

  Future<void> clearProfile() => _profile.delete(Constants.profileKey);

  String? cacheGet(String key) => _cache.get(key);
  Future<void> cachePut(String key, String value) => _cache.put(key, value);
}
