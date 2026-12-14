import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Reads runtime keys from `.env`. Blank values disable the related feature.
class Env {
  Env._();

  static String _get(String k) => dotenv.isInitialized ? (dotenv.env[k] ?? '') : '';

  static String get supabaseUrl => _get('SUPABASE_URL');
  static String get supabaseAnonKey => _get('SUPABASE_ANON_KEY');
  static String get geminiApiKey => _get('GEMINI_API_KEY');

  /// Model name; override with GEMINI_MODEL in .env when Google retires one.
  static String get geminiModel {
    final m = _get('GEMINI_MODEL').trim();
    return m.isEmpty ? 'gemini-3.6-flash' : m;
  }
  static bool get hasSupabase => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
  static bool get hasGemini => geminiApiKey.isNotEmpty;
}
