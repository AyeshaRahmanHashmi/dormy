import 'package:flutter_tts/flutter_tts.dart';

/// Text-to-speech for the phrasebook.
///
/// Many phones have no Urdu voice, so we try Urdu first, then read the
/// Roman-Urdu transliteration with a Hindi or English voice (Hindi and Urdu
/// sound the same when spoken). We ask the engine to switch language directly
/// instead of trusting isLanguageAvailable, which often lies on Samsung phones.
class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    try {
      final engines = await _tts.getEngines;
      if (engines is List) {
        final names = engines.map((e) => '$e').toList();
        if (names.contains('com.google.android.tts')) {
          await _tts.setEngine('com.google.android.tts');
        }
      }
    } catch (_) {}
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.42);
    _ready = true;
  }

  Future<bool> _setLang(String code) async {
    try {
      final r = await _tts.setLanguage(code);
      return r == 1 || r == true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _say(String text) async {
    try {
      final r = await _tts.speak(text);
      return r == 1 || r == true;
    } catch (_) {
      return false;
    }
  }

  /// Speaks a phrase. Returns null on success, or a message to show the user.
  Future<String?> speakPhrase({String urdu = '', String roman = ''}) async {
    try {
      await _init();
      await _tts.stop();
      if (urdu.isNotEmpty && await _setLang('ur-PK') && await _say(urdu)) {
        return null;
      }
      final text = roman.isNotEmpty ? roman : urdu;
      if (text.isNotEmpty) {
        for (final code in const ['hi-IN', 'en-IN', 'en-US', 'en-GB']) {
          if (await _setLang(code) && await _say(text)) return null;
        }
        // Last try: whatever voice the phone uses by default.
        if (await _say(text)) return null;
      }
      return 'No text-to-speech voice found. Install "Speech Services by Google" '
          'from the Play Store, then Settings > General management > '
          'Text-to-speech > preferred engine, and try again.';
    } catch (_) {
      return 'Sound is not available on this device right now.';
    }
  }

  Future<void> speak(String text, {String locale = 'ur-PK'}) async {
    await _init();
    await _setLang(locale);
    await _tts.speak(text);
  }

  Future<void> stop() => _tts.stop();
}