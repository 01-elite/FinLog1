import 'package:flutter_test/flutter_test.dart';
import 'package:finlog/main.dart';

void main() {
  testWidgets('FinLog load test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FinLogApp());

    // Verify that the login/PIN screen is shown
    expect(find.text('Enter PIN to unlock'), findsOneWidget);
  });
}
