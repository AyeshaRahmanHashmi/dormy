import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'constants.dart';

/// Reads runtime keys. Order: --dart-define / --dart-define-from-file first,
/// then an optional bundled `.env`. Blank values disable the related feature.
class Env {
  Env._();

  // Must be const literals; filled in at build time.
  static const _defined = <String, String>{
    'SUPABASE_URL': String.fromEnvironment('SUPABASE_URL'),
    'SUPABASE_ANON_KEY': String.fromEnvironment('SUPABASE_ANON_KEY'),
    'GEMINI_API_KEY': String.fromEnvironment('GEMINI_API_KEY'),
    'GEMINI_MODEL': String.fromEnvironment('GEMINI_MODEL'),
    'SUPPORT_EMAIL': String.fromEnvironment('SUPPORT_EMAIL'),
  };

  static String _get(String k) {
    var v = (_defined[k] ?? '').trim();
    if (v.isEmpty && dotenv.isInitialized) v = (dotenv.env[k] ?? '').trim();
    if (v.length >= 2 &&
        ((v.startsWith('"') && v.endsWith('"')) ||
            (v.startsWith("'") && v.endsWith("'")))) {
      v = v.substring(1, v.length - 1).trim();
    }
    return v;
  }

  static String get supabaseUrl => _get('SUPABASE_URL');
  static String get supabaseAnonKey => _get('SUPABASE_ANON_KEY');
  static String get geminiApiKey => _get('GEMINI_API_KEY');

  /// Model name; override with GEMINI_MODEL when Google retires one.
  static String get geminiModel {
    final m = _get('GEMINI_MODEL');
    return m.isEmpty ? 'gemini-3.8-flash' : m;
  }

  /// Where bug reports are emailed.
  static String get supportEmail {
    final e = _get('SUPPORT_EMAIL');
    return e.isEmpty ? Constants.supportEmail : e;
  }

  static bool get hasSupabase => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
  static bool get hasGemini => geminiApiKey.isNotEmpty;
}