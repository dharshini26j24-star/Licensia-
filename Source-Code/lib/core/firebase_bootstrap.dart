import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Bootstraps Firebase safely on Android APK and Web Portal.
/// If platform Firebase options (`google-services.json` / `firebase_options.dart`)
/// are not yet configured, the app gracefully continues in offline/local mode.
class FirebaseBootstrap {
  const FirebaseBootstrap._();

  static bool _initialized = false;

  static bool get isInitialized => _initialized && Firebase.apps.isNotEmpty;

  static Future<bool> initialize() async {
    if (Firebase.apps.isNotEmpty) {
      _initialized = true;
      return true;
    }
    try {
      await Firebase.initializeApp();
      _initialized = true;
      return true;
    } catch (e) {
      debugPrint('Firebase initialization skipped (local mode active): $e');
      _initialized = false;
      return false;
    }
  }
}
