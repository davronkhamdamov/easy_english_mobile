import '../../../../design_system/components/loading/test_loading_skeleton.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/daily_quest.dart';
import '../../../mock_exam/domain/entities/mock_exam_paper.dart';
import '../../../mock_exam/domain/entities/mock_exam_section.dart';
import '../../../mock_exam/presentation/providers/mock_exam_provider.dart';
import '../../../text_lab/presentation/screens/ielts_article_test_screen.dart';
import '../../../text_lab/domain/entities/ielts_test_models.dart';
import '../../../mock_exam/domain/entities/exam_enums.dart';
import '../../../mock_exam/presentation/screens/mock_result_screen.dart';
import '../../../mock_exam/presentation/widgets/audio_player_widget.dart';

/// Loads the server-assigned paper before exposing a test or its submit button.
class DailyQuestScreen extends StatefulWidget {
  final DailyQuestData quest;
  final MockExamProvider? provider;

  const DailyQuestScreen({super.key, required this.quest, this.provider});

  @override
  State<DailyQuestScreen> createState() => _DailyQuestScreenState();
}

class _DailyQuestScreenState extends State<DailyQuestScreen> {
  late final MockExamProvider _provider;
  MockExamPaper? _paper;
  MockExamSection? _section;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _provider = widget.provider ?? MockExamProvider();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final paper = await _provider.fetchPaper(widget.quest.paperId);
    if (!mounted) return;
    final sections =
        paper?.sections
            .where((section) => section.skill.name == widget.quest.questType)
            .toList() ??
        [];
    final questions = sections
        .expand((section) => section.allQuestions)
        .toList();
    final passages = sections.expand((section) => section.passages).toList();
    final audioUrls = sections
        .map((section) => section.audioUrl)
        .whereType<String>()
        .where((url) => url.isNotEmpty)
        .toSet();
    final hasContent = widget.quest.questType == 'listening'
        ? audioUrls.length == 1
        : passages.any((passage) => passage.content.trim().isNotEmpty);
    setState(() {
      _loading = false;
      if (paper == null || questions.isEmpty || !hasContent) {
        _error = 'This daily test could not be loaded. Please try again.';
        return;
      }
      _paper = paper;
      _section = MockExamSection(
        id: paper.id,
        skill: sections.first.skill,
        title: paper.title,
        timeLimitMinutes: paper.durationMinutes,
        questions: questions,
        passages: passages,
        audioUrl: audioUrls.firstOrNull,
      );
    });
  }

  @override
  void dispose() {
    if (widget.provider == null) _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _error != null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.quest.title)),
        body: Center(
          child: _loading
              ? const SingleChildScrollView(
                  padding: EdgeInsets.all(20),
                  child: TestLoadingSkeleton(),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!),
                    TextButton(onPressed: _load, child: const Text('Retry')),
                  ],
                ),
        ),
      );
    }
    final section = _section!;
    final listening = widget.quest.questType == 'listening';
    return IeltsArticleTestScreen(
      allowTestSwitch: false,
      screenTitle: listening ? 'Daily Listening Test' : 'Daily Reading Test',
      media: listening ? AudioPlayerWidget(audioUrl: section.audioUrl) : null,
      initialTest: IeltsArticleTestData(
        id: _paper!.id,
        title: _paper!.title,
        subtitle: widget.quest.subtitle,
        category: listening ? 'Listening' : 'Reading',
        cefrLevel: '',
        readTime: '${_paper!.durationMinutes} min',
        recommendedMinutes: _paper!.durationMinutes,
        markdownContent: listening
            ? widget.quest.subtitle
            : section.passages
                  .map((passage) => '## ${passage.title}\n\n${passage.content}')
                  .join('\n\n'),
        questions: section.allQuestions.asMap().entries.map((entry) {
          final question = entry.value;
          final type = question.questionType == QuestionType.trueFalseNotGiven
              ? IeltsQuestionType.trueFalseNotGiven
              : question.options.isNotEmpty
              ? IeltsQuestionType.multipleChoiceSingle
              : IeltsQuestionType.fillInTheBlank;
          return IeltsTestQuestion(
            id: question.id,
            questionNumber: '${entry.key + 1}',
            type: type,
            prompt: type.displayName,
            questionText: question.prompt,
            options: question.options,
            correctAnswer: question.correctAnswer,
            explanation: question.explanation,
          );
        }).toList(),
      ),
      onSubmit: (answers) async {
        for (final answer in answers.entries) {
          final question = section.allQuestions.firstWhere(
            (q) => q.id == answer.key,
          );
          final index = answer.value.length == 1
              ? answer.value.codeUnitAt(0) - 65
              : -1;
          final value =
              question.questionType == QuestionType.multipleChoice &&
                  index >= 0 &&
                  index < question.options.length
              ? question.options[index]
              : answer.value;
          _provider.recordAnswer(answer.key, value);
        }
        final result = await _provider.submitExam(paperId: _paper!.id);
        if (result == null) throw StateError('Submission failed');
        if (!context.mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => MockResultScreen(result: result)),
        );
      },
    );
  }
}
