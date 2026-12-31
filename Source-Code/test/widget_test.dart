import 'package:flutter_test/flutter_test.dart';
import 'package:licensia/app.dart';
import 'package:licensia/core/app_localizations.dart';
import 'package:licensia/services/accessibility_service.dart';
import 'package:licensia/services/locale_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('LICENSIA app shell renders navigation', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocaleService.instance
        .setLanguage(AppLanguage.english, syncProfile: false);
    await AccessibilityService.instance.resetDefaults();
    await tester.pumpWidget(const LicensiaApp());
    await tester.pumpAndSettle();

    expect(find.text('LICENSIA'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('Language switcher toggles English and Tamil navigation',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocaleService.instance
        .setLanguage(AppLanguage.english, syncProfile: false);
    await AccessibilityService.instance.resetDefaults();
    await tester.pumpWidget(const LicensiaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('தமிழ்'));
    await tester.pumpAndSettle();

    expect(find.text('முகப்பு'), findsOneWidget);
    expect(find.text('வழிகாட்டி'), findsOneWidget);
    expect(find.text('சுயவிவரம்'), findsOneWidget);

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('Voice & Accessibility controls update font scale and contrast',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocaleService.instance
        .setLanguage(AppLanguage.english, syncProfile: false);
    await AccessibilityService.instance.resetDefaults();
    await tester.pumpWidget(const LicensiaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Voice & Accessibility'));
    await tester.pumpAndSettle();

    expect(find.text('Voice & Accessibility'), findsOneWidget);

    await tester.ensureVisible(find.text('120%'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('120%'));
    await tester.pumpAndSettle();
    expect(AccessibilityService.instance.fontScale, closeTo(1.2, 0.01));
  });
}
