import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/env.dart';

class GeminiException implements Exception {
  GeminiException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// One message in a chat with the AI.
class ChatTurn {
  const ChatTurn(this.fromUser, this.text);
  final bool fromUser;
  final String text;
}

/// Calls the Gemini REST API directly. Returns null when no API key is set so
/// callers can show an offline fallback; throws [GeminiException] with a
/// readable message for everything else.
class GeminiService {
  static const _base = 'https://generativelanguage.googleapis.com/v1beta/models';

  /// Tried in order after the model named in .env (GEMINI_MODEL), if Google
  /// answers "model not found" because one was retired.
  static const _fallbackModels = ['gemini-3.8-flash', 'gemini-3.6-flash', 'gemini-3.5-flash-lite'];

  // ---------------------------------------------------------------- core

  /// Single prompt -> answer.
  Future<String?> ask(String prompt, {String? system}) => _generate([
    {
      'role': 'user',
      'parts': [
        {'text': prompt}
      ]
    }
  ], system: system);

  /// Multi-turn chat. Gemini wants the first turn to be the user's, so leading
  /// assistant turns (like a greeting) are dropped, and same-role neighbours are merged.
  Future<String?> chat(List<ChatTurn> turns, {String? system}) {
    final contents = <Map<String, dynamic>>[];
    for (final t in turns) {
      final role = t.fromUser ? 'user' : 'model';
      if (contents.isEmpty && role == 'model') continue;
      if (contents.isNotEmpty && contents.last['role'] == role) {
        (contents.last['parts'] as List).add({'text': t.text});
      } else {
        contents.add({
          'role': role,
          'parts': [
            {'text': t.text}
          ]
        });
      }
    }
    if (contents.isEmpty) return Future.value(null);
    return _generate(contents, system: system);
  }

  Future<String?> _generate(List<Map<String, dynamic>> contents, {String? system}) async {
    if (!Env.hasGemini) return null;

    final body = jsonEncode({
      if (system != null)
        'systemInstruction': {
          'parts': [
            {'text': system}
          ]
        },
      'contents': contents,
    });

    // Try the configured model first; if Google has retired it (404), try the next.
    final models = <String>{Env.geminiModel, ..._fallbackModels}.toList();
    Map<String, dynamic>? data;
    for (var i = 0; i < models.length; i++) {
      final res = await _post(models[i], body);
      Map<String, dynamic>? parsed;
      try {
        parsed = jsonDecode(res.body) as Map<String, dynamic>;
      } catch (_) {}
      if (res.statusCode == 404 && i < models.length - 1) continue;
      if (res.statusCode != 200) _throwFor(res.statusCode, parsed, models[i]);
      data = parsed;
      break;
    }

    final candidates = data?['candidates'];
    if (candidates is List && candidates.isNotEmpty && candidates.first is Map) {
      final content = (candidates.first as Map)['content'];
      final parts = content is Map ? content['parts'] : null;
      if (parts is List) {
        final text = parts
            .whereType<Map>()
            .where((p) => p['thought'] != true && p['text'] is String)
            .map((p) => p['text'] as String)
            .join();
        if (text.trim().isNotEmpty) return text.trim();
      }
    }
    throw GeminiException('The AI did not return an answer (it may have been blocked). Try rephrasing.');
  }

  Future<http.Response> _post(String model, String body) async {
    try {
      return await http
          .post(
        Uri.parse('$_base/$model:generateContent'),
        headers: {
          'Content-Type': 'application/json',
          'x-goog-api-key': Env.geminiApiKey,
        },
        body: body,
      )
          .timeout(const Duration(seconds: 60));
    } on TimeoutException {
      throw GeminiException('The AI took too long to answer. Please try again.');
    } catch (_) {
      throw GeminiException('Could not reach the AI service. Check your internet connection.');
    }
  }

  Never _throwFor(int code, Map<String, dynamic>? data, String model) {
    final apiMsg = (data?['error'] is Map) ? '${(data!['error'] as Map)['message']}' : '';
    switch (code) {
      case 400:
        if (apiMsg.toLowerCase().contains('api key')) {
          throw GeminiException('Your Gemini API key is not valid. Check GEMINI_API_KEY in .env.');
        }
        throw GeminiException('The AI rejected the request: $apiMsg');
      case 401:
      case 403:
        throw GeminiException(
            'The Gemini API key was not accepted. Check GEMINI_API_KEY in .env and that the Generative Language API is enabled for it.');
      case 404:
        throw GeminiException(
            'No available Gemini model worked (last tried "$model"). Set GEMINI_MODEL in .env to a current model.');
      case 429:
        throw GeminiException('Gemini quota reached. Wait a minute and try again.');
      default:
        throw GeminiException('AI error ($code). $apiMsg');
    }
  }

  // ------------------------------------------------------------- helpers

  /// null = the AI works; otherwise a readable description of the problem.
  Future<String?> check() async {
    if (!Env.hasGemini) return 'No GEMINI_API_KEY found in .env (or the app was not fully restarted).';
    try {
      final r = await ask('Reply with the single word: ok');
      return (r == null || r.isEmpty) ? 'The AI returned an empty answer.' : null;
    } on GeminiException catch (e) {
      return e.message;
    }
  }

  /// Housing scam check -> short risk assessment.
  Future<String?> checkListing(String listingText) => ask(
    listingText,
    system: 'You help students spot rental/hostel scams. Reply with: risk '
        'level (Low/Medium/High), flagged indicators with reasons, and '
        'safe next steps. Be concise and kind. You cannot verify a listing; '
        'say so, and advise visiting in person and never paying a deposit '
        'to someone not met.',
  );

  /// Syllabus text -> summary, grading breakdown and dates (ISO-8601).
  Future<String?> decodeSyllabus(String syllabusText) => ask(
    syllabusText,
    system: 'Summarise this course syllabus. List the grading breakdown and '
        'every dated deadline, one per line, exactly as "YYYY-MM-DD - item". '
        'Use the year stated in the syllabus; if none, assume the upcoming academic year.',
  );

  static const _wellbeingSystem =
      'You are Dormy, a warm, non-clinical companion for a student who has just '
      'arrived in a new city. Talk like a kind friend: short replies (2-5 '
      'sentences, under 100 words), plain language, no markdown, no bullet '
      'lists. Listen first and reflect how they feel. Offer at most one small, '
      'practical next step (water, a short walk, messaging someone they trust, '
      'the campus counselling service, a step on their checklist). Never '
      'diagnose and never give medical or medication advice. If the student '
      'mentions wanting to die, hurting themselves or being in danger, respond '
      'with care, encourage them to contact the crisis lines shown in the app '
      'or local emergency services right now and to reach someone they trust, '
      'and do not discuss methods. If asked about something unrelated, answer '
      'briefly and gently steer back.';

  /// One-off wellbeing reply (kept for simple callers).
  Future<String?> wellbeingReply(String selfReport) => ask(selfReport, system: _wellbeingSystem);

  /// Chat with the wellbeing companion.
  Future<String?> wellbeingChat(List<ChatTurn> turns) => chat(turns, system: _wellbeingSystem);
}