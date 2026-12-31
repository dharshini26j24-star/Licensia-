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
import 'services/accessibility_service.dart';
import 'services/locale_service.dart';
import 'services/voice_service.dart';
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

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _appState,
        LocaleService.instance,
        AccessibilityService.instance,
      ]),
      builder: (context, _) {
        final l10n = LocaleService.instance.l10n;
        final a11y = AccessibilityService.instance;

        final navItems = <NavigationItem>[
          NavigationItem(
            label: l10n.t('nav_home'),
            route: AppRoutes.dashboard,
            icon: Icons.home_outlined,
            selectedIcon: Icons.home,
          ),
          NavigationItem(
            label: l10n.t('nav_calculate'),
            route: AppRoutes.calculator,
            icon: Icons.calculate_outlined,
            selectedIcon: Icons.calculate,
          ),
          NavigationItem(
            label: l10n.t('nav_history'),
            route: AppRoutes.history,
            icon: Icons.history_outlined,
            selectedIcon: Icons.history,
          ),
          NavigationItem(
            label: l10n.t('nav_guide'),
            route: AppRoutes.guide,
            icon: Icons.menu_book_outlined,
            selectedIcon: Icons.menu_book,
          ),
          NavigationItem(
            label: l10n.t('nav_profile'),
            route: AppRoutes.profile,
            icon: Icons.person_outline_rounded,
            selectedIcon: Icons.person_rounded,
          ),
        ];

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
          theme: a11y.highContrast ? AppTheme.highContrastLight : AppTheme.light,
          darkTheme:
              a11y.highContrast ? AppTheme.highContrastDark : AppTheme.dark,
          themeMode: _appState.themeMode,
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(
                textScaler: TextScaler.linear(a11y.fontScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          onGenerateRoute: AppRoutes.onGenerateRoute,
          home: Builder(
            builder: (navContext) => ResponsiveShell(
              selectedIndex: _appState.selectedIndex,
              onDestinationSelected: (index) {
                _appState.setSelectedIndex(index);
                if (index >= 0 && index < navItems.length) {
                  VoiceService.instance
                      .announceNavigation(navContext, navItems[index].label);
                }
              },
              items: navItems,
              destinations: destinations,
            ),
          ),
        );
      },
    );
  }
}
