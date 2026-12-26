import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/datasources/word_definition_service.dart';
import '../../data/datasources/word_search_history_service.dart';
import '../../data/datasources/word_suggestion_service.dart';
import '../../domain/repositories/word_bank_repository.dart';
import '../providers/word_bank_provider.dart';
import '../widgets/vocabulary_review_card.dart';
import '../widgets/vocabulary_search_results.dart';
import 'flashcard_review_screen.dart';
import 'word_definition_screen.dart';

/// Full-featured IELTS Vocabulary Screen designed for the main navigation bar.
///
/// Features:
/// - Clean layout with top SM-2 Spaced Repetition Hero Card.
/// - Debounced "bounce search" as user types or hits enter (no direct exact lookup on enter).
/// - Tapping anywhere outside input dismisses keyboard.
/// - Clicking a word shows loading indicator on that option itself (never on the input).
/// - Search input value is preserved as it is when clicking options.
/// - Tapping suggestions or history items opens full word definitions.
/// - Persistent search history on successful word definition lookups.
/// - Proper Material ink splash wrapping for all ListTile components.
class VocabularyScreen extends StatefulWidget {
  final WordBankRepository? repository;
  final WordSearchHistoryService? historyService;
  final WordSuggestionService? suggestionService;
  final WordDefinitionService? definitionService;

  const VocabularyScreen({
    super.key,
    this.repository,
    this.historyService,
    this.suggestionService,
    this.definitionService,
  });

  @override
  State<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends State<VocabularyScreen> {
  late final WordBankProvider _provider;
  late final WordSearchHistoryService _historyService;
  late final WordSuggestionService _suggestionService;
  late final WordDefinitionService _definitionService;

  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  List<WordSearchHistoryItem> _searchHistory = [];
  List<WordSuggestion> _suggestions = [];
  bool _isSearching = false;
  String? _loadingWord;

  @override
  void initState() {
    super.initState();
    _provider = WordBankProvider(repository: widget.repository);
    _provider.addListener(_onStateChange);
    _provider.loadWordBank();

    _historyService = widget.historyService ?? WordSearchHistoryService();
    _suggestionService = widget.suggestionService ?? WordSuggestionService();
    _definitionService = widget.definitionService ?? WordDefinitionService();

    _loadHistory();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _provider.removeListener(_onStateChange);
    _provider.dispose();
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  Future<void> _loadHistory() async {
    final history = await _historyService.loadHistory();
    if (mounted) {
      setState(() {
        _searchHistory = history;
      });
    }
  }

  /// Triggers the debounced autocomplete search ("bounce search") immediately.
  Future<void> _triggerBounceSearch([String? query]) async {
    _debounceTimer?.cancel();
    final clean = (query ?? _searchController.text).trim();

    if (clean.isEmpty) {
      if (mounted) {
        setState(() {
          _suggestions = [];
          _isSearching = false;
        });
      }
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final suggestions = await _suggestionService.getSuggestions(clean);
      if (mounted && _searchController.text.trim() == clean) {
        setState(() {
          _suggestions = suggestions;
          _isSearching = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  /// Debounced trigger while typing
  void _onQueryChanged(String query) {
    _debounceTimer?.cancel();
    final clean = query.trim();

    if (clean.isEmpty) {
      if (mounted) {
        setState(() {
          _suggestions = [];
          _isSearching = false;
        });
      }
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _triggerBounceSearch(clean);
    });
  }

  /// Executes full dictionary lookup when a specific suggestion or word is chosen
  Future<void> _handleSearch(String query) async {
    _debounceTimer?.cancel();
    final cleanWord = query.trim();
    if (cleanWord.isEmpty) return;
    final historyGeneration = _historyService.generation;

    setState(() {
      _loadingWord = cleanWord.toLowerCase();
    });

    try {
      final entry = await _definitionService.getDefinition(cleanWord);
      if (!mounted || historyGeneration != _historyService.generation) return;
      final hasRealSense =
          entry.senses.isNotEmpty &&
          !entry.senses.any(
            (s) =>
                s.definition.contains('No dictionary definition found') ||
                s.definition.contains('not found in the dictionary'),
          );

      if (hasRealSense) {
        // Search finished with success: add to search history
        await _historyService.addSuccessfulSearch(
          word: entry.word,
          partOfSpeech: entry.partOfSpeech,
          definition: entry.senses.first.definition,
        );
        final updatedHistory = await _historyService.loadHistory();

        if (mounted && historyGeneration == _historyService.generation) {
          setState(() {
            _loadingWord = null;
            _searchHistory = updatedHistory;
          });
          // Input value is NOT set, kept as it is!
          await WordDefinitionScreen.open(context, word: entry.word);
          if (mounted) await _provider.loadWordBank();
        }
      } else {
        if (mounted) {
          setState(() {
            _loadingWord = null;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('No dictionary definition found for "$cleanWord"'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingWord = null;
        });
      }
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

  Future<void> _clearHistory() async {
    await _historyService.clearHistory();
    if (!mounted) return;
    setState(() {
      _searchHistory = [];
      _loadingWord = null;
    });
  }

  Future<void> _removeHistoryItem(String word) async {
    await _historyService.removeItem(word);
    final updated = await _historyService.loadHistory();
    if (mounted) setState(() => _searchHistory = updated);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final palette =
        ThemeScope.maybeOf(context)?.palette ?? AppColors.currentPalette;
    final state = _provider.state;

    // Wrap in GestureDetector to dismiss keyboard on outside tap
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        backgroundColor: isDark
            ? palette.darkBackground
            : palette.lightBackground,
        appBar: AppBar(
          title: Text(
            'Vocabulary',
            style: AppTypography.h3.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 24,
              letterSpacing: -0.5,
              color: isDark
                  ? palette.darkTextPrimary
                  : palette.lightTextPrimary,
            ),
          ),
          centerTitle: false,
          backgroundColor: AppColors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          actions: const [],
        ),
        body: RefreshIndicator(
          onRefresh: _provider.loadWordBank,
          color: isDark ? palette.darkPrimary : palette.primary,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.md,
            ),
            children: [
              _buildSearchBar(isDark, palette),
              const SizedBox(height: AppSpacing.md),
              VocabularyReviewCard(
                state: state,
                isDark: isDark,
                palette: palette,
                onStartReview: _startFlashcardReview,
              ),
              const SizedBox(height: AppSpacing.md),
              VocabularySearchResults(
                query: _searchController.text,
                suggestions: _suggestions,
                history: _searchHistory,
                isSearching: _isSearching,
                loadingWord: _loadingWord,
                isDark: isDark,
                palette: palette,
                onLookup: _handleSearch,
                onClearHistory: _clearHistory,
                onRemoveHistoryItem: _removeHistoryItem,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(bool isDark, AppColorPalette palette) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? palette.darkSurface : palette.lightSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: isDark ? palette.darkBorder : palette.lightBorder,
          width: 1.2,
        ),
      ),
      child: TextField(
        controller: _searchController,
        style: TextStyle(
          color: isDark ? palette.darkTextPrimary : palette.lightTextPrimary,
          fontSize: 14.5,
        ),
        textInputAction: TextInputAction.search,
        onChanged: _onQueryChanged,
        onSubmitted: (query) {
          // Pressing enter triggers bounce search and hides keyboard (does not look for exact word)
          FocusScope.of(context).unfocus();
          _triggerBounceSearch(query);
        },
        decoration: InputDecoration(
          hintText: 'Search or type word to look up...',
          hintStyle: TextStyle(
            color: isDark ? palette.darkTextMuted : palette.lightTextMuted,
            fontSize: 14,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: isDark
                ? palette.darkTextSecondary
                : palette.lightTextSecondary,
            size: 20,
          ),
          // No loading indicator on input - only clear icon when text exists
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  color: isDark
                      ? palette.darkTextSecondary
                      : palette.lightTextSecondary,
                  tooltip: 'Clear',
                  onPressed: () {
                    _searchController.clear();
                    _onQueryChanged('');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
    );
  }
}
