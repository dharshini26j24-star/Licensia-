import 'package:material_ui/material_ui.dart';

import '../core/app_localizations.dart';
import 'profile_service.dart';
import 'storage_service.dart';

/// Reactive singleton service managing the active language (English / Tamil),
/// persisting it in StorageService and keeping ProfileService in sync.
class LocaleService extends ChangeNotifier {
  LocaleService._();

  static final LocaleService instance = LocaleService._();

  static const String _storageKey = 'licensia_language_v1';

  AppLanguage _language = AppLanguage.english;

  AppLanguage get language => _language;
  bool get isTamil => _language == AppLanguage.tamil;
  AppLocalizations get l10n => AppLocalizations(_language);

  Future<void> init() async {
    await StorageService.instance.init();
    final saved = StorageService.instance.getString(_storageKey);
    if (saved != null && saved.isNotEmpty) {
      _language = AppLanguage.fromNameOrCode(saved);
      notifyListeners();
    }
  }

  Future<void> setLanguage(AppLanguage language, {bool syncProfile = true}) async {
    if (_language == language) return;
    _language = language;
    notifyListeners();

    await StorageService.instance.setString(_storageKey, language.code);
    if (syncProfile) {
      final profileName = language == AppLanguage.tamil ? 'Tamil' : 'English';
      await ProfileService.instance.loadProfile();
      await ProfileService.instance.updateSettings(
        preferredLanguage: profileName,
      );
    }
  }

  Future<void> setLanguageByName(String languageName, {bool syncProfile = true}) async {
    final parsed = AppLanguage.fromNameOrCode(languageName);
    await setLanguage(parsed, syncProfile: syncProfile);
  }

  Future<void> toggleLanguage() async {
    final next = isTamil ? AppLanguage.english : AppLanguage.tamil;
    await setLanguage(next);
  }
}
