import 'package:flutter/semantics.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';

import 'accessibility_service.dart';
import 'locale_service.dart';

/// Cross-platform Text-to-Speech and screen-reader announcement service
/// supporting both English (en-US) and Tamil (ta-IN) on Android APK and Web.
class VoiceService extends ChangeNotifier {
  VoiceService._();

  static final VoiceService instance = VoiceService._();

  FlutterTts? _tts;
  bool _isSpeaking = false;
  String? _activeTextId;

  bool get isSpeaking => _isSpeaking;
  String? get activeTextId => _activeTextId;

  FlutterTts _ensureTts() {
    if (_tts != null) return _tts!;
    final tts = FlutterTts();
    tts.setStartHandler(() {
      _isSpeaking = true;
      notifyListeners();
    });
    tts.setCompletionHandler(() {
      _isSpeaking = false;
      _activeTextId = null;
      notifyListeners();
    });
    tts.setCancelHandler(() {
      _isSpeaking = false;
      _activeTextId = null;
      notifyListeners();
    });
    tts.setErrorHandler((_) {
      _isSpeaking = false;
      _activeTextId = null;
      notifyListeners();
    });
    _tts = tts;
    return tts;
  }

  Future<void> speak(String text, {String? id}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    try {
      final tts = _ensureTts();
      final langCode = LocaleService.instance.isTamil ? 'ta-IN' : 'en-US';
      await tts.setLanguage(langCode);
      await tts.setSpeechRate(AccessibilityService.instance.speechRate);
      await tts.setPitch(1.0);

      _activeTextId = id;
      _isSpeaking = true;
      notifyListeners();
      await tts.speak(trimmed);
    } catch (_) {
      // Gracefully handle platforms or headless tests without TTS engines.
      _isSpeaking = false;
      _activeTextId = null;
      notifyListeners();
    }
  }

  Future<void> stop() async {
    try {
      await _tts?.stop();
    } catch (_) {
      // Ignore stop failures in headless environments.
    }
    _isSpeaking = false;
    _activeTextId = null;
    notifyListeners();
  }

  /// Announces navigation changes aloud when Voice Navigation is enabled,
  /// and also notifies active system screen readers (TalkBack / VoiceOver / NVDA).
  Future<void> announceNavigation(BuildContext context, String label) async {
    try {
      final view = View.maybeOf(context);
      if (view != null) {
        SemanticsService.sendAnnouncement(view, label, TextDirection.ltr);
      }
    } catch (_) {
      // Ignore if semantics service is unavailable.
    }

    if (AccessibilityService.instance.voiceNavigationEnabled) {
      final prefix = LocaleService.instance.isTamil ? 'திறக்கப்பட்டது: ' : 'Opened ';
      await speak('$prefix$label', id: 'nav-announcement');
    }
  }
}
