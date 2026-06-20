// lib/services/tts_service.dart
import 'package:flutter_tts/flutter_tts.dart';

/// Manages text-to-speech narration for the KOOKA! story world.
///
/// Supports two languages:
///   - Bahasa Malaysia (ms-MY) — male voice for authentic Malay pronunciation
///   - English (en-US) — clear female voice
///
/// Both voices are tuned for young learners: slow rate, natural pitch,
/// and loud volume so every syllable is easy to follow.
///
/// Usage:
///   final tts = TtsService();
///   await tts.speak('Hello', language: 'en');
///   await tts.speak('Helo', language: 'bm');
class TtsService {
  final FlutterTts _tts;

  TtsService() : _tts = FlutterTts();

  bool _isSpeaking = false;
  bool get isSpeaking => _isSpeaking;

  /// Speaks the given [text] in the specified [language].
  ///
  /// [language] must be 'en' (English) or 'bm' (Bahasa Malaysia).
  /// Strips `{curly}` highlight markers from the text before speaking.
  Future<void> speak(String text, {required String language}) async {
    final cleanText = text.replaceAll(RegExp(r'\{(\w+)\}'), r'$1');

    try {
      if (language == 'en') {
        // ── English: clear female voice ─────────────────────────────────────
        await _tts.setLanguage('en-US');
        try {
          await _tts.setVoice({'name': 'en-us-x-sfg#female_1-local'});
        } catch (_) {
          // Fall back to system default if the specific voice isn't available.
        }
      } else {
        // ── Bahasa Malaysia: male voice for proper Malay sebutan ────────────
        await _tts.setLanguage('ms-MY');
        try {
          // iOS male Malay voice (Ammar) — natural Malay pronunciation.
          // Falls back to system default on Android / other platforms.
          await _tts.setVoice({'name': 'ms-my-x-amm#male_1-local'});
        } catch (_) {
          // If the male voice isn't available, the system default ms-MY
          // voice will be used automatically.
        }
      }

      // Tuned for very clear, deliberate narration that young children
      // can follow word-by-word.
      await _tts.setSpeechRate(0.35); // slower = each word is distinct
      await _tts.setPitch(1.0);       // natural pitch, no chipmunk effect
      await _tts.setVolume(0.95);      // loud enough to hear clearly

      _isSpeaking = true;

      _tts.setCompletionHandler(() {
        _isSpeaking = false;
      });

      _tts.setErrorHandler((message) {
        _isSpeaking = false;
      });

      await _tts.speak(cleanText);
    } catch (e) {
      _isSpeaking = false;
    }
  }

  /// Stops any ongoing speech immediately.
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
    _isSpeaking = false;
  }

  /// Releases TTS resources.
  void dispose() {
    _tts.stop();
  }
}