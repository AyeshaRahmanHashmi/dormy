import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Reads runtime keys from `.env`. Blank values disable the related feature.
class Env {
  Env._();

  static String _get(String k) => dotenv.isInitialized ? (dotenv.env[k] ?? '') : '';

  static String get supabaseUrl => _get('SUPABASE_URL');
  static String get supabaseAnonKey => _get('SUPABASE_ANON_KEY');
  static String get geminiApiKey => _get('GEMINI_API_KEY');

  /// Where bug reports are emailed. Set SUPPORT_EMAIL in .env.
  static String get supportEmail {
    final e = _get('SUPPORT_EMAIL').trim();
    return e.isEmpty ? 'ayesha.7002.r@gmail.com' : e;
  }
  /// Model name; override with GEMINI_MODEL in .env when Google retires one.
  static String get geminiModel {
    final m = _get('GEMINI_MODEL').trim();
    return m.isEmpty ? 'gemini-3.6-flash' : m;
  }
  static bool get hasSupabase => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
  static bool get hasGemini => geminiApiKey.isNotEmpty;
}
