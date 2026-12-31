import 'package:shared_preferences/shared_preferences.dart';

/// Cross-platform key-value persistence service backed by SharedPreferences
/// (works on both Android APK and Web Portal).
class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  String? getString(String key) => _prefs?.getString(key);

  Future<bool> setString(String key, String value) async {
    await init();
    return _prefs!.setString(key, value);
  }

  int? getInt(String key) => _prefs?.getInt(key);

  Future<bool> setInt(String key, int value) async {
    await init();
    return _prefs!.setInt(key, value);
  }
}
