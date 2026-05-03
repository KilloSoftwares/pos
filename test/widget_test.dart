import 'package:flutter_test/flutter_test.dart';
import 'package:pos/main.dart';

void main() {
  testWidgets('Admin Login screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // Note: We might need to mock dotenv or ensure it's loaded if the test runs main()
    // For a simple widget test, we can just pump the app.
    await tester.pumpWidget(const AntigravityPOS());

    // Verify that the login screen is shown.
    expect(find.text('Antigravity POS'), findsOneWidget);
    expect(find.text('Unlock Terminal'), findsOneWidget);
  });
}
