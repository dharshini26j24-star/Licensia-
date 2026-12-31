import 'package:material_ui/material_ui.dart';

import 'core/app_config.dart';
import 'models/navigation_item.dart';
import 'providers/app_state.dart';
import 'routes/app_routes.dart';
import 'screens/calculator_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/profile_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/responsive_shell.dart';

/// Preserved alias for backward compatibility with existing tests/references.
typedef RainWaterApp = LicensiaApp;

class LicensiaApp extends StatefulWidget {
  const LicensiaApp({super.key});

  @override
  State<LicensiaApp> createState() => _LicensiaAppState();
}

class _LicensiaAppState extends State<LicensiaApp> {
  final AppState _appState = AppState();

  static const List<NavigationItem> _navItems = [
    NavigationItem(
      label: 'Home',
      route: AppRoutes.dashboard,
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    NavigationItem(
      label: 'Calculate',
      route: AppRoutes.calculator,
      icon: Icons.calculate_outlined,
      selectedIcon: Icons.calculate,
    ),
    NavigationItem(
      label: 'History',
      route: AppRoutes.history,
      icon: Icons.history_outlined,
      selectedIcon: Icons.history,
    ),
    NavigationItem(
      label: 'Guide',
      route: AppRoutes.guide,
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book,
    ),
    NavigationItem(
      label: 'Profile',
      route: AppRoutes.profile,
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
    ),
  ];

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _appState,
      builder: (context, _) {
        final destinations = <Widget>[
          DashboardScreen(
            onCalculate: () => _appState.setSelectedIndex(1),
            onOpenHistory: () => _appState.setSelectedIndex(2),
            onOpenGuide: () => _appState.setSelectedIndex(3),
            onOpenProfile: () => _appState.setSelectedIndex(4),
          ),
          const CalculatorScreen(),
          const HistoryScreen(),
          const GuideScreen(),
          const ProfileScreen(),
        ];

        return MaterialApp(
          title: AppConfig.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _appState.themeMode,
          onGenerateRoute: AppRoutes.onGenerateRoute,
          home: ResponsiveShell(
            selectedIndex: _appState.selectedIndex,
            onDestinationSelected: _appState.setSelectedIndex,
            items: _navItems,
            destinations: destinations,
          ),
        );
      },
    );
  }
}
