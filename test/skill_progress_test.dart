import 'package:easy_english/features/dashboard/domain/entities/dashboard_stats.dart';
import 'package:easy_english/features/dashboard/domain/entities/skill_progress.dart';
import 'package:easy_english/features/dashboard/presentation/screens/skill_progress_screen.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/learning_progress_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'earned layers use assessed bands and contiguous roadmap completion',
    () {
      final stats = DashboardStats.fromJson({
        'skill_progress': {
          'skills': {
            'listening': {'foundation': true},
            'reading': {'band': 7.5},
            'writing': {'band': 8},
            'speaking': {'band': 0},
          },
          'grammar': {
            'A1': {'completed': 3, 'total': 3},
            'A2': {'completed': 1, 'total': 3},
            'B1': {'completed': 3, 'total': 3},
          },
        },
        'skill_pyramid': {'speaking': 6.0},
      });
      final progress = stats.skillProgress!;
      expect(progress.layersFor(ProgressSkill.listening), 1);
      expect(progress.layersFor(ProgressSkill.reading), 5);
      expect(progress.layersFor(ProgressSkill.writing), 6);
      expect(progress.layersFor(ProgressSkill.speaking), 0);
      expect(progress.layersFor(ProgressSkill.grammar), 1);
      expect(progress.layersFor(ProgressSkill.vocabulary), 0);
      expect(progress.completedLayers, 13);
      expect(progress.overallLayers, 2);
    },
  );

  test('Vocabulary layers follow the distinct words learned thresholds', () {
    final progress = SkillProgress.fromJson({
      'vocabulary': {'learned_words': 100},
    });
    expect(progress.layersFor(ProgressSkill.vocabulary), 4);
    expect(progress.completedLayers, 4);
    expect(SkillProgress.totalLayers, 36);

    const fewerWords = SkillProgress(
      vocabulary: VocabularySkillProgress(learnedWords: 24),
    );
    expect(fewerWords.layersFor(ProgressSkill.vocabulary), 1);

    const both = SkillProgress(
      vocabulary: VocabularySkillProgress(learnedWords: 500),
    );
    expect(both.layersFor(ProgressSkill.vocabulary), 6);
  });

  testWidgets('a recorded assessed band completes the Speaking pyramid', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: SkillProgressScreen(
          initialProgress: const SkillProgress(),
          recordBand: (skill, band) async {
            expect(skill, ProgressSkill.speaking);
            expect(band, 8);
            return SkillProgress(
              assessments: {skill: SkillAssessment(band: band, recorded: true)},
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Speaking'));
    await tester.pumpAndSettle();
    final button = find.text('Record an assessed band');
    await tester.scrollUntilVisible(button, 180);
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '8.2');
    await tester.tap(find.text('Save band'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a whole or half band from 1 to 9.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField), '8');
    await tester.tap(find.text('Save band'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.byType(GlassPyramidPreview), -180);
    final preview = tester.widget<GlassPyramidPreview>(
      find.byType(GlassPyramidPreview),
    );
    expect(preview.layers, 6);
    expect(preview.glow, isTrue);
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Recorded band 8.0'), findsOneWidget);
  });
}
