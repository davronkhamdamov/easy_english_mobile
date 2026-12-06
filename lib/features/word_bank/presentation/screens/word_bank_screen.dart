import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../sentence_builder/presentation/screens/sentence_builder_screen.dart';
import '../../domain/repositories/word_bank_repository.dart';
import '../providers/word_bank_provider.dart';
import '../widgets/word_bank_error_widget.dart';
import '../widgets/word_bank_filter_bar.dart';
import '../widgets/word_bank_header_stats.dart';
import '../widgets/word_bank_item_card.dart';
import 'flashcard_review_screen.dart';

class WordBankScreen extends StatefulWidget {
  final WordBankRepository? repository;

  const WordBankScreen({super.key, this.repository});

  @override
  State<WordBankScreen> createState() => _WordBankScreenState();
}

class _WordBankScreenState extends State<WordBankScreen> {
  late final WordBankProvider _provider;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final Set<String> _selectedIds = {};
  bool _isSelecting = false;

  @override
  void initState() {
    super.initState();
    _provider = WordBankProvider(repository: widget.repository);
    _provider.addListener(_onStateChange);
    _provider.loadWordBank();
  }

  @override
  void dispose() {
    _provider.removeListener(_onStateChange);
    _provider.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _onStateChange() {
    if (!mounted) return;
    setState(() {
      if (!_provider.state.isLoading) {
        final availableIds = _provider.state.wordItems
            .map((item) => item.id)
            .toSet();
        _selectedIds.retainAll(availableIds);
      }
    });
  }

  void _toggleSelectionMode() {
    setState(() {
      _isSelecting = !_isSelecting;
      _selectedIds.clear();
    });
  }

  void _selectWord(String id, bool selected) {
    setState(() {
      if (selected) {
        _selectedIds.add(id);
      } else {
        _selectedIds.remove(id);
      }
    });
  }

  void _openSentenceBuilderForSelection() {
    final wordsById = {
      for (final item in _provider.state.wordItems) item.id: item.word.trim(),
    };
    final words = _selectedIds
        .map((id) => wordsById[id] ?? '')
        .where((word) => word.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (words.isEmpty) return;
    _toggleSelectionMode();
    _openSentenceBuilder(words);
  }

  void _openSentenceBuilder(List<String> words) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SentenceBuilderScreen(selectedWords: words),
      ),
    );
  }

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

  Future<void> _startFlashcardReview() async {
    if (_provider.state.dueFlashcards.isEmpty) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FlashcardReviewScreen(
          repository: widget.repository,
        ),
      ),
    );
    if (mounted) await _provider.loadWordBank();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final palette =
        ThemeScope.maybeOf(context)?.palette ?? AppColors.currentPalette;
    final state = _provider.state;
    final hasItems = state.wordItems.isNotEmpty;

    final fabBgColor = hasItems
        ? (isDark ? palette.darkSurfaceVariant : palette.primary)
        : (isDark ? palette.darkSurface : palette.lightSurfaceVariant);
    final fabFgColor = hasItems
        ? (isDark ? palette.darkTextPrimary : AppColors.pureWhite)
        : (isDark ? palette.darkTextMuted : palette.lightTextMuted);
    final fabBorderColor = hasItems
        ? (isDark ? palette.darkBorder : palette.lightBorder)
        : (isDark
              ? palette.darkBorder.withValues(alpha: 0.3)
              : palette.lightBorder.withValues(alpha: 0.5));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Word Bank'),
        actions: [
          if (hasItems || _isSelecting)
            TextButton(
              onPressed: _toggleSelectionMode,
              child: Text(_isSelecting ? 'Cancel' : 'Select words'),
            ),
        ],
      ),
      floatingActionButton: _isSelecting
          ? FloatingActionButton.extended(
              heroTag: 'word_bank_sentence_builder_fab',
              onPressed: _selectedIds.isEmpty
                  ? null
                  : _openSentenceBuilderForSelection,
              icon: const Icon(Icons.auto_awesome),
              label: Text('Sentence Builder (${_selectedIds.length})'),
            )
          : FloatingActionButton.extended(
              heroTag: 'word_bank_review_flashcards_fab',
              onPressed: state.dueTodayCount > 0 ? _startFlashcardReview : null,
              icon: Icon(Icons.style_outlined, color: fabFgColor, size: 20),
              label: Text(
                'Review Flashcards (${state.dueTodayCount} Due)',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  letterSpacing: -0.2,
                  color: fabFgColor,
                ),
              ),
              backgroundColor: fabBgColor,
              foregroundColor: fabFgColor,
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                side: BorderSide(color: fabBorderColor, width: 1.2),
              ),
            ),
      body: RefreshIndicator(
        onRefresh: () => _provider.loadWordBank(showLoading: false),
        child: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : state.errorMessage != null && !hasItems
            ? CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: WordBankErrorWidget(
                      errorMessage: state.errorMessage!,
                      onRetry: _provider.loadWordBank,
                    ),
                  ),
                ],
              )
            : ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                children: [
                  WordBankHeaderStats(
                    totalWords: state.totalWordsCount,
                    dueToday: state.dueTodayCount,
                    mastered: state.masteredCount,
                  ),
                  const SizedBox(height: 16),
                  WordBankFilterBar(
                    searchQuery: state.searchQuery,
                    onSearchChanged: _provider.setSearchQuery,
                  ),
                  const SizedBox(height: 16),
                  if (state.filteredWordItems.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(
                          'No vocabulary items found.',
                          style: TextStyle(
                            color: isDark
                                ? palette.darkTextMuted
                                : palette.lightTextMuted,
                          ),
                        ),
                      ),
                    )
                  else
                    ...state.filteredWordItems.map(
                      (item) => WordBankItemCard(
                        item: item,
                        isSelected: _selectedIds.contains(item.id),
                        onSelectionChanged: _isSelecting
                            ? (selected) => _selectWord(item.id, selected)
                            : null,
                        onPlayAudio: _isSelecting
                            ? null
                            : () => _playTts(item.word),
                        onDelete: _isSelecting
                            ? null
                            : () => _provider.deleteWord(item.id),
                        onOpenSentenceBuilder:
                            _isSelecting || item.word.trim().isEmpty
                            ? null
                            : () => _openSentenceBuilder([item.word.trim()]),
                      ),
                    ),
                  const SizedBox(height: 80),
                ],
              ),
      ),
    );
  }
}
