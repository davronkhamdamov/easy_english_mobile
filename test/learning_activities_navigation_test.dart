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
    expect(find.text('Learning Activities'), findsOneWidget);
    expect(find.text('Sponsored Ads'), findsNothing);
    expect(find.textContaining('experiment'), findsNothing);
    await tester.ensureVisible(find.text('Grammar Lessons'));
    await tester.tap(find.text('Grammar Lessons'));
    await tester.pumpAndSettle();
    expect(find.byType(GrammarArticleScreen), findsOneWidget);
    expect(find.byType(LabCategoryDetailScreen), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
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
}
