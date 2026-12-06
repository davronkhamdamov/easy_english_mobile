import 'package:easy_english/design_system/components/interactive_text/ds_interactive_text.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/learning_progress_model.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/learning_progress_scene.dart';
import 'package:easy_english/features/grammar/presentation/screens/grammar_article_screen.dart';
import 'package:easy_english/features/text_lab/presentation/screens/interactive_text_playground_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('learning hub opens the lesson directly without a showcase', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: InteractiveTextPlaygroundScreen()),
    );
    expect(find.text('Experiment'), findsOneWidget);
    expect(find.text('Sponsored Ads'), findsNothing);
    await tester.ensureVisible(find.text('Grammar Lessons'));
    await tester.tap(find.text('Grammar Lessons'));
    await tester.pumpAndSettle();
    expect(find.byType(GrammarArticleScreen), findsOneWidget);
    expect(find.byType(LabCategoryDetailScreen), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Experiment compares all progress models with shared samples', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: const InteractiveTextPlaygroundScreen(),
      ),
    );

    await tester.tap(find.text('3D Progress Models'));
    await tester.pumpAndSettle();

    final glassPyramid = find.byType(GlassPyramidPreview);
    expect(glassPyramid.hitTestable(), findsOneWidget);
    expect(find.text('Glass pyramid'), findsOneWidget);
    expect(find.text('Static preview'), findsOneWidget);

    final scenes = find.byType(LearningProgressScene);
    expect(
      tester
          .widgetList<LearningProgressScene>(scenes)
          .map((scene) => scene.form),
      orderedEquals(LearningProgressForm.values),
    );
    expect(find.text('Towers'), findsOneWidget);
    expect(find.text('Pyramids'), findsOneWidget);
    expect(find.text('Terraces'), findsOneWidget);
    expect(find.text('14 grammar topics'), findsOneWidget);
    expect(find.text('48 vocabulary words'), findsOneWidget);

    for (final (label, grammar, words) in [
      ('Early', 2, 8),
      ('Advanced', 80, 190),
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.text('$grammar grammar topics'), findsOneWidget);
      expect(find.text('$words vocabulary words'), findsOneWidget);
      expect(glassPyramid, findsOneWidget);
      for (final scene in tester.widgetList<LearningProgressScene>(scenes)) {
        expect(scene.grammar, grammar);
        expect(scene.words, words);
      }
    }

    await tester.ensureVisible(find.text('Terraces'));
    await tester.pumpAndSettle();
    expect(find.text('Terraces').hitTestable(), findsOneWidget);

    await tester.binding.setSurfaceSize(const Size(900, 700));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Glass pyramid')).dy,
      tester.getTopLeft(find.text('Towers')).dy,
    );
    final skillPreview = find.text('Preview skill pyramids');
    await tester.ensureVisible(skillPreview);
    await tester.tap(skillPreview);
    await tester.pumpAndSettle();
    expect(find.text('Skill Progress'), findsOneWidget);
    expect(find.text('Grammar'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Experiment'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('initial activity opens the real lesson', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: InteractiveTextPlaygroundScreen(
          initialCategory: LabCategory.richMarkdown,
        ),
      ),
    );
    expect(find.byType(GrammarArticleScreen), findsOneWidget);
    expect(find.byType(LabCategoryDetailScreen), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('reader offers custom text without developer controls', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: InteractiveTextPlaygroundScreen(
          initialCategory: LabCategory.lookupWords,
        ),
      ),
    );
    expect(find.text('Your Own Text'), findsOneWidget);
    expect(find.text('Placement:'), findsNothing);
    expect(find.text('Style:'), findsNothing);
    await tester.tap(find.text('Your Own Text'));
    await tester.pump();
    expect(find.byType(TextField), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'direct detail keeps the reading text and shared lookup history',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final category = ValueNotifier(LabCategory.lookupWords);
      addTearDown(category.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: ValueListenableBuilder(
            valueListenable: category,
            builder: (context, value, child) =>
                LabCategoryDetailScreen(category: value),
          ),
        ),
      );

      await tester.tap(find.text('Your Own Text'));
      await tester.pump();
      await tester.enterText(
        find.byType(TextField),
        'My custom reading passage.',
      );
      await tester.pump();

      category.value = LabCategory.listeningLab;
      await tester.pump();
      final transcript = tester.widget<DSInteractiveText>(
        find.byType(DSInteractiveText),
      );
      transcript.onWordTap!('episodic');
      await tester.pump();

      category.value = LabCategory.lookupWords;
      await tester.pump();
      final editor = tester.widget<TextField>(find.byType(TextField));
      expect(editor.controller!.text, 'My custom reading passage.');
      expect(find.text('Session Lookups:'), findsOneWidget);
      expect(find.text('episodic'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'direct Writing Task 1 preview switches diagrams and model answers',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const MaterialApp(
          home: LabCategoryDetailScreen(category: LabCategory.writingTask1Lab),
        ),
      );

      expect(
        find.text('IELTS Task 1 Academic Diagnostic Rubric'),
        findsOneWidget,
      );
      expect(find.text('TASK 1: 150+ WORDS'), findsOneWidget);
      expect(find.text('Data Overview: 2010 vs 2025 (%)'), findsOneWidget);
      expect(find.text('Norway'), findsOneWidget);
      await tester.tap(find.text('Band 9 Sample'));
      await tester.pump();
      expect(find.textContaining('The bar chart compares'), findsOneWidget);

      await tester.tap(find.text('Process Flow (Desalination)'));
      await tester.pump();
      expect(find.text('Industrial Process Flow Sequence'), findsOneWidget);
      expect(find.text('Reverse Osmosis'), findsOneWidget);
      expect(find.textContaining('The bar chart compares'), findsNothing);
      await tester.tap(find.text('Band 9 Sample'));
      await tester.pump();
      expect(
        find.textContaining('The flow diagram illustrates'),
        findsOneWidget,
      );
      expect(
        find.text('Band 9.0 Official Model Report Answer'),
        findsOneWidget,
      );
      expect(
        find.text('Launch Task 1 AI Practice (150 words) →'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
