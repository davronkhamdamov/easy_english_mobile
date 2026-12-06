import 'package:easy_english/core/theme/app_theme.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/learning_progress_model.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/learning_progress_scene.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/dashboard_stat_cards_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('progress card text contrasts with both ends of its gradient', (
    tester,
  ) async {
    for (final theme in [AppTheme.lightThemeFor(), AppTheme.darkThemeFor()]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(body: LearningProgressModel()),
        ),
      );

      final title = find.text('Overall Progress');
      final ink = tester.widget<Ink>(
        find.ancestor(of: title, matching: find.byType(Ink)).first,
      );
      final gradient = (ink.decoration! as BoxDecoration).gradient!;
      for (final label in [title, find.text('Progress unavailable')]) {
        final foreground = tester.widget<Text>(label).style!.color!;
        for (final background in gradient.colors) {
          final luminances = [
            foreground.computeLuminance(),
            background.computeLuminance(),
          ]..sort();
          final contrast = (luminances.last + .05) / (luminances.first + .05);
          expect(contrast, greaterThanOrEqualTo(4.5));
        }
      }
    }
  });

  testWidgets('the Home card displays the bundled glass pyramid preview', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LearningProgressModel())),
    );

    final preview = find.byType(Image);
    final image = tester.widget<Image>(preview);
    expect(
      image.image,
      const AssetImage('assets/models/glass_pyramid_preview.png'),
    );
    await tester.runAsync(
      () => precacheImage(image.image, tester.element(preview)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Overall Progress'), findsOneWidget);
    expect(find.bySemanticsLabel('Glass pyramid'), findsOneWidget);
    expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'renders loaded, empty and unavailable progress on narrow screens',
    (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final count in [null, 0, 10000]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: LearningProgressScene(grammar: count, words: count),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.bySemanticsLabel(
            count == null
                ? 'Learning progress unavailable'
                : 'Learning world: $count grammar topics and $count words mastered',
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('compact mastery cards retain both navigation actions', (
    tester,
  ) async {
    var grammarTapped = false;
    var wordsTapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 320,
            child: DashboardStatCardsWidget(
              onGrammarTap: () => grammarTapped = true,
              onVocabTap: () => wordsTapped = true,
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(DashboardStatCardsWidget)).height, 108);
    await tester.tap(find.text('Learned Grammar'));
    await tester.tap(find.text('Learned Vocabularies'));
    expect(grammarTapped && wordsTapped, isTrue);
    expect(tester.takeException(), isNull);
  });
}
