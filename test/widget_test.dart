import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_english/main.dart';

void main() {
  testWidgets('ChatGPT approval link starts on the app root', (tester) async {
    tester.platformDispatcher.defaultRouteNameTestValue =
        'easyenglish://link/chatgpt?code=abcdEFGH_1234567890-abcd';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

    await tester.pumpWidget(const EasyIeltsApp());
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(AuthWrapper), findsOneWidget);
    expect(
      ModalRoute.of(tester.element(find.byType(AuthWrapper)))?.settings.name,
      Navigator.defaultRouteName,
    );
  });

  testWidgets(
    'EasyIeltsApp renders login screen as default home screen cleanly',
    (WidgetTester tester) async {
      await tester.pumpWidget(const EasyIeltsApp());
      await tester.pump();
      await tester.pump();

      // Verify that LoginScreen header and social buttons exist
      expect(find.text('Better sound. Better focus.'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('Continue with Apple'), findsNothing);
    },
  );
}
