import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../design_system/components/badge/ds_badge.dart';
import '../../../../design_system/components/button/ds_button.dart';
import '../../../../design_system/components/choice/ds_choice_option_tile.dart';
import '../../../../design_system/components/rich_markdown/ds_rich_markdown.dart';
import '../../../../design_system/components/rich_markdown/ds_rich_markdown_theme.dart';
import '../../../word_bank/data/repositories/word_bank_repository_impl.dart';
import '../../../word_bank/domain/entities/flashcard_item.dart';
import '../../domain/entities/polysemy_vocab_item.dart';
import '../widgets/vocab_quiz_summary_view.dart';
import '../widgets/vocab_sense_explanation_sheet.dart';

/// Interactive Multiple-Choice Vocabulary Practice Screen.
/// Tests the student's ability to identify the correct meaning of a word in 1–2 sentence IELTS contexts.
class VocabContextQuizScreen extends StatefulWidget {
  final String title;
  final List<PolysemyVocabItem> items;
  final bool showBandEstimate;
  final Future<void> Function(Map<String, int>)? saveProgress;

  const VocabContextQuizScreen({
    super.key,
    required this.title,
    required this.items,
    this.showBandEstimate = true,
    this.saveProgress,
  });

  @override
  State<VocabContextQuizScreen> createState() => _VocabContextQuizScreenState();
}

class _VocabContextQuizScreenState extends State<VocabContextQuizScreen> {
  static final _optionPrefix = RegExp(r'^[A-D]\)\s*');

  final AudioPlayer _audioPlayer = AudioPlayer();
  final WordBankRepositoryImpl _wordBankRepo = WordBankRepositoryImpl();

  int _currentIndex = 0;
  final Map<String, int> _userAnswers = {};
  final Set<String> _savedWordIds = {};
  final Set<String> _savingWordIds = {};

  bool _isSubmitted = false;
  bool _isFinished = false;
  bool _savingProgress = false;
  bool _progressSaveFailed = false;
  int _score = 0;

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  PolysemyVocabItem get currentItem => widget.items[_currentIndex];
  VocabContextQuestion get currentQuestion => currentItem.questions.first;

  Future<void> _playTts(String word) async {
    try {
      final cleanText = word.replaceAll(RegExp(r'[^\w\s\-]'), '');
      final url =
          'https://dict.youdao.com/dictvoice?audio=${Uri.encodeComponent(cleanText)}&type=1';
      await _audioPlayer.stop();
      await _audioPlayer.play(UrlSource(url));
    } catch (e) {
      debugPrint('TTS Error: $e');
    }
  }

  void _selectOption(int optionIndex) {
    if (_isSubmitted) return;

    setState(() {
      _userAnswers[currentQuestion.id] = optionIndex;
      _isSubmitted = true;
      if (optionIndex == currentQuestion.correctOptionIndex) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    if (_currentIndex < widget.items.length - 1) {
      setState(() {
        _currentIndex++;
        _isSubmitted = false;
      });
    } else {
      setState(() {
        _isFinished = true;
      });
      _saveProgress();
    }
  }

  Future<void> _saveProgress() async {
    final save = widget.saveProgress;
    if (save == null || _savingProgress) return;
    setState(() {
      _savingProgress = true;
      _progressSaveFailed = false;
    });
    try {
      await save(Map.unmodifiable(_userAnswers));
    } catch (_) {
      if (mounted) setState(() => _progressSaveFailed = true);
    } finally {
      if (mounted) setState(() => _savingProgress = false);
    }
  }

  Widget? get _progressStatus {
    if (widget.saveProgress == null) return null;
    if (_savingProgress) return const Text('Saving vocabulary progress…');
    if (_progressSaveFailed) {
      return Column(
        children: [
          const Text('Could not save vocabulary progress.'),
          TextButton(onPressed: _saveProgress, child: const Text('Retry save')),
        ],
      );
    }
    return const Text('Vocabulary progress saved.');
  }

  void _restartQuiz() {
    setState(() {
      _currentIndex = 0;
      _userAnswers.clear();
      _isSubmitted = false;
      _isFinished = false;
      _score = 0;
    });
  }

  Future<void> _addWordToBank(PolysemyVocabItem item) async {
    if (_savedWordIds.contains(item.id) || !_savingWordIds.add(item.id)) return;

    final targetSense = item.senses[currentQuestion.targetSenseIndex];
    final flashcard = FlashcardItem(
      id: 'poly_${item.id}_${DateTime.now().millisecondsSinceEpoch}',
      word: item.word,
      phonetic: item.phonetic,
      cefrLevel: item.cefrLevel,
      definition: targetSense.definition,
      example: targetSense.exampleSentence,
      synonyms: item.senses.map((s) => s.definition).take(2).toList(),
      masteryLevel: 1,
    );

    try {
      await _wordBankRepo.addWord(flashcard);
      if (mounted) {
        setState(() {
          _savedWordIds.add(item.id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Added "${item.word}" to Word Bank flashcards!'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unable to save "${item.word}". Please try again.'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      _savingWordIds.remove(item.id);
    }
  }

  Widget _buildContextSentence(
    String sentence,
    String targetWord,
    bool isDark,
  ) {
    final markdownTheme = isDark
        ? DSRichMarkdownThemeData.dark(baseFontSize: 18)
        : DSRichMarkdownThemeData.light(baseFontSize: 18);
    final highlightColor = isDark
        ? Theme.of(context).colorScheme.primary
        : AppColors.primary;
    return DSRichMarkdown(
      _highlightTarget(sentence, targetWord),
      enableInteractiveWordLookup: true,
      themeData: markdownTheme.copyWith(
        p: markdownTheme.p.copyWith(height: 1.55),
        blockSpacing: 4,
        highlightText: highlightColor,
        highlightBackground: isDark
            ? highlightColor.withValues(alpha: 0.16)
            : AppColors.lightSurfaceVariant,
      ),
    );
  }

  String _highlightTarget(String sentence, String targetWord) {
    final target = targetWord.trim();
    if (target.isEmpty) return sentence;
    final escaped = RegExp.escape(target);
    final wholeWord = RegExp(
      '(?<![\\p{L}\\p{N}])$escaped(?![\\p{L}\\p{N}])',
      caseSensitive: false,
      unicode: true,
    );
    final marked = RegExp(r'==([^=]+)==|<mark>(.*?)</mark>');
    final alreadyHighlighted = marked
        .allMatches(sentence)
        .any((match) => wholeWord.hasMatch(match.group(1) ?? match.group(2)!));
    if (alreadyHighlighted) return sentence;

    final match =
        wholeWord.firstMatch(sentence) ??
        RegExp(escaped, caseSensitive: false).firstMatch(sentence);
    if (match == null) return sentence;
    return sentence.replaceRange(match.start, match.end, '==${match[0]}==');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (widget.items.isEmpty ||
        widget.items.any((item) => item.questions.isEmpty)) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: const Center(
          child: Text(
            'No questions available. Please choose another practice.',
          ),
        ),
      );
    }

    final progress = widget.items.isNotEmpty
        ? (_currentIndex + 1) / widget.items.length
        : 0.0;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          widget.title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation: 0,
        backgroundColor: AppColors.transparent,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: isDark
                ? AppColors.pureWhite.withValues(alpha: 0.1)
                : AppColors.pitchBlack.withValues(alpha: 0.05),
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            minHeight: 3,
          ),
        ),
      ),
      body: SafeArea(
        child: _isFinished
            ? VocabQuizSummaryView(
                score: _score,
                totalQuestions: widget.items.length,
                items: widget.items,
                showBandEstimate: widget.showBandEstimate,
                userAnswers: _userAnswers,
                onRetry: _savingProgress ? null : _restartQuiz,
                onExit: () => Navigator.of(context).pop(),
                onPlayAudio: _playTts,
                progressStatus: _progressStatus,
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Question Counter & Badge Row
                    Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              DSBadge(
                                label:
                                    'Question ${_currentIndex + 1} of ${widget.items.length}',
                                variant: DSBadgeVariant.neutral,
                              ),
                              DSBadge(
                                label:
                                    currentQuestion.sourceContextType ??
                                    'IELTS Academic',
                                variant: DSBadgeVariant.neutral,
                                isOutlined: true,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.volume_up_rounded, size: 22),
                          tooltip: 'Listen word pronunciation',
                          onPressed: () => _playTts(currentItem.word),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Academic Context Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceVariant
                            : AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder.withValues(alpha: 0.8)
                              : AppColors.lightBorder,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                currentItem.word,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              if (currentItem.phonetic.isNotEmpty)
                                Text(
                                  currentItem.phonetic,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDark
                                        ? AppColors.darkTextMuted
                                        : AppColors.lightTextMuted,
                                  ),
                                ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.pureWhite.withValues(
                                          alpha: 0.12,
                                        )
                                      : AppColors.pitchBlack.withValues(
                                          alpha: 0.12,
                                        ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  currentItem.generalPartOfSpeech,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.lightTextSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 12),
                          // 1 or 2 Context Sentences with highlighted word
                          _buildContextSentence(
                            currentQuestion.contextSentence,
                            currentQuestion.highlightedWord,
                            isDark,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Question Instruction Prompt
                    Text(
                      'What is the meaning of "${currentItem.word}" in this sentence?',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 15.5,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 4 Multiple Choice Option Tiles
                    ...List.generate(currentQuestion.options.length, (index) {
                      final option = currentQuestion.options[index];
                      final selectedIndex = _userAnswers[currentQuestion.id];
                      final isSelected = selectedIndex == index;
                      final isCorrect =
                          index == currentQuestion.correctOptionIndex;

                      return DSChoiceOptionTile(
                        text: option.replaceFirst(_optionPrefix, ''),
                        index: index,
                        isSelected: isSelected,
                        result: switch ((_isSubmitted, isCorrect, isSelected)) {
                          (true, true, _) => DSChoiceOptionResult.correct,
                          (true, false, true) => DSChoiceOptionResult.incorrect,
                          _ => null,
                        },
                        onTap: _isSubmitted ? null : () => _selectOption(index),
                      );
                    }),

                    // Post-submission Explanation & All Senses Breakdown
                    if (_isSubmitted) ...[
                      VocabSenseExplanationCard(
                        item: currentItem,
                        question: currentQuestion,
                        isCorrect:
                            _userAnswers[currentQuestion.id] ==
                            currentQuestion.correctOptionIndex,
                        onPlayAudio: () => _playTts(currentItem.word),
                        onAddToWordBank: () => _addWordToBank(currentItem),
                        isAddedToWordBank: _savedWordIds.contains(
                          currentItem.id,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Next Question / Complete Button
                      SizedBox(
                        width: double.infinity,
                        child: DSButton(
                          text: _currentIndex < widget.items.length - 1
                              ? 'Next Word →'
                              : 'See Results',
                          variant: DSButtonVariant.primary,
                          customBackgroundColor: theme.colorScheme.primary,
                          customTextColor: theme.colorScheme.onPrimary,
                          onPressed: _nextQuestion,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}
