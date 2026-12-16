import 'package:flutter_tts/flutter_tts.dart';

/// Text-to-speech for the phrasebook.
///
/// Many phones have no Urdu voice installed, which used to mean total silence.
/// Now we try Urdu first, then read the Roman-Urdu transliteration with a Hindi
/// or English voice (Hindi and Urdu sound the same when spoken).
class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.42);
    await _tts.awaitSpeakCompletion(false);
    _ready = true;
  }

  Future<bool> _has(String code) async {
    try {
      final r = await _tts.isLanguageAvailable(code);
      return r == true || r == 1;
    } catch (_) {
      return false;
    }
  }

  /// Speaks a phrase. Returns null on success, or a message to show the user.
  Future<String?> speakPhrase({String urdu = '', String roman = ''}) async {
    try {
      await _init();
      await _tts.stop();
      if (urdu.isNotEmpty && await _has('ur-PK')) {
        await _tts.setLanguage('ur-PK');
        await _tts.speak(urdu);
        return null;
      }
      if (roman.isNotEmpty) {
        for (final code in const ['hi-IN', 'en-IN', 'en-US', 'en-GB']) {
          if (await _has(code)) {
            await _tts.setLanguage(code);
            await _tts.speak(roman);
            return null;
          }
        }
      }
      return 'No text-to-speech voice found. Install one in your phone settings '
          '(Settings > General management > Text-to-speech) and try again.';
    } catch (_) {
      return 'Sound is not available on this device right now.';
    }
  }

  Future<void> speak(String text, {String locale = 'ur-PK'}) async {
    await _init();
    await _tts.setLanguage(locale);
    await _tts.speak(text);
  }

  Future<void> stop() => _tts.stop();
}