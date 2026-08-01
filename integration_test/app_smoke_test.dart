import 'package:flutter_test/flutter_test.dart';
import 'package:green_warrior_app/main_development.dart' as app;
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app starts unauthenticated and shows the login screen', (
    tester,
  ) async {
    await app.main();
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsWidgets);
  });
}
