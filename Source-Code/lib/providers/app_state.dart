import 'package:material_ui/material_ui.dart';

/// Lightweight application state for theme mode and active navigation index.
class AppState extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;

  ThemeMode get themeMode => _themeMode;
  int get selectedIndex => _selectedIndex;

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void setSelectedIndex(int index) {
    if (_selectedIndex == index) return;
    _selectedIndex = index;
    notifyListeners();
  }
}
