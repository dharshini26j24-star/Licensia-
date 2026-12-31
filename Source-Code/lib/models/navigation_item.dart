import 'package:material_ui/material_ui.dart';

/// Represents a top-level navigation destination shared between Android APK and Web Portal.
class NavigationItem {
  const NavigationItem({
    required this.label,
    required this.route,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final String route;
  final IconData icon;
  final IconData selectedIcon;
}
