import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../grammar/domain/usecases/evaluate_grammar.dart';
import '../../domain/entities/sentence_builder_prompt.dart';
import '../providers/sentence_builder_provider.dart';
import '../widgets/evaluation_result_card.dart';
import '../widgets/sentence_input_field.dart';
import '../../../practice/presentation/widgets/practice_history_section.dart';
import '../widgets/target_word_card.dart';

/// Interactive Sentence Builder Screen for Easy IELTS.
/// Students receive target vocabulary words and construct academic sentences.
class SentenceBuilderScreen extends StatefulWidget {
  final String? initialWord;
  final String? initialPrompt;
  final List<String> selectedWords;
  final bool startWithTarget;
  final SentenceBuilderProvider? provider;
  final EvaluateGrammar? evaluateGrammar;

  const SentenceBuilderScreen({
    super.key,
    this.initialWord,
    this.initialPrompt,
    this.selectedWords = const [],
    this.startWithTarget = false,
    this.provider,
    this.evaluateGrammar,
  });

  @override
  State<SentenceBuilderScreen> createState() => _SentenceBuilderScreenState();
}

class _SentenceBuilderScreenState extends State<SentenceBuilderScreen> {
  final TextEditingController _sentenceController = TextEditingController();
  bool get _freeWriting => _provider.prompt == null;
  late final SentenceBuilderProvider _provider;
  bool _isOpeningChatGpt = false;
  String? _launchPrompt;

  @override
  void initState() {
    super.initState();
    _provider =
        widget.provider ??
        SentenceBuilderProvider(
          initialWord: widget.initialWord,
          initialPrompt: widget.initialPrompt,
          evaluateGrammar: widget.evaluateGrammar,
        );
    if (widget.selectedWords.isNotEmpty) {
      _provider.useSelectedWords(widget.selectedWords);
    }
    if (widget.startWithTarget && _provider.prompt == null) {
      _provider.loadPrompt();
    }
    _provider.addListener(_onProviderChange);
  }

  void _onProviderChange() {
    if (!mounted) return;
    setState(() {});

    final error = _provider.errorMessage;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Evaluation failed: $error'),
          backgroundColor: AppColors.danger,
        ),
      );
      _provider.clearError();
    }
  }

  @override
  void dispose() {
    _provider.removeListener(_onProviderChange);
    if (widget.provider == null) {
      _provider.dispose();
    }
    _sentenceController.dispose();
    super.dispose();
  }

  Future<void> _nextPrompt() async {
    if (await _provider.loadPrompt(next: true) && mounted) {
      _sentenceController.clear();
      setState(() => _launchPrompt = null);
    }
  }

  Future<void> _openChatGpt() async {
    if (_isOpeningChatGpt) return;
    setState(() {
      _isOpeningChatGpt = true;
      _launchPrompt = null;
    });
    try {
      final draft = _sentenceController.text.trim();
      final exercise = _provider.prompt;
      final wordId = exercise?.wordId ?? '';
      final launchPrompt = wordId.isNotEmpty || widget.selectedWords.isNotEmpty
          ? await _provider.createLaunchPrompt(
              wordId,
              selectedWords: widget.selectedWords,
            )
          : _buildStandalonePrompt(exercise);
      final prompt = draft.isEmpty
          ? launchPrompt
          : '$launchPrompt\n\nEvaluate my sentence now: ${jsonEncode(draft)}';
      if (!mounted) return;
      setState(() => _launchPrompt = prompt);
      final opened = await launchUrl(
        Uri.https('chatgpt.com', '/', {'q': prompt}),
        mode: LaunchMode.externalApplication,
      );
      if (!opened && mounted) {
        _showMessage('Could not open ChatGPT. Copy the prompt below.');
      }
    } catch (_) {
      if (mounted) {
        _showMessage(
          _launchPrompt == null
              ? 'Could not start the ChatGPT exercise. Please try again.'
              : 'Could not open ChatGPT. Copy the prompt below.',
        );
      }
    } finally {
      if (mounted) setState(() => _isOpeningChatGpt = false);
    }
  }

  String _buildStandalonePrompt(SentenceBuilderPrompt? exercise) {
    return [
      'You are my English Sentence Builder tutor. If I have not provided a '
          'sentence, ask me to write one. Check my grammar and word choice. '
          'Explain any mistakes and suggest a corrected sentence when needed.',
      if (exercise != null)
        'Exercise instructions: ${jsonEncode(exercise.instructions)}',
    ].join('\n');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final prompt = _provider.prompt;
    final canLoadNextWord =
        widget.selectedWords.isEmpty && prompt?.wordId.isNotEmpty == true;
    final busy =
        (!_freeWriting && _provider.isLoadingPrompt) ||
        _provider.isEvaluating ||
        _isOpeningChatGpt;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.transparent,
        title: Text(
          'Sentence Builder',
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation: 0,
        iconTheme: IconThemeData(color: theme.colorScheme.onSurface),
      ),
      body: widget.startWithTarget && prompt == null
          ? Center(
              child: _provider.isLoadingPrompt
                  ? const CircularProgressIndicator()
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _provider.promptError ?? 'No target word available.',
                        ),
                        TextButton(
                          onPressed: _nextPrompt,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
            )
          : _buildExercise(canLoadNextWord, busy),
    );
  }

  Widget _buildExercise(bool canLoadNextWord, bool busy) {
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!_freeWriting) ...[
              TargetWordCard(
                targetWord: _provider.targetWord,
                selectedWords: widget.selectedWords,
                promptInstructions: _provider.promptInstructions,
              ),
              const SizedBox(height: 24),
            ],
            SentenceInputField(
              controller: _sentenceController,
              targetWord: _freeWriting ? '' : _provider.targetWord,
              useAllSelectedWords:
                  !_freeWriting && widget.selectedWords.length > 1,
              enabled: !busy,
              submitButton: ElevatedButton.icon(
                onPressed: busy ? null : _openChatGpt,
                icon: const Icon(Icons.auto_awesome),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.onSurface,
                  foregroundColor: colors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                label: Text(
                  _isOpeningChatGpt ? 'Opening…' : 'Evaluate with ChatGPT',
                ),
              ),
            ),
            if (_provider.evaluation != null) ...[
              const SizedBox(height: 28),
              EvaluationResultCard(evaluation: _provider.evaluation!),
            ],
            if (_provider.wordBankMatches case final words?) ...[
              const SizedBox(height: 20),
              Text(
                'Word Bank matches',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (words.isEmpty)
                const Text('No Word Bank entries matched this sentence.')
              else
                Wrap(
                  spacing: 8,
                  children: [for (final word in words) Chip(label: Text(word))],
                ),
            ],
            if (canLoadNextWord ||
                _provider.promptError != null ||
                _launchPrompt != null) ...[
              const SizedBox(height: 20),
              if (_provider.promptError case final error?) Text(error),
              Wrap(
                spacing: 12,
                children: [
                  if (canLoadNextWord)
                    TextButton(
                      onPressed: busy ? null : _nextPrompt,
                      child: Text(
                        _provider.isLoadingPrompt ? 'Loading…' : 'Next word',
                      ),
                    ),
                  if (_launchPrompt case final launchPrompt?)
                    TextButton(
                      onPressed: busy
                          ? null
                          : () async {
                              await Clipboard.setData(
                                ClipboardData(text: launchPrompt),
                              );
                              if (mounted) {
                                _showMessage('Prompt copied.');
                              }
                            },
                      child: const Text('Copy ChatGPT prompt'),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            PracticeHistorySection(
              loadPage: _provider.loadHistory,
              showCorrectionIcon: false,
            ),
          ],
        ),
      ),
    );
  }
}
