import 'package:material_ui/material_ui.dart';

import 'storage_service.dart';

/// Persists and broadcasts global accessibility preferences across Android & Web:
/// adjustable font scale, WCAG high-contrast color mode, speech rate, and voice navigation.
class AccessibilityService extends ChangeNotifier {
  AccessibilityService._();

  static final AccessibilityService instance = AccessibilityService._();

  static const String _fontScaleKey = 'licensia_a11y_font_scale_v1';
  static const String _highContrastKey = 'licensia_a11y_high_contrast_v1';
  static const String _voiceNavKey = 'licensia_a11y_voice_nav_v1';
  static const String _speechRateKey = 'licensia_a11y_speech_rate_v1';

  double _fontScale = 1.0;
  bool _highContrast = false;
  bool _voiceNavigationEnabled = false;
  double _speechRate = 0.5;

  double get fontScale => _fontScale;
  bool get highContrast => _highContrast;
  bool get voiceNavigationEnabled => _voiceNavigationEnabled;
  double get speechRate => _speechRate;

  Future<void> init() async {
    await StorageService.instance.init();
    final scaleRaw = StorageService.instance.getString(_fontScaleKey);
    final contrastRaw = StorageService.instance.getString(_highContrastKey);
    final voiceNavRaw = StorageService.instance.getString(_voiceNavKey);
    final rateRaw = StorageService.instance.getString(_speechRateKey);

    if (scaleRaw != null) {
      _fontScale = (double.tryParse(scaleRaw) ?? 1.0).clamp(0.85, 1.5);
    }
    if (contrastRaw != null) {
      _highContrast = contrastRaw == 'true';
    }
    if (voiceNavRaw != null) {
      _voiceNavigationEnabled = voiceNavRaw == 'true';
    }
    if (rateRaw != null) {
      _speechRate = (double.tryParse(rateRaw) ?? 0.5).clamp(0.25, 0.85);
    }
    notifyListeners();
  }

  Future<void> setFontScale(double value) async {
    final clamped = value.clamp(0.85, 1.5);
    if (_fontScale == clamped) return;
    _fontScale = clamped;
    notifyListeners();
    await StorageService.instance.setString(
      _fontScaleKey,
      clamped.toStringAsFixed(2),
    );
  }

  Future<void> setHighContrast(bool enabled) async {
    if (_highContrast == enabled) return;
    _highContrast = enabled;
    notifyListeners();
    await StorageService.instance.setString(
      _highContrastKey,
      enabled.toString(),
    );
  }

  Future<void> setVoiceNavigationEnabled(bool enabled) async {
    if (_voiceNavigationEnabled == enabled) return;
    _voiceNavigationEnabled = enabled;
    notifyListeners();
    await StorageService.instance.setString(
      _voiceNavKey,
      enabled.toString(),
    );
  }

  Future<void> setSpeechRate(double value) async {
    final clamped = value.clamp(0.25, 0.85);
    if (_speechRate == clamped) return;
    _speechRate = clamped;
    notifyListeners();
    await StorageService.instance.setString(
      _speechRateKey,
      clamped.toStringAsFixed(2),
    );
  }

  Future<void> resetDefaults() async {
    _fontScale = 1.0;
    _highContrast = false;
    _voiceNavigationEnabled = false;
    _speechRate = 0.5;
    notifyListeners();
    await StorageService.instance.setString(_fontScaleKey, '1.00');
    await StorageService.instance.setString(_highContrastKey, 'false');
    await StorageService.instance.setString(_voiceNavKey, 'false');
    await StorageService.instance.setString(_speechRateKey, '0.50');
  }
}
