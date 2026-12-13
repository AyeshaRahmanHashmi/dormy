import 'package:google_generative_ai/google_generative_ai.dart';

import '../config/constants.dart';
import '../config/env.dart';

/// Thin wrapper around Gemini. Returns null when no API key is configured so
/// callers can show an offline fallback.
class GeminiService {
  GenerativeModel? _model(String? system) {
    if (!Env.hasGemini) return null;
    return GenerativeModel(
      model: Constants.geminiModel,
      apiKey: Env.geminiApiKey,
      systemInstruction: system == null ? null : Content.system(system),
    );
  }

  Future<String?> ask(String prompt, {String? system}) async {
    final model = _model(system);
    if (model == null) return null;
    final res = await model.generateContent([Content.text(prompt)]);
    return res.text;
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
            'every dated deadline as "YYYY-MM-DD - item".',
      );

  /// Gentle wellbeing reply. Never diagnose; encourage human support.
  Future<String?> wellbeingReply(String selfReport) => ask(
        selfReport,
        system: 'You are a supportive, non-clinical companion for a student in a '
            'new city. Never diagnose. Suggest small actions and encourage '
            'reaching out to people or support lines when distress is high.',
      );
}
