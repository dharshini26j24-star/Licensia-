import 'package:flutter_test/flutter_test.dart';
import 'package:licensia/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('LICENSIA app shell renders navigation', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const LicensiaApp());
    await tester.pumpAndSettle();

    expect(find.text('LICENSIA'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
