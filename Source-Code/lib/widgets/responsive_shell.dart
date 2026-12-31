import 'package:material_ui/material_ui.dart';

import '../core/app_config.dart';
import '../models/navigation_item.dart';
import '../routes/app_routes.dart';
import '../services/notification_service.dart';
import 'language_switcher.dart';
import 'responsive_layout.dart';

/// Adaptive shell supporting Mobile (NavigationBar), Tablet (compact NavigationRail),
/// and Desktop (extended NavigationRail + portal header).
class ResponsiveShell extends StatelessWidget {
  const ResponsiveShell({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.items,
    required this.destinations,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavigationItem> items;
  final List<Widget> destinations;

  List<Widget> _buildAppBarActions(BuildContext context) {
    return [
      ListenableBuilder(
        listenable: NotificationService.instance,
        builder: (context, _) {
          final unread = NotificationService.instance.unreadCount;
          return Semantics(
            button: true,
            label: 'Notifications, $unread unread',
            child: IconButton(
              tooltip: 'Notifications',
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.notifications),
              icon: Badge(
                isLabelVisible: unread > 0,
                label: Text('$unread'),
                child: const Icon(Icons.notifications_outlined),
              ),
            ),
          );
        },
      ),
      Semantics(
        button: true,
        label: 'Voice and Accessibility settings',
        child: IconButton(
          tooltip: 'Voice & Accessibility',
          onPressed: () =>
              Navigator.of(context).pushNamed(AppRoutes.accessibility),
          icon: const Icon(Icons.accessibility_new_rounded),
        ),
      ),
      const LanguageSwitcher(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final isTablet = ResponsiveLayout.isTablet(context);

    if (isDesktop || isTablet) {
      return Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Icon(
                Icons.verified_user_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 10),
              const Text(AppConfig.appName),
            ],
          ),
          centerTitle: false,
          actions: _buildAppBarActions(context),
        ),
        body: Row(
          children: [
            NavigationRail(
              extended: isDesktop,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              labelType: isDesktop
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              destinations: items
                  .map(
                    (item) => NavigationRailDestination(
                      icon: Icon(item.icon),
                      selectedIcon: Icon(item.selectedIcon),
                      label: Text(item.label),
                    ),
                  )
                  .toList(),
            ),
            const VerticalDivider(thickness: 1, width: 1),
            Expanded(
              child: IndexedStack(index: selectedIndex, children: destinations),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConfig.appName),
        centerTitle: false,
        actions: _buildAppBarActions(context),
      ),
      body: IndexedStack(index: selectedIndex, children: destinations),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinations: items
            .map(
              (item) => NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
                label: item.label,
              ),
            )
            .toList(),
      ),
    );
  }
}
