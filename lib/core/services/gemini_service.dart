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

/// Calls the Gemini REST API directly. Returns null when no API key is set so
/// callers can show an offline fallback; throws [GeminiException] with a
/// readable message for everything else.
class GeminiService {
  static const _base = 'https://generativelanguage.googleapis.com/v1beta/models';

  Future<String?> ask(String prompt, {String? system}) async {
    if (!Env.hasGemini) return null;

    final uri = Uri.parse('$_base/${Env.geminiModel}:generateContent');
    final body = jsonEncode({
      if (system != null)
        'systemInstruction': {
          'parts': [
            {'text': system}
          ]
        },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': prompt}
          ]
        }
      ],
    });

    http.Response res;
    try {
      res = await http
          .post(
        uri,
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

    Map<String, dynamic>? data;
    try {
      data = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {}

    if (res.statusCode != 200) {
      final apiMsg = (data?['error'] is Map) ? '${(data!['error'] as Map)['message']}' : '';
      switch (res.statusCode) {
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
              'Model "${Env.geminiModel}" was not found. Set GEMINI_MODEL in .env to a current model.');
        case 429:
          throw GeminiException('Gemini quota reached. Wait a minute and try again.');
        default:
          throw GeminiException('AI error (${res.statusCode}). $apiMsg');
      }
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

  /// Housing scam check -> short risk assessment.
  Future<String?> checkListing(String listingText) => ask(
    listingText,
    system: 'You help students spot rental/hostel scams. Reply with: risk '
        'level (Low/Medium/High), flagged indicators with reasons, and '
        'safe next steps. Be concise and kind.',
  );

  /// Syllabus text -> summary, grading breakdown and dates (ISO-8601).
  Future<String?> decodeSyllabus(String syllabusText) => ask(
    syllabusText,
    system: 'Summarise this course syllabus. List the grading breakdown and '
        'every dated deadline, one per line, exactly as "YYYY-MM-DD - item". '
        'Use the year stated in the syllabus; if none, assume the upcoming academic year.',
  );

  /// Gentle wellbeing reply. Never diagnose; encourage human support.
  Future<String?> wellbeingReply(String selfReport) => ask(
    selfReport,
    system: 'You are a supportive, non-clinical companion for a student in a '
        'new city. Never diagnose. Suggest small actions and encourage '
        'reaching out to people or support lines when distress is high.',
  );
}