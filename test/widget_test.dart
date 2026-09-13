import 'package:flutter_test/flutter_test.dart';
import 'package:multi_screen_app/main.dart';

void main() {
  testWidgets('home screen opens the registration form', (tester) async {
    await tester.pumpWidget(const RegisterFlowApp());

    expect(find.text('Create your account'), findsOneWidget);
    await tester.tap(find.text('Create your account'));
    await tester.pumpAndSettle();

    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
  });
}
