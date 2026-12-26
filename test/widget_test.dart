import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_english/main.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _EmptyPathProvider extends PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => null;
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    final originalPathProvider = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _EmptyPathProvider();
    addTearDown(() => PathProviderPlatform.instance = originalPathProvider);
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

  testWidgets('a signed-out learner can flip and rate word cards', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const EasyIeltsApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Try flashcards'));
    await tester.pumpAndSettle();
    expect(find.text('Card 1 of 4'), findsOneWidget);
    expect(find.text('curious'), findsOneWidget);

    await tester.tap(find.text('curious'));
    await tester.pumpAndSettle();
    expect(find.text('Wanting to know or learn something.'), findsOneWidget);

    final flashcard = find.byType(Dismissible);
    await tester.fling(flashcard, const Offset(-240, 0), 1100);
    await tester.pumpAndSettle();
    expect(find.text('usually'), findsOneWidget);
    expect(find.text('Most of the time.'), findsNothing);

    await tester.fling(flashcard, const Offset(240, 0), 1100);
    await tester.pumpAndSettle();
    expect(find.text('improve'), findsOneWidget);

    expect(find.text('I know it').hitTestable(), findsOneWidget);
    await tester.fling(flashcard, const Offset(240, 0), 1100);
    await tester.pumpAndSettle();
    expect(find.text('confident'), findsOneWidget);

    await tester.tap(find.text('Still learning'));
    await tester.pumpAndSettle();
    expect(find.text('You knew 2 of 4 words.'), findsOneWidget);

    await tester.tap(find.text('Back to sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
