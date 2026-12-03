import 'package:flutter/material.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../design_system/components/badge/ds_badge.dart';
import '../../../../design_system/components/button/ds_button.dart';
import '../../data/datasources/word_search_history_service.dart';
import '../../data/datasources/word_suggestion_service.dart';

class VocabularySearchResults extends StatelessWidget {
  const VocabularySearchResults({
    super.key,
    required this.query,
    required this.suggestions,
    required this.history,
    required this.isSearching,
    required this.loadingWord,
    required this.isDark,
    required this.palette,
    required this.onLookup,
    required this.onClearHistory,
    required this.onRemoveHistoryItem,
  });

  final String query;
  final List<WordSuggestion> suggestions;
  final List<WordSearchHistoryItem> history;
  final bool isSearching;
  final String? loadingWord;
  final bool isDark;
  final AppColorPalette palette;
  final ValueChanged<String> onLookup;
  final VoidCallback onClearHistory;
  final ValueChanged<String> onRemoveHistoryItem;

  @override
  Widget build(BuildContext context) {
    if (query.trim().isNotEmpty) return _buildSuggestions(context);
    if (history.isNotEmpty) return _buildHistory(context);
    return _buildPlaceholder();
  }

  Widget _buildSuggestions(BuildContext context) {
    if (suggestions.isEmpty && !isSearching) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Column(
            children: [
              Text(
                'No suggestions found for "${query.trim()}"',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark
                      ? palette.darkTextSecondary
                      : palette.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 12),
              DSButton(
                text: 'Look up in Dictionary',
                variant: DSButtonVariant.outline,
                onPressed: () => onLookup(query),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                size: 16,
                color: isDark ? palette.darkPrimary : palette.primary,
              ),
              const SizedBox(width: 6),
              Text(
                'Suggestions',
                style: AppTypography.label.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  letterSpacing: 0.5,
                  color: isDark
                      ? palette.darkTextSecondary
                      : palette.lightTextSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        ...suggestions.map((suggestion) {
          final matchQuery = query.toLowerCase();
          final word = suggestion.word;
          final matchIndex = word.toLowerCase().indexOf(matchQuery);
          final isItemLoading = loadingWord == word.toLowerCase();

          // Wrapped in Material with shape for proper ink splashes and no assertions
          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            child: Material(
              color: isDark ? palette.darkSurface : palette.lightSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                side: BorderSide(
                  color: isDark ? palette.darkBorder : palette.lightBorder,
                  width: 1.0,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 2,
                ),
                leading: Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: isDark
                      ? palette.darkTextMuted
                      : palette.lightTextMuted,
                ),
                title: Row(
                  children: [
                    Expanded(
                      child: matchIndex >= 0
                          ? RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontSize: 15,
                                  color: isDark
                                      ? palette.darkTextPrimary
                                      : palette.lightTextPrimary,
                                ),
                                children: [
                                  TextSpan(text: word.substring(0, matchIndex)),
                                  TextSpan(
                                    text: word.substring(
                                      matchIndex,
                                      matchIndex + matchQuery.length,
                                    ),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: isDark
                                          ? palette.darkPrimary
                                          : palette.primary,
                                    ),
                                  ),
                                  TextSpan(
                                    text: word.substring(
                                      matchIndex + matchQuery.length,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Text(
                              word,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? palette.darkTextPrimary
                                    : palette.lightTextPrimary,
                              ),
                            ),
                    ),
                    if (suggestion.partOfSpeech != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        suggestion.partOfSpeech!,
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontStyle: FontStyle.italic,
                          fontSize: 12,
                          color: isDark
                              ? palette.darkTextSecondary
                              : palette.lightTextSecondary,
                        ),
                      ),
                    ],
                    if (suggestion.cefrLevel != null) ...[
                      const SizedBox(width: 8),
                      DSBadge(
                        label: suggestion.cefrLevel!,
                        variant: DSBadgeVariant.neutral,
                      ),
                    ],
                  ],
                ),
                subtitle: suggestion.meaningHint != null
                    ? Text(
                        suggestion.meaningHint!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? palette.darkTextMuted
                              : palette.lightTextMuted,
                        ),
                      )
                    : null,
                // Loading indicator directly on the option when clicked
                trailing: isItemLoading
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: isDark ? palette.darkPrimary : palette.primary,
                        ),
                      )
                    : Icon(
                        Icons.north_west_rounded,
                        size: 16,
                        color: isDark
                            ? palette.darkTextMuted
                            : palette.lightTextMuted,
                      ),
                onTap: () {
                  FocusScope.of(context).unfocus();
                  onLookup(suggestion.word);
                },
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildHistory(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 18,
                    color: isDark
                        ? palette.darkTextSecondary
                        : palette.lightTextSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Search History',
                    style: AppTypography.label.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      letterSpacing: 0.5,
                      color: isDark
                          ? palette.darkTextSecondary
                          : palette.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '(${history.length})',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? palette.darkTextMuted
                          : palette.lightTextMuted,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: onClearHistory,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Text(
                    'Clear All',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? palette.darkTextMuted
                          : palette.lightTextMuted,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        ...history.map((item) {
          final isItemLoading = loadingWord == item.word.toLowerCase();

          // Wrapped in Material with shape for proper ink splashes and no assertions
          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            child: Material(
              color: isDark ? palette.darkSurface : palette.lightSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                side: BorderSide(
                  color: isDark ? palette.darkBorder : palette.lightBorder,
                  width: 1.0,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 2,
                ),
                leading: Icon(
                  Icons.history_rounded,
                  size: 18,
                  color: isDark
                      ? palette.darkTextSecondary
                      : palette.lightTextSecondary,
                ),
                title: Row(
                  children: [
                    Text(
                      item.word,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: isDark
                            ? palette.darkTextPrimary
                            : palette.lightTextPrimary,
                      ),
                    ),
                    if (item.partOfSpeech != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        _shortPos(item.partOfSpeech!),
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontStyle: FontStyle.italic,
                          fontSize: 12,
                          color: isDark
                              ? palette.darkTextSecondary
                              : palette.lightTextSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
                subtitle: item.definition != null
                    ? Text(
                        item.definition!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? palette.darkTextMuted
                              : palette.lightTextMuted,
                        ),
                      )
                    : null,
                // Loading indicator directly on the option when clicked
                trailing: isItemLoading
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: isDark ? palette.darkPrimary : palette.primary,
                        ),
                      )
                    : IconButton(
                        icon: const Icon(Icons.close_rounded, size: 16),
                        color: isDark
                            ? palette.darkTextMuted
                            : palette.lightTextMuted,
                        tooltip: 'Remove',
                        onPressed: () => onRemoveHistoryItem(item.word),
                      ),
                onTap: () {
                  FocusScope.of(context).unfocus();
                  onLookup(item.word);
                },
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48.0),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.manage_search_rounded,
              size: 44,
              color: isDark
                  ? palette.darkTextMuted.withValues(alpha: 0.5)
                  : palette.lightTextMuted.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 12),
            Text(
              'Search any word to explore full definitions, pronunciations, and examples',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? palette.darkTextMuted : palette.lightTextMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _shortPos(String pos) {
    final lower = pos.toLowerCase();
    if (lower == 'noun') return 'n';
    if (lower == 'verb') return 'v';
    if (lower == 'adjective') return 'adj';
    if (lower == 'adverb') return 'adv';
    if (lower == 'preposition') return 'prep';
    return lower;
  }
}
