import 'package:easy_english/features/dashboard/domain/entities/daily_quest.dart';
import 'package:easy_english/features/dashboard/domain/entities/dashboard_stats.dart';
import 'package:easy_english/features/dashboard/domain/entities/skill_progress.dart';
import 'package:easy_english/features/practice/presentation/widgets/ielts_exam_tests_section_widget.dart';
import 'package:easy_english/features/profile/data/datasources/chatgpt_connection_remote_data_source.dart';
import 'package:easy_english/features/word_bank/data/repositories/word_bank_repository_impl.dart';
import 'package:easy_english/features/word_bank/domain/entities/flashcard_item.dart';
import 'package:easy_english/features/youtube_listening/presentation/screens/youtube_listening_screen.dart';
import 'package:easy_english/features/grammar/presentation/widgets/grammar_topic_card.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_english/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:easy_english/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:easy_english/features/dashboard/domain/entities/achievement_motivation.dart';
import 'package:easy_english/features/dashboard/domain/entities/learning_path.dart';
import 'package:easy_english/features/dashboard/presentation/screens/yearly_activity_screen.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/daily_quests_streak_card.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/dashboard_stat_cards_widget.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/essential_vocabularies_section_widget.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/learning_progress_model.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/grammar_banner_carousel_widget.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/monthly_progress_card_widget.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/new_dashboard_header_widget.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/quick_action_item_tile.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/quick_actions_grid_widget.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/skill_activity_progress_card_widget.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/study_time_progress_card_widget.dart';
import 'package:easy_english/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:easy_english/features/sentence_builder/presentation/screens/sentence_builder_screen.dart';
import 'package:easy_english/features/word_bank/presentation/screens/vocabulary_screen.dart';
import 'package:easy_english/features/grammar/domain/entities/grammar_topic.dart';
import 'package:easy_english/design_system/design_system.dart';

class _UnavailableQuestRepository extends DashboardRepositoryImpl {
  @override
  Future<DailyQuestData> fetchDailyQuestToday() async => throw Exception('Unavailable');

  @override
  Future<DashboardStats> fetchDashboardStats() async => const DashboardStats(
    learnedGrammarCount: 3,
    learnedVocabularyCount: 7,
    learningTimeWeekSeconds: 0,
    activityYear: 2026,
    dailyActivity: [],
    skillProgress: SkillProgress(
      assessments: {ProgressSkill.listening: SkillAssessment(foundation: true)},
      vocabulary: VocabularySkillProgress(correctContextAnswers: 1),
    ),
  );
}

class _HomeWordBankRepository extends WordBankRepositoryImpl {
  @override
  Future<List<FlashcardItem>> getDueFlashcards() async => [];

  @override
  Future<List<FlashcardItem>> getWordBankItems() async => const [
    FlashcardItem(
      id: '1',
      word: 'learn',
      phonetic: '',
      cefrLevel: 'A1',
      definition: 'Gain knowledge.',
      example: 'I learn every day.',
    ),
  ];
}

class _ChatGptConnection extends ChatGptConnectionRemoteDataSource {
  _ChatGptConnection(this.linked);

  final bool linked;

  @override
  Future<bool> isLinked() async => linked;
}

void main() {
  testWidgets('Home opens the learner’s six skill pyramids', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DashboardScreen(
          repository: _UnavailableQuestRepository(),
          wordBankRepository: _HomeWordBankRepository(),
          chatGptConnection: _ChatGptConnection(true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 of 36 milestones earned'), findsOneWidget);

    await tester.tap(find.text('Overall Progress'));
    await tester.pumpAndSettle();

    expect(find.text('Skill Progress'), findsOneWidget);
    for (final skill in ProgressSkill.values) {
      expect(find.text(skill.label), findsOneWidget);
    }
    await tester.tap(find.text('Listening'));
    await tester.pumpAndSettle();
    final pyramid = tester.getRect(find.byType(GlassPyramidPreview));
    final image = applyBoxFit(BoxFit.contain, const Size(800, 620), pyramid.size);
    await tester.tapAt(
      Offset(
        pyramid.center.dx,
        pyramid.center.dy - image.destination.height * .29,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Follow complex academic speech and recognise attitudes or purpose.'),
      findsOneWidget,
    );
    expect(find.textContaining('Upcoming'), findsNothing);

    final foundation = find.widgetWithText(ChoiceChip, 'Foundation');
    await tester.ensureVisible(foundation);
    await tester.tap(foundation);
    await tester.pumpAndSettle();
    expect(find.text('Foundation · Earned'), findsOneWidget);
    expect(
      find.text('Understand individual words and some familiar phrases.'),
      findsOneWidget,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vocabulary'));
    await tester.pumpAndSettle();
    expect(find.text('Vocabulary Progress'), findsOneWidget);
    final vocabularyGoal = find.text('Use a word accurately in a sentence of your own.');
    await tester.scrollUntilVisible(vocabularyGoal, 120);
    expect(vocabularyGoal, findsOneWidget);
    expect(find.textContaining('Upcoming'), findsNothing);
    expect(find.byType(TextFormField), findsNothing);
    await tester.scrollUntilVisible(find.text('Practise using words'), 150);
    expect(find.text('Practise meanings in context'), findsOneWidget);
    expect(find.text('Practise using words'), findsOneWidget);
  });

  testWidgets('Home notice opens the ChatGPT linking option in Profile', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: DashboardScreen(
          repository: _UnavailableQuestRepository(),
          wordBankRepository: _HomeWordBankRepository(),
          chatGptConnection: _ChatGptConnection(false),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Link ChatGPT to save practice reports'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Link ChatGPT'));
    await tester.pumpAndSettle();
    expect(find.text('One-time link code'), findsOneWidget);
  });

  group('Dashboard Feature Architecture Tests', () {
    late DashboardRemoteDataSource remoteDataSource;
    late DashboardRepositoryImpl repository;

    setUp(() {
      remoteDataSource = DashboardRemoteDataSourceImpl();
      repository = DashboardRepositoryImpl(remoteDataSource: remoteDataSource);
    });

    test(
      'getLearningPathToday returns valid domain LearningPathResponse entity',
      () async {
        final result = await repository.getLearningPathToday();

        expect(result, isA<LearningPathResponse>());
        expect(result.todayPlan.tasks, isNotEmpty);
        expect(result.todayPlan.dailyGoalMinutes, equals(30));
        expect(result.tomorrowPlan.tasks, isNotEmpty);
      },
    );

    test(
      'getMotivationOverview returns valid domain AchievementMotivationOverview entity',
      () async {
        final result = await repository.getMotivationOverview();

        expect(result, isA<AchievementMotivationOverview>());
        expect(result.streakInfo.streakCount, isA<int>());
        expect(result.unlockedBadges, isA<List>());
        expect(result.lockedBadges, isA<List>());
        expect(result.motivationalCards, isA<List>());
      },
    );

    test('activateStreakFreeze returns true', () async {
      final result = await repository.activateStreakFreeze();
      expect(result, isTrue);
    });

    test('fetchDailyQuestToday propagates failure instead of returning a static test', () async {
      await expectLater(repository.fetchDailyQuestToday(), throwsA(anything));
    });

    test('completeDailyQuest propagates failure instead of fabricating completion', () async {
      await expectLater(repository.completeDailyQuest(), throwsA(anything));
    });
  });

  group('Quick Actions Widget Tests', () {
    testWidgets('Home ends with shortcuts and learning counts', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.android),
          home: DashboardScreen(
            repository: _UnavailableQuestRepository(),
            wordBankRepository: _HomeWordBankRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final shortcuts = find.byType(QuickActionsGridWidget);
      final grid = find.descendant(
        of: shortcuts,
        matching: find.byType(GridView),
      );
      int columns() =>
          (tester.widget<GridView>(grid).gridDelegate
                  as SliverGridDelegateWithFixedCrossAxisCount)
              .crossAxisCount;
      expect(columns(), 4);
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpAndSettle();
      expect(columns(), 4);

      final tiles = find.descendant(
        of: shortcuts,
        matching: find.byType(QuickActionItemTile),
      );
      expect(
        tester.widgetList<QuickActionItemTile>(tiles).map((tile) => tile.label),
        [
          'Sentence Builder',
          'Word Bank',
          'Learned Words',
          'Learned Grammar',
          'Review Due',
          'Continue Practice',
          'Speaking Part 1',
        ],
      );
      expect(
        tester.widgetList<QuickActionItemTile>(tiles).map((tile) => tile.count),
        [null, '1', '7', '3', '0', null, null],
      );
      expect(find.byType(DashboardStatCardsWidget), findsNothing);
      expect(
        tester.getTopLeft(shortcuts).dy,
        greaterThan(tester.getBottomLeft(find.text('Learning activity')).dy),
      );

      final sentenceBuilder = find.widgetWithText(
        QuickActionItemTile,
        'Sentence Builder',
      );
      await tester.ensureVisible(sentenceBuilder);
      await tester.pumpAndSettle();
      await tester.tap(sentenceBuilder);
      await tester.pumpAndSettle();

      expect(find.byType(SentenceBuilderScreen), findsOneWidget);
    });

    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      testWidgets('YouListen navigation opens a page on $platform', (tester) async {
        await tester.pumpWidget(MaterialApp(
          theme: ThemeData(platform: platform),
          home: DashboardScreen(repository: _UnavailableQuestRepository()),
        ));
        await tester.pumpAndSettle();

        await tester.tap(
          find.widgetWithText(NavigationDestination, 'YouListen'),
        );
        await tester.pumpAndSettle();

        expect(find.byType(YoutubeListeningScreen), findsOneWidget);
        expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('QuickActionItemTile renders label and icon and handles tap', (
      WidgetTester tester,
    ) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuickActionItemTile(
              label: 'Writing',
              icon: Icons.edit_note_rounded,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Writing'), findsOneWidget);
      expect(find.byIcon(Icons.edit_note_rounded), findsOneWidget);

      await tester.tap(find.text('Writing'));
      expect(tapped, isTrue);
    });

    testWidgets('Quick actions top-align single-line and wrapped labels', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: QuickActionsGridWidget(
              maxLabelLines: 2,
              modules: [
                QuickActionModuleData(
                  key: 'sentence',
                  label: 'Sentence Builder',
                  icon: Icons.extension_outlined,
                ),
                QuickActionModuleData(
                  key: 'words',
                  label: 'Words',
                  icon: Icons.style_outlined,
                  count: '0',
                ),
              ],
            ),
          ),
        ),
      );

      final sentenceBuilder = tester.getRect(find.text('Sentence Builder'));
      final words = tester.getRect(find.text('Words'));
      expect(sentenceBuilder.height, greaterThan(words.height));
      expect(sentenceBuilder.top, words.top);
    });

    testWidgets(
      'QuickActionsGridWidget renders 8 IELTS feature module quick actions',
      (WidgetTester tester) async {
        String? tappedModule;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuickActionsGridWidget(
                title: 'Quick actions',
                onModuleTap: (key) => tappedModule = key,
              ),
            ),
          ),
        );

        expect(find.text('Quick actions'), findsOneWidget);

        expect(find.text('AI Coach'), findsOneWidget);
        expect(find.text('Writing'), findsOneWidget);
        expect(find.text('Speaking'), findsOneWidget);
        expect(find.text('Placement'), findsOneWidget);
        expect(find.text('Grammar'), findsOneWidget);
        expect(find.text('Sentence'), findsOneWidget);
        expect(find.text('Word Bank'), findsOneWidget);
        expect(find.text('Mock Exam'), findsOneWidget);

        await tester.tap(find.text('AI Coach'));
        expect(tappedModule, equals('ai_coach'));
      },
    );
  });

  group('App Store Inspired Dashboard Widgets Tests', () {
    testWidgets(
      'NewDashboardHeaderWidget renders greeting name and handles notification tap',
      (WidgetTester tester) async {
        bool notificationTapped = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: NewDashboardHeaderWidget(
                userName: 'VICTOR',
                onNotificationTap: () => notificationTapped = true,
              ),
            ),
          ),
        );

        expect(find.text('Hello, VICTOR'), findsOneWidget);
        expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);

        await tester.tap(find.byIcon(Icons.notifications_none_rounded));
        expect(notificationTapped, isTrue);
      },
    );

    testWidgets(
      'GrammarBannerCarouselWidget renders section header and grammar cards',
      (WidgetTester tester) async {
        bool headerTapped = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: GrammarBannerCarouselWidget(
                  topics: const [
                    GrammarTopic(
                      id: 't1',
                      title: 'Conditionals & Inversion',
                      description: 'Master hypothetical conditions',
                      cefrLevel: 'B2',
                      category: 'Complex Sentences',
                      orderIndex: 1,
                    ),
                    GrammarTopic(
                      id: 't2',
                      title: 'There Is and There Are',
                      description: 'Say what you can find in a place.',
                      cefrLevel: 'A1',
                    ),
                  ],
                  onSeeAllTap: () => headerTapped = true,
                ),
              ),
            ),
          ),
        );

        expect(find.text('Grammars'), findsOneWidget);
        expect(find.text('Conditionals & Inversion'), findsAtLeastNWidgets(1));

        final cards = find.byType(GrammarTopicCard);
        expect(cards, findsNWidgets(2));
        expect(tester.getSize(cards.first).height, tester.getSize(cards.last).height);
        expect(find.text('Exercise mastery 0%'), findsNWidgets(2));
        expect(find.text('Read Article'), findsNWidgets(2));

        await tester.tap(find.text('Grammars'));
        expect(headerTapped, isTrue);
      },
    );

    testWidgets(
      'EssentialVocabulariesSectionWidget renders section header and vocabulary rows',
      (WidgetTester tester) async {
        bool headerTapped = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: EssentialVocabulariesSectionWidget(
                  onSeeAllTap: () => headerTapped = true,
                ),
              ),
            ),
          ),
        );

        expect(find.text('Vocabularies'), findsOneWidget);
        expect(find.text('Top 200 Academic Words'), findsOneWidget);

        await tester.tap(find.text('Vocabularies'));
        expect(headerTapped, isTrue);
      },
    );

    testWidgets(
      'DashboardStatCardsWidget renders Learned Grammar and Learned Vocabularies cards',
      (WidgetTester tester) async {
        bool grammarTapped = false;
        bool vocabTapped = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: DashboardStatCardsWidget(
                grammarCount: '14',
                grammarUnit: 'topics',
                grammarTitle: 'Learned Grammar',
                grammarSubtitle: 'Updated today',
                vocabCount: '190',
                vocabUnit: 'words',
                vocabTitle: 'Learned Vocabularies',
                vocabSubtitle: '31 min ago',
                onGrammarTap: () => grammarTapped = true,
                onVocabTap: () => vocabTapped = true,
              ),
            ),
          ),
        );

        expect(find.text('Learned Grammar'), findsOneWidget);
        expect(find.text('14'), findsOneWidget);
        expect(find.text('topics'), findsOneWidget);
        expect(find.text('Updated today'), findsOneWidget);

        expect(find.text('Learned Vocabularies'), findsOneWidget);
        expect(find.text('31 min ago'), findsOneWidget);
        expect(find.text('190'), findsOneWidget);
        expect(find.text('words'), findsOneWidget);

        await tester.tap(find.text('Learned Grammar'));
        expect(grammarTapped, isTrue);

        await tester.tap(find.text('Learned Vocabularies'));
        expect(vocabTapped, isTrue);
      },
    );

    testWidgets(
      'DailyQuestsStreakCard renders streak count, weekly days, and either reading or listening quest',
      (WidgetTester tester) async {
        bool readingTapped = false;
        bool listeningTapped = false;
        bool streakTapped = false;

        // 1. On a Reading day: Only 1 Reading Test is shown, NOT listening
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: DailyQuestsStreakCard(
                  streakCount: 5,
                  testType: DailyTestQuestType.reading,
                  onReadingTap: () => readingTapped = true,
                  onListeningTap: () => listeningTapped = true,
                  onStreakTap: () => streakTapped = true,
                ),
              ),
            ),
          ),
        );

        // Header & streak
        expect(find.text('Daily Quest'), findsOneWidget);
        expect(find.text('5 Days'), findsOneWidget);
        expect(find.byKey(const Key('streak_pill')), findsOneWidget);

        // Weekly tracker days
        expect(find.text('Mon'), findsOneWidget);
        expect(find.text('Sun'), findsOneWidget);

        // Only Reading quest is rendered, not Listening
        expect(find.text('1 Reading Test'), findsOneWidget);
        expect(find.text('1 Listening Test'), findsNothing);
        expect(find.text('Academic Passage • ~15 mins'), findsOneWidget);
        // Ensure no checkbox or manual check icon is present
        expect(find.byKey(const Key('quest_checkbox_reading')), findsNothing);
        expect(find.byType(Checkbox), findsNothing);

        // Test taps
        await tester.tap(find.byKey(const Key('streak_pill')));
        expect(streakTapped, isTrue);

        await tester.tap(find.byKey(const Key('quest_start_reading')));
        expect(readingTapped, isTrue);

        // 2. On a Listening day: Only 1 Listening Test is shown, NOT reading
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: DailyQuestsStreakCard(
                  streakCount: 5,
                  testType: DailyTestQuestType.listening,
                  onReadingTap: () => readingTapped = true,
                  onListeningTap: () => listeningTapped = true,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('1 Listening Test'), findsOneWidget);
        expect(find.text('1 Reading Test'), findsNothing);
        expect(find.text('Section 1 Practice • ~12 mins'), findsOneWidget);

        await tester.tap(find.byKey(const Key('quest_start_listening')));
        expect(listeningTapped, isTrue);
      },
    );

    testWidgets(
      'DailyQuestsStreakCard displays solved state when isCompleted is true and reveals celebration banner',
      (WidgetTester tester) async {
        // Pending state: user has not solved the test yet
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: DailyQuestsStreakCard(
                  streakCount: 5,
                  testType: DailyTestQuestType.reading,
                  isCompleted: false,
                ),
              ),
            ),
          ),
        );

        // Pending state: user has not solved the test yet
        expect(find.text("Today's Goal"), findsNothing);
        expect(find.text('0 of 1 completed'), findsNothing);
        expect(find.text('Start'), findsOneWidget);
        expect(find.text('Done'), findsNothing);

        // Solved state: user completed the test
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: DailyQuestsStreakCard(
                  streakCount: 5,
                  testType: DailyTestQuestType.reading,
                  isCompleted: true,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text("Today's Goal"), findsNothing);
        expect(find.text('1 of 1 completed'), findsNothing);
        expect(find.text('Done'), findsOneWidget);
        expect(find.text('Daily quest completed! Streak active for today 🔥'), findsOneWidget);
      },
    );

    testWidgets(
      'DashboardScreen shows retry when daily quest cannot load',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: DashboardScreen(repository: _UnavailableQuestRepository()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DailyQuestsStreakCard), findsNothing);
        expect(find.text('Could not load daily quest.'), findsOneWidget);
      },
    );

    testWidgets(
      'DashboardScreen does not render learning time card',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: DashboardScreen(repository: _UnavailableQuestRepository()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(StudyTimeProgressCardWidget), findsNothing);
        expect(find.text('Learning time • this week'), findsNothing);
      },
    );

    testWidgets(
      'MonthlyProgressCardWidget renders month labels, glowing dot matrix, gauge and title',
      (WidgetTester tester) async {
        bool cardTapped = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: MonthlyProgressCardWidget(
                months: const ['Jan', 'Feb', 'Mar'],
                gaugeNumber: '2',
                title: 'Monthly Progress',
                subtitle: '18 active days this term',
                onTap: () => cardTapped = true,
              ),
            ),
          ),
        );

        expect(find.text('Jan'), findsOneWidget);
        expect(find.text('Feb'), findsOneWidget);
        expect(find.text('Mar'), findsOneWidget);
        expect(find.text('Monthly Progress'), findsOneWidget);
        expect(find.text('18 active days this term'), findsOneWidget);
        expect(find.text('2'), findsOneWidget);

        await tester.tap(find.text('Monthly Progress'));
        expect(cardTapped, isTrue);
      },
    );

    testWidgets(
      'StudyTimeProgressCardWidget renders digital time readout, category breakdown and handles tap',
      (WidgetTester tester) async {
        bool cardTapped = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StudyTimeProgressCardWidget(
                totalTime: '01:47:19',
                grammarTime: '57m',
                vocabTime: '24m',
                practiceTime: '26m',
                onTap: () => cardTapped = true,
              ),
            ),
          ),
        );

        expect(find.text('01:47:19'), findsOneWidget);
        expect(find.text('57m'), findsOneWidget);
        expect(find.text('24m'), findsOneWidget);
        expect(find.text('26m'), findsOneWidget);

        await tester.tap(find.text('01:47:19'));
        expect(cardTapped, isTrue);
      },
    );

    testWidgets(
      'StudyTimeProgressCardWidget shows tooltips for grammar, vocabulary, and listening when clicking bars',
      (WidgetTester tester) async {
        LearningTimeSegment? tappedSegment;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StudyTimeProgressCardWidget(
                title: 'Learning time',
                totalTime: '01:47:19',
                grammarTime: '57m',
                vocabTime: '24m',
                listeningTime: '26m',
                onSegmentTap: (segment) => tappedSegment = segment,
              ),
            ),
          ),
        );

        // Verify title
        expect(find.text('Learning time'), findsOneWidget);

        // Verify Tooltip widgets exist for all 3 categories
        expect(find.byKey(const Key('study_time_bar_grammar')), findsOneWidget);
        expect(find.byKey(const Key('study_time_bar_vocabulary')), findsOneWidget);
        expect(find.byKey(const Key('study_time_bar_listening')), findsOneWidget);

        // 1. Click Grammar bar -> shows Grammar tooltip
        await tester.tap(find.byKey(const Key('study_time_bar_grammar')));
        await tester.pump();
        expect(find.text('Grammar: 57m practised'), findsOneWidget);
        expect(tappedSegment?.key, equals('grammar'));
        expect(tappedSegment?.label, equals('Grammar'));

        // 2. Click Vocabulary bar -> shows Vocabulary tooltip
        await tester.tap(find.byKey(const Key('study_time_bar_vocabulary')));
        await tester.pump();
        expect(find.text('Vocabulary: 24m practised'), findsOneWidget);
        expect(tappedSegment?.key, equals('vocabulary'));
        expect(tappedSegment?.label, equals('Vocabulary'));

        // 3. Click Listening bar -> shows Listening tooltip
        await tester.tap(find.byKey(const Key('study_time_bar_listening')));
        await tester.pump();
        expect(find.text('Listening: 26m practised'), findsOneWidget);
        expect(tappedSegment?.key, equals('listening'));
        expect(tappedSegment?.label, equals('Listening'));
      },
    );

    testWidgets(
      'StudyTimeProgressCardWidget shows tooltips when tapping breakdown duration texts',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: StudyTimeProgressCardWidget(
                totalTime: '01:47:19',
                grammarTime: '57m',
                vocabTime: '24m',
                practiceTime: '26m',
              ),
            ),
          ),
        );

        // Tap the breakdown "57m"
        await tester.tap(find.byKey(const Key('study_time_breakdown_grammar')));
        await tester.pump();
        expect(find.text('Grammar: 57m practised'), findsOneWidget);

        // Tap the breakdown "24m"
        await tester.tap(find.byKey(const Key('study_time_breakdown_vocabulary')));
        await tester.pump();
        expect(find.text('Vocabulary: 24m practised'), findsOneWidget);

        // Tap the breakdown "26m"
        await tester.tap(find.byKey(const Key('study_time_breakdown_listening')));
        await tester.pump();
        expect(find.text('Listening: 26m practised'), findsOneWidget);
      },
    );

    testWidgets(
      'SkillActivityProgressCardWidget renders title and activity grid',
      (WidgetTester tester) async {
        bool cardTapped = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SkillActivityProgressCardWidget(
                title: 'Learning activity',
                onTap: () => cardTapped = true,
              ),
            ),
          ),
        );

        expect(find.text('Learning activity'), findsOneWidget);

        await tester.tap(find.text('Learning activity'));
        expect(cardTapped, isTrue);
      },
    );

    testWidgets(
      'YearlyActivityScreen renders title, year label and 12 month activity grids',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: YearlyActivityScreen(
              title: 'Learning Activity',
              year: '2026',
            ),
          ),
        );

        expect(find.text('Learning Activity'), findsAtLeastNWidgets(1));
        expect(find.text('2026'), findsOneWidget);
        expect(find.text('Jan'), findsOneWidget);
        expect(find.text('Dec'), findsOneWidget);
      },
    );

    for (final theme in [AppTheme.lightThemeFor(), AppTheme.darkThemeFor()]) {
      testWidgets(
        'YearlyActivityScreen and home card match in ${theme.brightness.name} mode',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: YearlyActivityScreen(
                year: '2026',
                dailyActivity: [
                  DailyLearningActivity(
                    date: DateTime(2026, 1, 2),
                    durationSeconds: 60,
                    activityCount: 1,
                  ),
                ],
              ),
            ),
          );

          final january = tester.widget<Wrap>(
            find.descendant(
              of: find.byType(GridView),
              matching: find.byType(Wrap),
            ).first,
          );
          final fills = january.children
              .whereType<Container>()
              .take(2)
              .map((tile) => (tile.decoration! as BoxDecoration).color!);
          final background = theme.scaffoldBackgroundColor;
          final contrasts = fills.map((fill) {
            final tileLuminance = Color.alphaBlend(fill, background)
                .computeLuminance();
            final backgroundLuminance = background.computeLuminance();
            final (lighter, darker) = theme.brightness == Brightness.dark
                ? (tileLuminance, backgroundLuminance)
                : (backgroundLuminance, tileLuminance);
            return (lighter + 0.05) / (darker + 0.05);
          }).toList();

          expect(january.children.first, isA<SizedBox>());
          expect(contrasts.first, greaterThan(1.25));
          expect(contrasts.last, greaterThan(contrasts.first));

          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: const Scaffold(body: SkillActivityProgressCardWidget()),
            ),
          );
          final firstRow = tester.widget<Row>(
            find.descendant(
              of: find.byType(SkillActivityProgressCardWidget),
              matching: find.byType(Row),
            ).first,
          );
          final cardTile = firstRow.children.first as Container;
          final cardFill = (cardTile.decoration! as BoxDecoration).color!;
          expect(
            Color.alphaBlend(cardFill, theme.colorScheme.surface),
            Color.alphaBlend(fills.first, background),
          );
        },
      );
    }

    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      testWidgets('Dashboard uses a fixed bottom bar on $platform', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(const Size(400, 700));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final bottomInset = platform == TargetPlatform.iOS ? 34.0 : 0.0;
        tester.view.padding = FakeViewPadding(
          bottom: bottomInset * tester.view.devicePixelRatio,
        );
        addTearDown(tester.view.resetPadding);

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(platform: platform),
            home: DashboardScreen(
              repository: _UnavailableQuestRepository(),
              wordBankRepository: _HomeWordBankRepository(),
              chatGptConnection: _ChatGptConnection(true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final bar = find.byType(NavigationBar);
        expect(bar, findsOneWidget);
        expect(
          tester.widget<Scaffold>(find.byType(Scaffold)).bottomNavigationBar,
          same(tester.widget<NavigationBar>(bar)),
        );
        expect(
          tester
              .widgetList<NavigationDestination>(
                find.descendant(
                  of: bar,
                  matching: find.byType(NavigationDestination),
                ),
              )
              .map((destination) => destination.label),
          [
            'Home',
            'Practice',
            'Vocabulary',
            'Experiment',
            'YouListen',
            'Profile',
          ],
        );
        expect(tester.widget<NavigationBar>(bar).selectedIndex, 0);

        final vocabulary = find.widgetWithText(
          NavigationDestination,
          'Vocabulary',
        );
        expect(
          tester.getBottomLeft(vocabulary).dy,
          tester.getBottomLeft(bar).dy - bottomInset,
        );
        await tester.tap(vocabulary);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.widget<NavigationBar>(bar).selectedIndex, 2);
        expect(find.byType(VocabularyScreen), findsOneWidget);

        final practice = find.widgetWithText(NavigationDestination, 'Practice');
        await tester.tap(practice);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        final practiceTests = find.byType(IeltsExamTestsSectionWidget);
        final position = Scrollable.of(tester.element(practiceTests)).position;
        position.jumpTo(position.maxScrollExtent);
        await tester.pump();

        expect(
          tester.getTopLeft(bar).dy - tester.getBottomLeft(practiceTests).dy,
          16,
        );
      });
    }

    testWidgets(
      'FloatingPillNavBar renders liquid tabs and handles tap callback',
      (WidgetTester tester) async {
        int tappedIndex = -1;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: FloatingPillNavBar(
                currentIndex: 0,
                onTap: (index) => tappedIndex = index,
                items: const [
                  FloatingNavItem(
                    icon: CupertinoIcons.house,
                    activeIcon: CupertinoIcons.house_fill,
                    label: 'Today',
                  ),
                  FloatingNavItem(
                    icon: CupertinoIcons.rocket,
                    label: 'Games',
                  ),
                  FloatingNavItem(
                    icon: CupertinoIcons.square_stack_3d_up,
                    label: 'Apps',
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Today'), findsOneWidget);
        expect(find.text('Games'), findsOneWidget);
        expect(find.text('Apps'), findsOneWidget);

        await tester.tap(find.text('Games'));
        expect(tappedIndex, equals(1));
      },
    );
  });
}
