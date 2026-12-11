import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_english/main.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  testWidgets('ChatGPT approval link starts on the app root', (tester) async {
    tester.platformDispatcher.defaultRouteNameTestValue =
        'easyenglish://link/chatgpt?code=abcdEFGH_1234567890-abcd';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

    await tester.pumpWidget(const EasyIeltsApp());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(AuthWrapper), findsOneWidget);
    expect(
      ModalRoute.of(tester.element(find.byType(AuthWrapper)))?.settings.name,
      Navigator.defaultRouteName,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'EasyIeltsApp renders login screen as default home screen cleanly',
    (WidgetTester tester) async {
      await tester.pumpWidget(const EasyIeltsApp());
      await tester.pumpAndSettle();

      // Verify that LoginScreen header and social buttons exist
      expect(find.text('Personalized AI Practice.'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('Continue with Apple'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
