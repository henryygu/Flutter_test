import 'package:flutter_test/flutter_test.dart';
import 'package:mct/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('MCT App smokes test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Initial pump for the loading state
    await tester.pump();

    // Wait for the async initialization to complete
    await tester.pumpAndSettle();

    // Verify that our dashboard shows up
    expect(find.text('Your Cycle Today'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
  });
}
