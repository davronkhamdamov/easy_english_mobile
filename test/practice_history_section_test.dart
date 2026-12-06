import 'package:easy_english/core/theme/app_colors.dart';
import 'package:easy_english/features/practice/domain/entities/practice_history.dart';
import 'package:easy_english/features/practice/presentation/widgets/practice_history_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Grammar history separates sentences and hides quiz answers', (
    tester,
  ) async {
    var requests = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PracticeHistorySection(
            colorSentenceCorrections: true,
            loadPage: (_) async {
              requests++;
              return PracticeHistoryPage(
                count: 1,
                progressPercent: 10,
                status: 'learning',
                entries: [
                  PracticeHistoryEntry(
                    id: 'saved-session',
                    savedAt: DateTime(2026, 12, 3),
                    words: const ['There is / There are'],
                    usages: const [
                      PracticeHistoryUsage(
                        word: 'There is / There are',
                        sentence: 'There are two books.',
                        isCorrect: true,
                        correction: '',
                        explanation: '',
                      ),
                      PracticeHistoryUsage(
                        word: 'There is / There are',
                        sentence: 'There is two books.',
                        isCorrect: false,
                        correction: 'There are two books.',
                        explanation: 'Use the plural verb with two books.',
                      ),
                      PracticeHistoryUsage(
                        word: 'There is / There are',
                        sentence: 'B',
                        isCorrect: true,
                        correction: '',
                        explanation: 'Correctly selected option B.',
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(requests, 1);
    expect(find.text('10% · Learning'), findsOneWidget);
    expect(find.text('There are two books.'), findsNothing);
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.text('There are two books.')).style?.color,
      AppColors.accentGreenDark,
    );
    expect(find.text('There is / There are'), findsNothing);
    expect(find.byType(Divider), findsOneWidget);
    expect(find.text('B'), findsNothing);
    expect(find.text('Correctly selected option B.'), findsNothing);
    final incorrect = find.text('There is two books.');
    final correction = find.text('Correction: There are two books.');
    expect(
      tester.widget<Text>(incorrect).style?.color,
      Theme.of(tester.element(incorrect)).colorScheme.error,
    );
    expect(
      tester.widget<Text>(correction).style?.color,
      AppColors.accentGreenDark,
    );
    expect(find.text('Use the plural verb with two books.'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsNothing);
    expect(find.byIcon(Icons.info_outline), findsNothing);
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('There are two books.'), findsNothing);
  });
}
