import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env.dart';
import '../../shared/models/user_profile.dart';

/// Optional cloud backup. The app is local-first, so every call is a safe
/// no-op when Supabase keys are not configured.
class SupabaseService {
  bool _ready = false;
  bool get isReady => _ready;

  Future<void> init() async {
    if (!Env.hasSupabase) return;
    await Supabase.initialize(url: Env.supabaseUrl, anonKey: Env.supabaseAnonKey);
    _ready = true;
  }

  SupabaseClient? get _client => _ready ? Supabase.instance.client : null;

  /// Upserts the profile row (table `profiles`, primary key `user_id`).
  Future<void> backupProfile(UserProfile profile) async {
    final client = _client;
    if (client == null) return;
    var user = client.auth.currentUser;
    user ??= (await client.auth.signInAnonymously()).user;
    if (user == null) return;
    await client.from('profiles').upsert({
      'user_id': user.id,
      ...profile.toJson(),
    });
  }
}
