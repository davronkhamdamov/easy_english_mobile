import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../design_system/components/button/ds_button.dart';
import '../../../../design_system/components/interactive_text/word_lookup_info.dart';
import '../../data/ielts_article_test_data.dart';
import '../../domain/entities/ielts_test_models.dart';
import '../../domain/ielts_test_score.dart';
import '../widgets/ielts_exam/ielts_passage_page.dart';
import '../widgets/ielts_exam/ielts_questions_page.dart';
import '../widgets/ielts_exam/ielts_result_summary.dart';

/// Timed passage and question pages for IELTS Reading and Listening tests.
class IeltsArticleTestScreen extends StatefulWidget {
  final IeltsArticleTestData? initialTest;
  final VoidCallback? onBack;
  final Future<void> Function(Map<String, String> answers)? onSubmit;
  final Widget? media;
  final bool allowTestSwitch;
  final String screenTitle;

  const IeltsArticleTestScreen({
    super.key,
    this.initialTest,
    this.onBack,
    this.onSubmit,
    this.media,
    this.allowTestSwitch = true,
    this.screenTitle = 'IELTS Reading Test Lab',
  });

  @override
  State<IeltsArticleTestScreen> createState() => _IeltsArticleTestScreenState();
}

class _IeltsArticleTestScreenState extends State<IeltsArticleTestScreen> {
  late final IeltsArticleTestData _currentTest;
  late final PageController _pageController;
  int _currentPage = 0;

  // Passage styling state
  double _fontSize = 15.0;

  // User answers map: questionId -> value
  // - single MCQ / TFNG: String (e.g. 'B', 'TRUE')
  // - multi MCQ: Set<String> (e.g. {'A', 'C'})
  // - fill in the blank / short answer: String
  // - matching headings: Map<String, String> (paragraphId -> headingId)
  // - matching features: Map<String, String> (statement -> optionKey)
  final Map<String, Object?> _userAnswers = {};

  // Controllers for text input questions
  final Map<String, TextEditingController> _textControllers = {};

  // Exam timer state
  late int _remainingSeconds;
  Timer? _examTimer;
  bool _isTimerRunning = false;

  // Test completion state
  bool _isSubmitting = false;
  IeltsTestScore? _result;

  bool get _isSubmitted => _result != null;

  @override
  void initState() {
    super.initState();
    _currentTest =
        widget.initialTest ?? IeltsArticleTestPresets.urbanCanopyTest;
    _pageController = PageController();
    _initTestState();
  }

  void _initTestState() {
    _userAnswers.clear();
    for (final controller in _textControllers.values) {
      controller.dispose();
    }
    _textControllers.clear();

    for (final q in _currentTest.questions) {
      if (q.type == IeltsQuestionType.fillInTheBlank ||
          q.type == IeltsQuestionType.shortAnswer) {
        _textControllers[q.id] = TextEditingController();
      } else if (q.type == IeltsQuestionType.matchingHeadings ||
          q.type == IeltsQuestionType.matchingFeatures) {
        _userAnswers[q.id] = <String, String>{};
      } else if (q.type == IeltsQuestionType.multipleChoiceMulti) {
        _userAnswers[q.id] = <String>{};
      }
    }

    _result = null;
    _currentPage = 0;
    if (_pageController.hasClients) {
      _pageController.jumpToPage(0);
    }

    _remainingSeconds = _currentTest.recommendedMinutes * 60;
    _startTimer();
  }

  void _startTimer() {
    _examTimer?.cancel();
    _isTimerRunning = true;
    _examTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
        _isTimerRunning = false;
        _showTimeUpDialog();
      }
    });
  }

  void _toggleTimer() {
    if (_isTimerRunning) {
      _examTimer?.cancel();
      setState(() => _isTimerRunning = false);
    } else {
      _startTimer();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _examTimer?.cancel();
    for (final controller in _textControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  // Answer recording helpers
  void _recordSingleAnswer(String questionId, String val) {
    if (_isSubmitted) return;
    HapticFeedback.selectionClick();
    setState(() {
      _userAnswers[questionId] = val;
    });
  }

  void _toggleMultiAnswer(
    String questionId,
    String optionLetter,
    int maxPicks,
  ) {
    if (_isSubmitted) return;
    HapticFeedback.selectionClick();
    setState(() {
      final current = Set<String>.from(
        (_userAnswers[questionId] as Set?) ?? {},
      );
      if (current.contains(optionLetter)) {
        current.remove(optionLetter);
      } else {
        if (current.length < maxPicks) {
          current.add(optionLetter);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'You can only select up to $maxPicks options for this question.',
              ),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
      _userAnswers[questionId] = current;
    });
  }

  void _recordTextAnswer(String questionId, String text) {
    if (_isSubmitted) return;
    _userAnswers[questionId] = text.trim();
  }

  void _recordMatch(String questionId, String item, String option) {
    if (_isSubmitted) return;
    HapticFeedback.selectionClick();
    setState(() {
      final map = Map<String, String>.from(
        (_userAnswers[questionId] as Map?) ?? {},
      );
      map[item] = option;
      _userAnswers[questionId] = map;
    });
  }

  Future<void> _submitTest() async {
    if (_isSubmitting) return;
    if (widget.onSubmit != null) {
      final answers = <String, String>{};
      for (final question in _currentTest.questions) {
        final value =
            _textControllers[question.id]?.text ?? _userAnswers[question.id];
        answers[question.id] = value?.toString().trim() ?? '';
      }
      if (answers.isEmpty || answers.values.any((answer) => answer.isEmpty)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Answer every question to complete the daily quest.'),
          ),
        );
        return;
      }
      setState(() => _isSubmitting = true);
      try {
        await widget.onSubmit!(answers);
        _examTimer?.cancel();
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not save your answers. Please try again.'),
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _isSubmitting = false);
      }
      return;
    }

    final answers = <String, Object?>{
      for (final entry in _textControllers.entries) entry.key: entry.value.text,
      ..._userAnswers,
    };
    final result = IeltsTestScore.fromAnswers(_currentTest.questions, answers);
    _examTimer?.cancel();
    _isTimerRunning = false;
    setState(() => _result = result);
    _showResultSummaryModal();
  }

  int get _answeredCount => _currentTest.questions.where((question) {
    final id = question.id;
    final answer = _userAnswers[id];
    return switch (question.type) {
      IeltsQuestionType.matchingHeadings ||
      IeltsQuestionType.matchingFeatures =>
        (answer as Map?)?.isNotEmpty ?? false,
      IeltsQuestionType.multipleChoiceMulti =>
        (answer as Set?)?.isNotEmpty ?? false,
      IeltsQuestionType.fillInTheBlank || IeltsQuestionType.shortAnswer =>
        _textControllers[id]?.text.trim().isNotEmpty ?? false,
      _ => answer != null,
    };
  }).length;

  void _showTimeUpDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.timer_off_rounded, color: AppColors.danger),
            SizedBox(width: 8),
            Text('Time Expired!'),
          ],
        ),
        content: const Text(
          'The recommended time has finished. Select View Results to submit your answers for scoring.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _submitTest();
            },
            child: const Text('View Results'),
          ),
        ],
      ),
    );
  }

  void _showSubmitConfirmationDialog() {
    final answeredCount = _answeredCount;
    final total = _currentTest.questions.length;
    final unanswered = total - answeredCount;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          widget.media == null
              ? 'Submit IELTS Reading Test?'
              : 'Submit IELTS Listening Test?',
        ),
        content: Text(
          unanswered > 0
              ? 'You have answered $answeredCount out of $total questions ($unanswered remaining).\n\nDo you want to proceed and finalize your score?'
              : 'All question sections have been answered. Would you like to submit your test now?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Continue Test'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _submitTest();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.primary,
              foregroundColor: Theme.of(ctx).colorScheme.onPrimary,
            ),
            child: const Text('Submit & Score'),
          ),
        ],
      ),
    );
  }

  void _showResultSummaryModal() {
    showIeltsResultSummary(
      context,
      result: _result!,
      onRetake: () => setState(_initTestState),
    );
  }

  void _showWordSaveFeedback(WordLookupInfo info, bool isSaved) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isSaved
              ? 'Saved "${info.word}" to your Word Bank!'
              : 'Removed "${info.word}" from Word Bank.',
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    final timerString =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: isDark
            ? AppColors.darkSurface
            : AppColors.lightSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        leading: widget.onBack != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: widget.onBack,
              )
            : IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
        actions: [
          // Adjust Text Size
          PopupMenuButton<double>(
            icon: const Icon(Icons.format_size_rounded),
            tooltip: 'Passage font size',
            onSelected: (size) => setState(() => _fontSize = size),
            itemBuilder: (ctx) => [
              const PopupMenuItem(value: 13.5, child: Text('Small')),
              const PopupMenuItem(value: 15.0, child: Text('Standard')),
              const PopupMenuItem(value: 17.0, child: Text('Large')),
              const PopupMenuItem(value: 19.0, child: Text('Extra Large')),
            ],
          ),

          // Timer Widget
          GestureDetector(
            onTap: _isSubmitted ? null : _toggleTimer,
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: _remainingSeconds < 180
                    ? AppColors.danger.withValues(alpha: 0.15)
                    : primaryColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _remainingSeconds < 180
                      ? AppColors.danger.withValues(alpha: 0.4)
                      : primaryColor.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _isTimerRunning
                        ? Icons.timer_rounded
                        : Icons.pause_circle_filled_rounded,
                    size: 14,
                    color: _remainingSeconds < 180
                        ? AppColors.danger
                        : primaryColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    timerString,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _remainingSeconds < 180
                          ? AppColors.danger
                          : primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (widget.media != null) widget.media!,
          Expanded(
            child: PageView(
              key: const ValueKey('ielts_exam_page_view'),
              controller: _pageController,
              onPageChanged: (page) => setState(() => _currentPage = page),
              physics: const BouncingScrollPhysics(),
              children: [
                IeltsPassagePage(
                  test: _currentTest,
                  fontSize: _fontSize,
                  onWordSaved: _showWordSaveFeedback,
                ),
                IeltsQuestionsPage(
                  questions: _currentTest.questions,
                  answers: _userAnswers,
                  textControllers: _textControllers,
                  answeredCount: _answeredCount,
                  bandScore: _result?.band,
                  onSingleChoice: _recordSingleAnswer,
                  onMultiChoice: _toggleMultiAnswer,
                  onTextChanged: _recordTextAnswer,
                  onMatch: _recordMatch,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomActionBar(isDark),
    );
  }

  Widget _buildBottomActionBar(bool isDark) {
    if (_currentPage == 0) {
      return Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
        ),
        child: DSButton(
          text: 'Answer Questions (${_currentTest.questions.length})',
          variant: DSButtonVariant.primary,
          fullWidth: true,
          size: DSButtonSize.lg,
          rightIcon: const Icon(Icons.arrow_forward_rounded, size: 18),
          onPressed: () {
            _pageController.animateToPage(
              1,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          },
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton.filledTonal(
            icon: const Icon(Icons.menu_book_rounded),
            tooltip: 'Back to Passage',
            onPressed: () {
              _pageController.animateToPage(
                0,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            },
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DSButton(
              text: _isSubmitted ? 'View Band Results' : 'Submit IELTS Test',
              isLoading: _isSubmitting,
              variant: DSButtonVariant.primary,
              size: DSButtonSize.lg,
              leftIcon: Icon(
                _isSubmitted
                    ? Icons.stars_rounded
                    : Icons.check_circle_outline_rounded,
                size: 18,
              ),
              onPressed: _isSubmitted
                  ? _showResultSummaryModal
                  : _showSubmitConfirmationDialog,
            ),
          ),
        ],
      ),
    );
  }
}
