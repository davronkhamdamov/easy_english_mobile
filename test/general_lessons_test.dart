import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_english/features/grammar/domain/entities/grammar_lesson_category.dart';
import 'package:easy_english/features/grammar/domain/entities/grammar_topic.dart';
import 'package:easy_english/features/grammar/domain/repositories/grammar_repository.dart';
import 'package:easy_english/features/grammar/presentation/screens/general_lessons_screen.dart';
import 'package:easy_english/features/grammar/presentation/widgets/general_lessons_carousel_widget.dart';
import 'package:easy_english/features/grammar/presentation/widgets/grammar_topic_card.dart';

class _Repository implements GrammarRepository {
  _Repository({this.categoriesFuture});

  final Future<List<GrammarLessonCategory>>? categoriesFuture;
  final requests = <String>[];
  bool failLessons = false;

  @override
  Future<List<GrammarLessonCategory>> getLessonCategories() async =>
      categoriesFuture ??
      const [
        GrammarLessonCategory(id: 'grammar', name: 'Grammar'),
        GrammarLessonCategory(id: 'writing', name: 'Writing'),
        GrammarLessonCategory(id: 'speaking', name: 'Speaking'),
      ];

  @override
  Future<List<GrammarTopic>> getTopicsByType(String type) async {
    requests.add(type);
    if (failLessons) throw Exception('Offline');
    if (type == 'speaking') return [];
    return const [
      GrammarTopic(
        id: 'essay',
        type: 'writing',
        title: 'Essay structure',
        description: 'Plan your essay.',
        cefrLevel: 'B1',
        markdownContent: 'Start with an introduction.',
      ),
    ];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('heading stays usable while lesson categories load', (
    tester,
  ) async {
    final categories = Completer<List<GrammarLessonCategory>>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GeneralLessonsCarouselWidget(
            repository: _Repository(categoriesFuture: categories.future),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 3));
    final heading = find.text('General Lessons');
    expect(heading, findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(heading);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(GeneralLessonsScreen), findsOneWidget);

    categories.complete(const [
      GrammarLessonCategory(id: 'writing', name: 'Writing'),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('Writing'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(heading, findsOneWidget);
    expect(find.text('Writing'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets(
    'heading opens categories, category opens lessons and back restores categories',
    (tester) async {
      final repository = _Repository();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GeneralLessonsCarouselWidget(repository: repository),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('General Lessons'));
      await tester.pumpAndSettle();
      expect(find.byType(GeneralLessonsScreen), findsOneWidget);
      expect(find.text('Writing'), findsOneWidget);
      expect(find.text('Speaking'), findsOneWidget);
      expect(find.text('Grammar'), findsNothing);
      expect(find.text('1 lesson'), findsOneWidget);
      expect(find.text('0 lessons'), findsOneWidget);
      expect(find.text('B1'), findsOneWidget);
      expect(find.text('Explore lessons'), findsNWidgets(2));
      repository.requests.clear();
      await tester.tap(find.text('Writing'));
      await tester.pumpAndSettle();
      expect(repository.requests, ['writing']);
      expect(find.byType(GrammarTopicCard), findsOneWidget);
      expect(find.text('Speaking'), findsNothing);
      await tester.tap(find.text('Essay structure'));
      await tester.pumpAndSettle();
      expect(find.text('Start with an introduction.'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Speaking'));
      await tester.tap(find.text('Speaking'));
      await tester.pumpAndSettle();
      expect(find.text('No lessons in this category yet.'), findsOneWidget);
    },
  );

  testWidgets('dashboard category opens lessons directly and retries errors', (
    tester,
  ) async {
    final repository = _Repository()..failLessons = true;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GeneralLessonsCarouselWidget(repository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();
    repository.requests.clear();
    await tester.tap(find.text('Writing'));
    await tester.pumpAndSettle();
    expect(find.byType(GeneralLessonCategoryScreen), findsOneWidget);
    expect(find.text('Could not load lessons.'), findsOneWidget);
    repository.failLessons = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Essay structure'), findsOneWidget);
    expect(repository.requests, ['writing', 'writing']);
  });
}
