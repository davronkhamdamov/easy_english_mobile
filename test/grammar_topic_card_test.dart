import 'package:easy_english/features/grammar/data/models/grammar_topic_model.dart';
import 'package:easy_english/features/grammar/presentation/widgets/grammar_topic_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows exercise mastery without a ChatGPT practice section', (tester) async {
    final topic = GrammarTopicModel.fromJson({
      'id': 'articles',
      'title': 'Articles',
      'mastery_percentage': 93.6,
      'status': 'completed',
      'chatgpt_progress': {
        'progress_percent': 90,
        'status': 'learning',
        'distinct_correct_uses': 9,
        'correct_uses_required': 10,
      },
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: GrammarTopicCard(topic: topic, onTap: () {})),
      ),
    );

    expect(find.text('Learned'), findsOneWidget);
    expect(find.text('Exercise mastery 93.6%'), findsOneWidget);
    expect(find.textContaining('ChatGPT practice'), findsNothing);
    expect(find.text('9 of 10 distinct correct uses'), findsNothing);
  });
}
