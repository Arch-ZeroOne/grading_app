import 'package:flutter_test/flutter_test.dart';
import 'package:grading_app/main.dart';

void main() {
  testWidgets('App starts successfully and shows Login Screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the login screen is shown by checking for 'Academica' and 'Sign In' text.
    expect(find.text('Academica'), findsOneWidget);
    expect(find.text('Sign In'), findsNWidgets(2));
  });
}
