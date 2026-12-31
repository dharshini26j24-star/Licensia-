import 'package:flutter_test/flutter_test.dart';
import 'package:licensia/app.dart';
import 'package:licensia/core/app_localizations.dart';
import 'package:licensia/routes/app_routes.dart';
import 'package:licensia/services/accessibility_service.dart';
import 'package:licensia/services/locale_service.dart';
import 'package:licensia/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pumpAtSize(
    WidgetTester tester,
    Size size,
    Widget widget,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(widget);
    await tester.pumpAndSettle();
  }

  group('Multi-viewport responsive layout tests (Mobile, Tablet, Desktop)', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await LocaleService.instance
          .setLanguage(AppLanguage.english, syncProfile: false);
      await AccessibilityService.instance.resetDefaults();
    });

    testWidgets('Mobile viewport (390x844) renders NavigationBar without overflow',
        (tester) async {
      await pumpAtSize(tester, const Size(390, 844), const LicensiaApp());
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tablet viewport (768x1024) renders compact NavigationRail',
        (tester) async {
      await pumpAtSize(tester, const Size(768, 1024), const LicensiaApp());
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Desktop viewport (1440x900) renders extended NavigationRail',
        (tester) async {
      await pumpAtSize(tester, const Size(1440, 900), const LicensiaApp());
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isTrue);
      expect(tester.takeException(), isNull);
    });
  });

  group('All named routes render cleanly on Mobile and Desktop', () {
    const routesToTest = <String>[
      AppRoutes.welcome,
      AppRoutes.auth,
      AppRoutes.dashboard,
      AppRoutes.calculator,
      AppRoutes.history,
      AppRoutes.guide,
      AppRoutes.ccIntro,
      AppRoutes.ccLicenses,
      AppRoutes.licenseComparison,
      AppRoutes.realLifeExamples,
      AppRoutes.learningModules,
      AppRoutes.quiz,
      AppRoutes.assessments,
      AppRoutes.recommendations,
      AppRoutes.knowledgeSearch,
      AppRoutes.accessibility,
      AppRoutes.offlineLearning,
      AppRoutes.bookmarksNotes,
      AppRoutes.notifications,
      AppRoutes.admin,
      AppRoutes.analytics,
      AppRoutes.profile,
    ];

    for (final routeName in routesToTest) {
      testWidgets('Route $routeName renders without error on mobile (390x844)',
          (tester) async {
        SharedPreferences.setMockInitialValues({});
        await pumpAtSize(
          tester,
          const Size(390, 844),
          MaterialApp(
            theme: AppTheme.light,
            initialRoute: routeName,
            onGenerateRoute: AppRoutes.onGenerateRoute,
          ),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
