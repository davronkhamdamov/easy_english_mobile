import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../speaking/domain/entities/speaking_prompt.dart';
import '../../../speaking/presentation/screens/speaking_screen.dart';
import '../../../writing/domain/entities/writing_prompt.dart';
import '../../../writing/presentation/screens/writing_screen.dart';
import '../../domain/entities/exam_enums.dart';
import '../../domain/entities/mock_exam_paper.dart';
import '../../domain/entities/mock_question.dart';
import '../../domain/entities/mock_exam_section.dart';
import '../providers/mock_exam_provider.dart';
import 'listening_practice_screen.dart';
import 'reading_practice_screen.dart';

class MockExamOverviewScreen extends StatefulWidget {
  final MockExamPaper paper;
  final MockExamProvider provider;

  const MockExamOverviewScreen({
    super.key,
    required this.paper,
    required this.provider,
  });

  @override
  State<MockExamOverviewScreen> createState() => _MockExamOverviewScreenState();
}

class _MockExamOverviewScreenState extends State<MockExamOverviewScreen> {
  static const _skills = [
    MockSkill.reading,
    MockSkill.listening,
    MockSkill.writing,
    MockSkill.speaking,
  ];

  MockSkill? _selectedSkill;
  bool _isStarting = false;

  MockExamSection? _sectionFor(MockSkill skill) {
    for (final section in widget.paper.sections) {
      if (section.skill == skill) return section;
    }
    return null;
  }

  Future<void> _startSkill() async {
    final skill = _selectedSkill;
    if (skill == null) return;
    if (_isStarting) return;

    setState(() => _isStarting = true);
    late final MockExamSection section;
    try {
      section = await widget.provider.fetchSkillSection(
        paperId: widget.paper.id,
        skill: skill,
        examType: widget.paper.examType,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isStarting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load ${skill.displayName}. Please try again.')),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _isStarting = false);

    final route = switch (skill) {
      MockSkill.reading => MaterialPageRoute<void>(
        builder: (_) => ReadingPracticeScreen(
          paper: widget.paper,
          section: section,
          examType: widget.paper.examType,
          provider: widget.provider,
        ),
      ),
      MockSkill.listening => MaterialPageRoute<void>(
        builder: (_) => ListeningPracticeScreen(
          paper: widget.paper,
          section: section,
          examType: widget.paper.examType,
          provider: widget.provider,
        ),
      ),
      MockSkill.writing => MaterialPageRoute<void>(
        builder: (_) => WritingScreen(
          initialTaskType: _writingTaskType(section),
          initialPrompt: _writingPrompt(section),
        ),
      ),
      MockSkill.speaking => MaterialPageRoute<void>(
        builder: (_) => SpeakingScreen(initialPrompts: _speakingPrompts(section)),
      ),
      MockSkill.fullMock => null,
    };
    if (route != null) Navigator.push(context, route);
  }

  String _writingTaskType(MockExamSection section) {
    final questions = section.allQuestions;
    final text =
        '${section.title} ${questions.isEmpty ? '' : questions.first.prompt}'
            .toLowerCase();
    return text.contains('task 1') || text.contains('task_1')
        ? 'task1'
        : 'task2';
  }

  WritingPrompt? _writingPrompt(MockExamSection section) {
    final questions = section.allQuestions;
    if (questions.isEmpty) return null;
    final question = questions.first;
    final taskType = _writingTaskType(section);
    return WritingPrompt(
      id: question.id,
      taskType: taskType,
      topic: section.title,
      title: section.title,
      promptText: question.prompt,
      minWordCount: taskType == 'task1' ? 150 : 250,
      difficulty: widget.paper.difficulty,
    );
  }

  List<SpeakingPrompt> _speakingPrompts(MockExamSection section) {
    final questions = section.allQuestions;
    final questionsByPart = <int, List<MockQuestion>>{};
    for (final question in questions) {
      final partMatch = RegExp(r'part\s*(\d)', caseSensitive: false)
          .firstMatch('${section.title} ${question.prompt}');
      final part = int.tryParse(partMatch?.group(1) ?? '') ?? question.sectionNumber;
      questionsByPart.putIfAbsent(part.clamp(1, 3).toInt(), () => []).add(question);
    }
    return questionsByPart.entries.map((entry) {
      final partQuestions = entry.value;
      return SpeakingPrompt(
        id: partQuestions.first.id,
        part: entry.key,
        topic: 'Part ${entry.key}',
        title: partQuestions.length == 1
            ? partQuestions.first.prompt
            : partQuestions
                  .map((question) => '${question.orderIndex}. ${question.prompt}')
                  .join('\n\n'),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppColors.currentPalette;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Choose a skill')),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Text(
                widget.paper.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Select a skill to begin this test.',
                style: theme.textTheme.bodyMedium,
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _skills.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.25,
                ),
                itemBuilder: (context, index) {
                  final skill = _skills[index];
                  final section = _sectionFor(skill);
                  final enabled = section != null;
                  final selected = _selectedSkill == skill;
                  final count = section == null
                      ? 0
                      : section.questionCount > 0
                      ? section.questionCount
                      : section.allQuestions.length;
                  final skillColor = _skillColor(skill);
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    color: selected
                        ? skillColor.withValues(alpha: isDark ? 0.24 : 0.12)
                        : enabled
                        ? (isDark ? palette.darkSurface : palette.lightSurface)
                        : (isDark
                              ? palette.darkSurfaceVariant
                              : palette.lightSurfaceVariant),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(
                        color: selected
                            ? skillColor
                            : theme.colorScheme.outline.withValues(
                                alpha: enabled ? 0.55 : 0.3,
                              ),
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: InkWell(
                      onTap: () => setState(() => _selectedSkill = skill),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(
                              _iconFor(skill),
                              color: enabled
                                  ? skillColor
                                  : theme.colorScheme.onSurfaceVariant,
                              size: 28,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  skill.displayName,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: enabled
                                        ? theme.colorScheme.onSurface
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  enabled
                                      ? '${section.timeLimitMinutes} min${count > 0 ? ' · $count questions' : ''}'
                                      : 'Tap to load this skill',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  maxLines: 2,
                                ),
                              ],
                            ),
                            if (selected)
                              Icon(
                                Icons.check_circle,
                                color: skillColor,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _selectedSkill == null || _isStarting
                      ? null
                      : _startSkill,
                  icon: _isStarting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.play_arrow_rounded),
                  label: Text(_isStarting ? 'Loading skill' : 'Start'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(MockSkill skill) => switch (skill) {
    MockSkill.reading => Icons.menu_book_rounded,
    MockSkill.listening => Icons.headphones_rounded,
    MockSkill.writing => Icons.edit_note_rounded,
    MockSkill.speaking => Icons.mic_rounded,
    MockSkill.fullMock => Icons.assignment_rounded,
  };

  Color _skillColor(MockSkill skill) => switch (skill) {
    MockSkill.reading => AppColors.info,
    MockSkill.listening => AppColors.accentTeal,
    MockSkill.writing => AppColors.accentOrange,
    MockSkill.speaking => AppColors.accentPurple,
    MockSkill.fullMock => AppColors.primary,
  };
}
