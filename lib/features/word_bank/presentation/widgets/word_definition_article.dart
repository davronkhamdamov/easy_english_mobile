import 'package:flutter/material.dart';

import '../../../../core/audio/pronunciation_player.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../design_system/components/badge/ds_badge.dart';
import '../../domain/entities/word_definition_entry.dart';
import 'word_definition_header.dart';
import 'word_sense_card.dart';

/// The scrollable dictionary entry, with its sense filter and shared audio.
class WordDefinitionArticle extends StatelessWidget {
  const WordDefinitionArticle({
    super.key,
    required this.entry,
    required this.selectedPosFilter,
    required this.onFilterSelected,
    required this.audioPlayer,
    required this.onCopy,
    required this.isDark,
    required this.palette,
  });

  final WordDefinitionEntry entry;
  final String selectedPosFilter;
  final ValueChanged<String> onFilterSelected;
  final PronunciationPlayer audioPlayer;
  final VoidCallback onCopy;
  final bool isDark;
  final AppColorPalette palette;

  @override
  Widget build(BuildContext context) {
    final filtered = selectedPosFilter == 'All'
        ? entry.senses
        : entry.senses
              .where(
                (sense) =>
                    sense.partOfSpeech.toLowerCase() ==
                    selectedPosFilter.toLowerCase(),
              )
              .toList();

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        // 1. Article Header Card: Headword, POS, UK & US Phonetics + Audio + Copy Button
        WordDefinitionHeader(
          entry: entry,
          sharedAudioPlayer: audioPlayer,
          onCopy: onCopy,
        ),
        const SizedBox(height: AppSpacing.md),

        // 2. Part of Speech Filter Chips
        if (entry.allPartsOfSpeech.length > 1) ...[
          _buildFilterChips(),
          const SizedBox(height: AppSpacing.md),
        ],

        // 3. Section Title with Meaning Count
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Meanings & Senses (${filtered.length})',
                style: AppTypography.label.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  letterSpacing: 0.5,
                  color: isDark
                      ? palette.darkTextSecondary
                      : palette.lightTextSecondary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            DSBadge(
              label: '${entry.senses.length} TOTAL',
              variant: DSBadgeVariant.neutral,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),

        // 4. Sense Cards
        ...filtered.asMap().entries.map(
          (e) => WordSenseCard(
            key: ValueKey(e.value.id),
            sense: e.value,
            index: e.key,
            sharedAudioPlayer: audioPlayer,
          ),
        ),

        // 5. Common IELTS Collocations & Idioms Card
        if (entry.collocations.isNotEmpty || entry.idioms.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          _buildCollocationsCard(),
        ],

        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildFilterChips() {
    final filters = ['All', ...entry.allPartsOfSpeech];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((pos) {
          final isSelected =
              selectedPosFilter.toLowerCase() == pos.toLowerCase();
          final count = pos == 'All'
              ? entry.senses.length
              : entry.senses
                    .where(
                      (s) => s.partOfSpeech.toLowerCase() == pos.toLowerCase(),
                    )
                    .length;

          final shortPos = pos == 'All' ? 'All' : formatPartOfSpeechShort(pos);

          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: shortPos,
                      style: TextStyle(
                        fontStyle: pos == 'All'
                            ? FontStyle.normal
                            : FontStyle.italic,
                        fontFamily: pos == 'All' ? null : 'Georgia',
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                    TextSpan(
                      text: ' ($count)',
                      style: const TextStyle(fontStyle: FontStyle.normal),
                    ),
                  ],
                ),
              ),
              selected: isSelected,
              onSelected: (_) => onFilterSelected(pos),
              selectedColor: isDark ? palette.darkPrimary : palette.primary,
              backgroundColor: isDark
                  ? palette.darkSurface
                  : palette.lightSurface,
              labelStyle: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? (isDark ? palette.darkBackground : AppColors.pureWhite)
                    : (isDark
                          ? palette.darkTextSecondary
                          : palette.lightTextSecondary),
              ),
              side: BorderSide(
                color: isSelected
                    ? AppColors.transparent
                    : (isDark ? palette.darkBorder : palette.lightBorder),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCollocationsCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? palette.darkSurface : palette.lightSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: isDark ? palette.darkBorder : palette.lightBorder,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_stories_outlined,
                size: 18,
                color: isDark ? palette.darkTextPrimary : palette.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'IELTS Collocations & Phrases',
                style: AppTypography.h3.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: isDark
                      ? palette.darkTextPrimary
                      : palette.lightTextPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...entry.collocations.map(
                (col) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? palette.darkSurfaceVariant
                        : palette.lightSurfaceVariant,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark ? palette.darkBorder : palette.lightBorder,
                    ),
                  ),
                  child: Text(
                    col,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? palette.darkTextPrimary
                          : palette.lightTextPrimary,
                    ),
                  ),
                ),
              ),
              ...entry.idioms.map(
                (idiom) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color:
                        (isDark
                                ? AppColors.accentIndigo
                                : AppColors.accentIndigoMedium)
                            .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color:
                          (isDark
                                  ? AppColors.accentIndigo
                                  : AppColors.accentIndigoMedium)
                              .withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    idiom,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.accentIndigoLight
                          : AppColors.accentIndigoDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
