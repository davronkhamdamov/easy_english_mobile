import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:easy_english/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';

Future<Uint8List> _renderFrame(LottieDrawable drawable, double progress) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  drawable.setProgress(progress);
  drawable.draw(canvas, const Rect.fromLTWH(0, 0, 220, 220));
  final picture = recorder.endRecording();
  final image = await picture.toImage(220, 220);
  try {
    final bytes = await image.toByteData();
    return bytes!.buffer.asUint8List();
  } finally {
    image.dispose();
    picture.dispose();
  }
}

DSHeroIllustrationVariant _activeIllustration(WidgetTester tester) => tester
    .widgetList<DSHeroIllustration>(find.byType(DSHeroIllustration))
    .singleWhere((illustration) => illustration.active)
    .variant;

Finder _progressSegment(int index) => find
    .descendant(
      of: find.byType(DSSegmentedProgressIndicator),
      matching: find.byType(InkWell),
    )
    .at(index);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final compositions = <DSHeroIllustrationVariant, LottieComposition>{};
  setUpAll(() async {
    for (final variant in DSHeroIllustrationVariant.values) {
      compositions[variant] = await AssetLottie(variant.assetPath).load();
    }
  });

  for (final variant in DSHeroIllustrationVariant.values) {
    test('${variant.name} Lottie asset draws artwork that moves', () async {
      final drawable = LottieDrawable(compositions[variant]!);
      final start = await _renderFrame(drawable, 0);
      final moving = await _renderFrame(drawable, 0.35);
      expect(start.any((byte) => byte != 0), isTrue);
      expect(moving, isNot(orderedEquals(start)));
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets(
      'welcome slides keep sign-in stable on a narrow ${brightness.name} screen',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        var googleTaps = 0;
        var appleTaps = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: brightness == Brightness.dark
                ? AppTheme.darkTheme
                : AppTheme.lightTheme,
            home: LoginScreen(
              onGooglePressed: () => googleTaps++,
              onApplePressed: () => appleTaps++,
            ),
          ),
        );

        final google = find.text('Continue with Google');
        final apple = find.text('Continue with Apple');
        final sheet = find.ancestor(
          of: google,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Material &&
                widget.borderRadius ==
                    const BorderRadius.vertical(top: Radius.circular(32)),
          ),
        );
        expect(sheet, findsOneWidget);
        expect(
          find.descendant(
            of: sheet,
            matching: find.text('Personalized AI Practice.'),
          ),
          findsOneWidget,
        );
        expect(find.text('Easy English'), findsNothing);
        expect(
          tester.getRect(find.byType(PageView)).bottom,
          tester.getRect(sheet).top,
        );
        final googlePosition = tester.getTopLeft(google);
        final applePosition = tester.getTopLeft(apple);
        expect(
          _activeIllustration(tester),
          DSHeroIllustrationVariant.aiPractice,
        );

        await tester.pump(const Duration(milliseconds: 450));
        expect(tester.binding.hasScheduledFrame, isTrue);
        expect(tester.getTopLeft(google), googlePosition);
        expect(tester.getTopLeft(apple), applePosition);

        await tester.fling(find.byType(PageView), const Offset(-255, 0), 1000);
        await tester.pumpAndSettle();
        expect(_activeIllustration(tester), DSHeroIllustrationVariant.progress);
        expect(find.text('Track Your Progress.'), findsOneWidget);
        expect(
          find.text(
            'See words learned, grammar topics completed, and IELTS bands.',
          ),
          findsOneWidget,
        );

        await tester.tap(_progressSegment(2));
        await tester.pumpAndSettle();
        expect(
          _activeIllustration(tester),
          DSHeroIllustrationVariant.vocabulary,
        );
        expect(find.text('Build Your Vocabulary.'), findsOneWidget);
        expect(
          find.text(
            'Save words to your Word Bank and practise them with flashcards.',
          ),
          findsOneWidget,
        );

        await tester.tap(_progressSegment(3));
        await tester.pumpAndSettle();
        expect(
          _activeIllustration(tester),
          DSHeroIllustrationVariant.grammarBreakdown,
        );
        expect(find.text('Grammar Breakdown'), findsOneWidget);
        expect(
          find.text(
            'Break down sentences and practise grammar topics you’ve learned.',
          ),
          findsOneWidget,
        );

        await tester.tap(_progressSegment(4));
        await tester.pumpAndSettle();
        expect(
          _activeIllustration(tester),
          DSHeroIllustrationVariant.wordLookups,
        );
        expect(find.text('Word Lookups'), findsOneWidget);

        await tester.tap(_progressSegment(5));
        await tester.pumpAndSettle();
        expect(
          _activeIllustration(tester),
          DSHeroIllustrationVariant.youListen,
        );
        expect(find.text('YouListen'), findsOneWidget);

        expect(tester.getTopLeft(google), googlePosition);
        expect(tester.getTopLeft(apple), applePosition);
        await tester.ensureVisible(google);
        await tester.pump();
        await tester.tap(google);
        await tester.ensureVisible(apple);
        await tester.pump();
        await tester.tap(apple);
        expect(googleTaps, 1);
        expect(appleTaps, 1);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets('sign-in stays reachable with enlarged text on a short screen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 480));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var googleTaps = 0;
    var appleTaps = 0;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(2),
            disableAnimations: true,
          ),
          child: child!,
        ),
        home: LoginScreen(
          onGooglePressed: () => googleTaps++,
          onApplePressed: () => appleTaps++,
        ),
      ),
    );

    final google = find.text('Continue with Google');
    final apple = find.text('Continue with Apple');
    await tester.ensureVisible(google);
    await tester.pumpAndSettle();
    await tester.tap(google);
    await tester.ensureVisible(apple);
    await tester.pumpAndSettle();
    await tester.tap(apple);

    expect(googleTaps, 1);
    expect(appleTaps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('illustration settles before the carousel auto-advances', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(_activeIllustration(tester), DSHeroIllustrationVariant.aiPractice);
    expect(tester.binding.hasScheduledFrame, isFalse);

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(_activeIllustration(tester), DSHeroIllustrationVariant.progress);
    expect(
      tester
          .widget<DSSegmentedProgressIndicator>(
            find.byType(DSSegmentedProgressIndicator),
          )
          .activeSegments,
      2,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('reduced motion keeps artwork static and allows manual slides', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const LoginScreen(),
      ),
    );
    await tester.pump(const Duration(seconds: 8));
    expect(_activeIllustration(tester), DSHeroIllustrationVariant.aiPractice);
    expect(tester.binding.hasScheduledFrame, isFalse);

    await tester.tap(_progressSegment(5));
    await tester.pump();
    expect(_activeIllustration(tester), DSHeroIllustrationVariant.youListen);

    final pageView = find.byType(PageView);
    await tester.fling(
      pageView,
      Offset(tester.getSize(pageView).width * .65, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(_activeIllustration(tester), DSHeroIllustrationVariant.wordLookups);
    await tester.pump(const Duration(seconds: 8));
    expect(_activeIllustration(tester), DSHeroIllustrationVariant.wordLookups);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
