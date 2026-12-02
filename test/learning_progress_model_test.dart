import 'package:easy_english/features/dashboard/domain/entities/dashboard_stats.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/learning_progress_model.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/dashboard_stat_cards_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'renders loaded, empty and unavailable progress on narrow screens',
    (tester) async {
      final semantics = tester.ensureSemantics();
      addTearDown(semantics.dispose);
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final count in [null, 0, 10000]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: LearningProgressModel(
                stats: count == null
                    ? null
                    : DashboardStats(
                        learnedGrammarCount: count,
                        learnedVocabularyCount: count,
                        learningTimeWeekSeconds: 0,
                        activityYear: 2026,
                        dailyActivity: const [],
                      ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Your learning world'), findsOneWidget);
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
