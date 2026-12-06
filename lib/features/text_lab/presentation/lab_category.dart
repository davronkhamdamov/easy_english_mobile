import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../design_system/components/badge/ds_badge.dart';
import '../../grammar/presentation/screens/grammar_article_screen.dart';
import '../../grammar/presentation/screens/grammar_roadmap_screen.dart';
import '../../sentence_builder/presentation/screens/sentence_builder_screen.dart';
import '../../speaking/presentation/screens/speaking_screen.dart';
import '../../writing/presentation/screens/writing_screen.dart';
import '../../youtube_listening/presentation/screens/youtube_listening_screen.dart';
import 'screens/grammar_breakdown_screen.dart';
import 'screens/ielts_article_test_screen.dart';

/// Activities with a standalone destination, an inline preview, or both.
enum LabCategory {
  all,
  ieltsTestingLab,
  lookupWords,
  richMarkdown,
  sponsoredAds,
  sentenceBuilder,
  writingTask1Lab,
  writingLab,
  speakingLab,
  grammarDiagnostics,
  listeningLab,
  grammarBreakdown,
}

extension LabCategoryMeta on LabCategory {
  String get label => _details.label;
  String get title => _details.title;
  String get subtitle => _details.subtitle;
  String get badgeText => _details.badgeText;
  DSBadgeVariant get badgeVariant => _details.badgeVariant;
  Color get accentColor => _details.accentColor;
  List<String> get featureTags => _details.featureTags;
  String get group => _details.group;
  Widget? get standaloneScreen => _details.standaloneScreen;
  IconData get icon => _details.icon;

  _LabCategoryDetails get _details => switch (this) {
    LabCategory.all => const (
      label: 'All Activities',
      title: 'Experiment',
      subtitle: 'Choose an activity to practise your English.',
      badgeText: 'HUB',
      badgeVariant: DSBadgeVariant.primary,
      accentColor: AppColors.primary,
      featureTags: ['All Tools', 'Interactive Labs'],
      group: 'All',
      standaloneScreen: null,
      icon: Icons.grid_view_rounded,
    ),
    LabCategory.ieltsTestingLab => const (
      label: 'IELTS Reading',
      title: 'IELTS Academic Reading',
      subtitle:
          'Simulate authentic IELTS tests using rich article passages with Multiple Choice, Fill in Blanks, True/False/Not Given, Matching Headings & Features.',
      badgeText: 'FULL EXAM SIMULATOR',
      badgeVariant: DSBadgeVariant.success,
      accentColor: AppColors.accentIndigo,
      featureTags: ['Passage Simulator', '4 Question Types', 'Instant Grading'],
      group: 'IELTS Exam',
      standaloneScreen: IeltsArticleTestScreen(),
      icon: Icons.assignment_turned_in_rounded,
    ),
    LabCategory.lookupWords => const (
      label: 'Look Up Words',
      title: 'Read and Learn New Words',
      subtitle:
          'Tap any word in real time to trigger live IPA phonetics, instant dictionary definition & bookmarking.',
      badgeText: 'READING',
      badgeVariant: DSBadgeVariant.primary,
      accentColor: AppColors.primary,
      featureTags: [
        'IPA Phonetics',
        'Instant Definition',
        'Audio Playback',
        'Bookmarking',
      ],
      group: 'Text & Reading',
      standaloneScreen: null,
      icon: Icons.text_snippet_rounded,
    ),
    LabCategory.richMarkdown => const (
      label: 'Grammar Lessons',
      title: 'Grammar Lessons',
      subtitle:
          'Learn grammar with clear explanations, examples, and practice questions.',
      badgeText: 'GRAMMAR',
      badgeVariant: DSBadgeVariant.primary,
      accentColor: AppColors.success,
      featureTags: ['Explanations', 'Examples', 'Practice Questions'],
      group: 'Text & Reading',
      standaloneScreen: GrammarArticleScreen(),
      icon: Icons.auto_stories_rounded,
    ),
    LabCategory.sponsoredAds => const (
      label: 'Sponsored Ads',
      title: 'Sponsored Learning Partner (Native Ad)',
      subtitle:
          'High-quality curated educational tools & Cambridge IELTS official practice resources.',
      badgeText: 'SPONSORED',
      badgeVariant: DSBadgeVariant.neutral,
      accentColor: AppColors.accentSlate,
      featureTags: ['Official Cambridge', 'Curated Partners', 'AdMob Banner'],
      group: 'Media & Tools',
      standaloneScreen: null,
      icon: Icons.campaign_rounded,
    ),
    LabCategory.sentenceBuilder => const (
      label: 'Sentence Builder',
      title: 'Sentence Builder',
      subtitle:
          'Construct high-scoring sentences using target IELTS vocabulary and receive instant AI grammar analysis.',
      badgeText: 'INTERACTIVE BUILDER',
      badgeVariant: DSBadgeVariant.warning,
      accentColor: AppColors.accentAmber,
      featureTags: ['Target Vocab', 'AI Syntax Check'],
      group: 'AI & Practice',
      standaloneScreen: SentenceBuilderScreen(),
      icon: Icons.construction_rounded,
    ),
    LabCategory.writingTask1Lab => const (
      label: 'Writing Task 1',
      title: 'IELTS Writing Task 1',
      subtitle:
          'Analyze bar charts, line graphs, and process diagrams with 150-word targeted Task Achievement, data comparison, and trend vocabulary.',
      badgeText: 'TASK 1 REPORT (150W)',
      badgeVariant: DSBadgeVariant.warning,
      accentColor: AppColors.accentSky,
      featureTags: ['Bar Charts', 'Process Flows', '150-Word Rubric'],
      group: 'IELTS Exam',
      standaloneScreen: WritingScreen(initialTaskType: 'task1'),
      icon: Icons.bar_chart_rounded,
    ),
    LabCategory.writingLab => const (
      label: 'Writing Task 2',
      title: 'IELTS Writing Task 2',
      subtitle:
          'Write an essay and get feedback on your ideas, organisation, vocabulary, and grammar.',
      badgeText: 'TASK 2 ESSAY (250W)',
      badgeVariant: DSBadgeVariant.primary,
      accentColor: AppColors.accentPurple,
      featureTags: ['Essay Practice', 'Writing Feedback', 'Vocabulary'],
      group: 'IELTS Exam',
      standaloneScreen: WritingScreen(initialTaskType: 'task2'),
      icon: Icons.edit_note_rounded,
    ),
    LabCategory.speakingLab => const (
      label: 'Speaking & Voice',
      title: 'Speaking and Pronunciation',
      subtitle:
          'Record your answers to speaking prompts and review your feedback.',
      badgeText: 'VOICE AI',
      badgeVariant: DSBadgeVariant.primary,
      accentColor: AppColors.accentPink,
      featureTags: ['Speaking Prompts', 'Recording', 'Feedback'],
      group: 'AI & Practice',
      standaloneScreen: SpeakingScreen(),
      icon: Icons.mic_rounded,
    ),
    LabCategory.grammarDiagnostics => const (
      label: 'Grammar Diagnostics',
      title: 'Grammar Practice',
      subtitle: 'Explore grammar topics and practise what you have learned.',
      badgeText: 'PRACTICE',
      badgeVariant: DSBadgeVariant.success,
      accentColor: AppColors.accentTeal,
      featureTags: ['Grammar Topics', 'Rule Explanations', 'Exercises'],
      group: 'AI & Practice',
      standaloneScreen: GrammarRoadmapScreen(),
      icon: Icons.spellcheck_rounded,
    ),
    LabCategory.grammarBreakdown => const (
      label: 'Grammar Breakdown',
      title: 'Grammar Breakdown',
      subtitle: 'Explore complex sentences by opening clauses inside clauses.',
      badgeText: 'PROTOTYPE',
      badgeVariant: DSBadgeVariant.primary,
      accentColor: AppColors.accentIndigo,
      featureTags: ['Clause Types', 'Subjects & Verbs'],
      group: 'Text & Reading',
      standaloneScreen: GrammarBreakdownScreen(),
      icon: Icons.account_tree_outlined,
    ),
    LabCategory.listeningLab => const (
      label: 'Listening Practice',
      title: 'Video and Listening',
      subtitle:
          'Synchronized video playback with interactive clickable subtitle text for native immersive listening.',
      badgeText: 'IMMERSIVE MEDIA',
      badgeVariant: DSBadgeVariant.primary,
      accentColor: AppColors.accentOrange,
      featureTags: ['Clickable Subtitles', 'Playback Speed', 'Synced Media'],
      group: 'Media & Tools',
      standaloneScreen: YoutubeListeningScreen(),
      icon: Icons.play_circle_outline_rounded,
    ),
  };
}

typedef _LabCategoryDetails = ({
  String label,
  String title,
  String subtitle,
  String badgeText,
  DSBadgeVariant badgeVariant,
  Color accentColor,
  List<String> featureTags,
  String group,
  Widget? standaloneScreen,
  IconData icon,
});
