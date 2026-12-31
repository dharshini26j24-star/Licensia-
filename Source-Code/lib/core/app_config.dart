import 'package:flutter/foundation.dart';

/// Application-wide configuration for LICENSIA across Android APK and Web Portal.
class AppConfig {
  const AppConfig._();

  static const String appName = 'LICENSIA';
  static const String appTagline = 'License & Compliance Portal';
  static const String appVersion = '1.0.0+1';

  /// Breakpoint (in logical pixels) separating mobile layout from web/tablet portal layout.
  static const double webBreakpoint = 720.0;

  static bool get isWeb => kIsWeb;
  static bool get isMobile => !kIsWeb;
}
