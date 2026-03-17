import 'package:aladin/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App boots to auth screen when logged out', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const AladinApp());

    // Allow AuthProvider init to complete.
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Aladin'), findsOneWidget);
    expect(find.text('লগইন'), findsWidgets);
  });
}
