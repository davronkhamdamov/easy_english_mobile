import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../design_system/components/button/ds_button.dart';
import '../../../../design_system/components/interactive_text/word_lookup_info.dart';
import '../../data/datasources/word_definition_service.dart';
import '../../domain/entities/flashcard_item.dart';
import '../../domain/entities/word_definition_entry.dart';
import '../../domain/repositories/word_bank_repository.dart';
import '../widgets/word_definition_article.dart';

/// Full comprehensive Word Definition Screen displaying all meanings, senses,
/// UK/US pronunciations, and collocations in an article format.
class WordDefinitionScreen extends StatefulWidget {
  final String word;
  final WordDefinitionService? service;
  final WordBankRepository? repository;

  const WordDefinitionScreen({
    super.key,
    required this.word,
    this.service,
    this.repository,
  });

  /// Convenient static helper to navigate to the definition of any word.
  static Future<void> open(
    BuildContext context, {
    required String word,
    WordBankRepository? repository,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            WordDefinitionScreen(word: word, repository: repository),
      ),
    );
  }

  @override
  State<WordDefinitionScreen> createState() => _WordDefinitionScreenState();
}

class _WordDefinitionScreenState extends State<WordDefinitionScreen> {
  late final WordDefinitionService _service;
  late final WordBankRepository _repository;
  final AudioPlayer _audioPlayer = AudioPlayer();

  WordDefinitionEntry? _entry;
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedPosFilter = 'All';
  bool _isTogglingBookmark = false;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? WordDefinitionService();
    _repository = widget.repository ?? WordLookupDictionaryService().repository;
    _loadDefinition();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadDefinition() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      try {
        final savedWords = await _repository.getWordBankItems();
        if (!mounted) return;
        WordLookupDictionaryService().replaceSavedWords(savedWords);
      } catch (_) {
        // Definition lookup still works when the saved-word service is offline.
      }
      final entry = await _service.getDefinition(widget.word);
      final isSaved = WordLookupDictionaryService().isWordSaved(entry.word);
      if (mounted) {
        setState(() {
          _entry = entry.copyWith(isSaved: isSaved);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Could not load definition for "${widget.word}".';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _toggleBookmark() async {
    if (_entry == null || _isTogglingBookmark) return;
    _isTogglingBookmark = true;
    HapticFeedback.selectionClick();

    final isCurrentlySaved = _entry!.isSaved;
    final targetSaved = !isCurrentlySaved;

    try {
      if (targetSaved) {
        final primarySense = _entry!.senses.isNotEmpty
            ? _entry!.senses.first
            : null;
        final primaryExample = (primarySense?.examples.isNotEmpty ?? false)
            ? primarySense!.examples.first.fullText
            : '';
        final cefr = primarySense?.cefrLevel.isNotEmpty == true
            ? primarySense!.cefrLevel
            : 'B2';
        final phonetic = _entry!.ukPhonetic.isNotEmpty
            ? _entry!.ukPhonetic
            : _entry!.usPhonetic;
        final audioUrl = _entry!.ukAudioUrl ?? _entry!.usAudioUrl;
        final definition =
            primarySense?.definition ??
            (_entry!.senses.isNotEmpty ? _entry!.senses.first.definition : '');

        final allCollocations = [
          ..._entry!.collocations,
          if (primarySense != null) ...primarySense.collocations,
        ];

        final clean = WordLookupDictionaryService.cleanToken(_entry!.word);
        final item = FlashcardItem(
          id:
              WordLookupDictionaryService().getSavedWordId(clean) ??
              'wb_${DateTime.now().millisecondsSinceEpoch}',
          word: _entry!.word,
          phonetic: phonetic,
          cefrLevel: cefr,
          definition: definition,
          example: primaryExample,
          audioUrl: audioUrl,
          collocations: allCollocations,
          idioms: _entry!.idioms,
        );

        final savedItem = await _repository.addWord(item);
        if (!mounted) return;
        final assignedId = savedItem.id.isNotEmpty ? savedItem.id : item.id;
        WordLookupDictionaryService().registerSavedWord(
          _entry!.word,
          id: assignedId,
        );

        if (mounted) {
          setState(() {
            _entry = _entry!.copyWith(isSaved: true);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Saved "${_entry!.word}" to IELTS Word Bank!'),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else {
        final clean = WordLookupDictionaryService.cleanToken(_entry!.word);
        var id = WordLookupDictionaryService().getSavedWordId(clean);
        if (id == null || id.isEmpty) {
          try {
            final items = await _repository.getWordBankItems();
            final match = items.firstWhere(
              (item) =>
                  WordLookupDictionaryService.cleanToken(item.word) == clean,
              orElse: () => items.firstWhere(
                (item) => item.word.toLowerCase() == _entry!.word.toLowerCase(),
                orElse: () => FlashcardItem(
                  id: clean,
                  word: _entry!.word,
                  phonetic: '',
                  cefrLevel: '',
                  definition: '',
                  example: '',
                ),
              ),
            );
            id = match.id.isNotEmpty ? match.id : clean;
          } catch (_) {
            id = clean;
          }
        }

        final success = await _repository.removeWord(id);
        if (success) {
          WordLookupDictionaryService().unregisterSavedWord(clean);
          if (mounted) {
            setState(() {
              _entry = _entry!.copyWith(isSaved: false);
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Removed "${_entry!.word}" from IELTS Word Bank.',
                ),
                duration: const Duration(seconds: 2),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        } else {
          throw Exception('Failed to delete word');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update Word Bank for "${_entry!.word}".'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      _isTogglingBookmark = false;
    }
  }

  void _copyDefinition() {
    if (_entry == null) return;
    HapticFeedback.lightImpact();
    final buffer = StringBuffer();
    buffer.writeln('${_entry!.word} (${_entry!.partOfSpeech})');
    buffer.writeln('UK ${_entry!.ukPhonetic} • US ${_entry!.usPhonetic}\n');
    for (final s in _entry!.senses) {
      buffer.writeln('• ${s.displayTitle} ${s.cefrLevel} ${s.grammaticalCode}');
      buffer.writeln('  ${s.definition}');
      for (final ex in s.examples) {
        buffer.writeln('  - ${ex.fullText}');
      }
      buffer.writeln();
    }
    Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Definition copied to clipboard!'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final palette =
        ThemeScope.maybeOf(context)?.palette ?? AppColors.currentPalette;

    return Scaffold(
      backgroundColor: isDark
          ? palette.darkBackground
          : palette.lightBackground,
      appBar: AppBar(
        title: Text(
          widget.word,
          style: AppTypography.h3.copyWith(
            fontWeight: FontWeight.bold,
            color: isDark ? palette.darkTextPrimary : palette.lightTextPrimary,
          ),
        ),
        actions: [
          if (_entry != null)
            IconButton(
              icon: Icon(
                _entry!.isSaved
                    ? Icons.bookmark_added_rounded
                    : Icons.bookmark_add_outlined,
                color: _entry!.isSaved
                    ? AppColors.success
                    : (isDark
                          ? palette.darkTextPrimary
                          : palette.lightTextPrimary),
              ),
              tooltip: _entry!.isSaved
                  ? 'Saved in Word Bank'
                  : 'Save to Word Bank',
              onPressed: _toggleBookmark,
            ),
        ],
      ),
      body: _buildBody(isDark, palette),
    );
  }

  Widget _buildBody(bool isDark, AppColorPalette palette) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: isDark ? palette.darkPrimary : palette.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Loading full definition for "${widget.word}"...',
              style: TextStyle(
                color: isDark
                    ? palette.darkTextSecondary
                    : palette.lightTextSecondary,
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null || _entry == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 48,
                color: palette.darkTextMuted,
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage ?? 'Definition not found.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyLg.copyWith(
                  color: isDark
                      ? palette.darkTextSecondary
                      : palette.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 16),
              DSButton(
                text: 'Try Again',
                variant: DSButtonVariant.outline,
                onPressed: _loadDefinition,
              ),
            ],
          ),
        ),
      );
    }

    return WordDefinitionArticle(
      entry: _entry!,
      selectedPosFilter: _selectedPosFilter,
      onFilterSelected: (pos) => setState(() => _selectedPosFilter = pos),
      audioPlayer: _audioPlayer,
      onCopy: _copyDefinition,
      isDark: isDark,
      palette: palette,
    );
  }
}
