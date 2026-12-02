import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../grammar/domain/entities/grammar_topic.dart';
import '../../../grammar/presentation/screens/grammar_article_screen.dart';
import '../../../practice/data/datasources/polysemy_vocab_data.dart';
import '../../../practice/data/datasources/vocabulary_topic_seed_data.dart';
import '../../../practice/presentation/screens/polysemy_category_screen.dart';
import '../../../practice/presentation/screens/vocabulary_roadmap_screen.dart';
import '../../../word_bank/presentation/screens/word_bank_screen.dart';

class VocabularyEssentialItem {
  final String id;
  final String title;
  final String subtitle;
  final String actionLabel;
  final IconData icon;
  final String? categoryId;

  const VocabularyEssentialItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.icon,
    this.categoryId,
  });
}

/// Vocabularies section displaying horizontally scrollable topics
/// matching the Grammar topic architecture with rich markdown article lessons.
class EssentialVocabulariesSectionWidget extends StatelessWidget {
  final List<VocabularyEssentialItem> items;
  final List<GrammarTopic>? topics;
  final VoidCallback? onSeeAllTap;
  final double horizontalPadding;

  // Curated IELTS vocabulary collections with dedicated polysemy practice (legacy fallback)
  static const List<VocabularyEssentialItem> mockVocabularies = [
    VocabularyEssentialItem(
      id: 'v100',
      title: 'Top 100 IELTS Words',
      subtitle: 'Multi-meaning words tested in Reading & Task 2',
      actionLabel: 'Practice',
      icon: Icons.menu_book_rounded,
      categoryId: 'ielts_100',
    ),
    VocabularyEssentialItem(
      id: 'v200',
      title: 'Top 200 Academic Words',
      subtitle: 'Band 7.5–9.0 polysemes & contextual usage',
      actionLabel: 'Practice',
      icon: Icons.psychology_rounded,
      categoryId: 'ielts_200',
    ),
    VocabularyEssentialItem(
      id: 'v2',
      title: 'Topic Collocations: Environment',
      subtitle: 'Essential phrasal verbs & idiom pairs',
      actionLabel: 'Open',
      icon: Icons.auto_stories_rounded,
    ),
    VocabularyEssentialItem(
      id: 'v3',
      title: 'Speaking Part 2 Descriptors',
      subtitle: 'Fluency phrases & connector vocabulary',
      actionLabel: 'Learn',
      icon: Icons.record_voice_over_outlined,
    ),
    VocabularyEssentialItem(
      id: 'v4',
      title: 'Writing Task 1 Data Verbs',
      subtitle: 'Fluctuation, trend & percentage verbs',
      actionLabel: 'Practice',
      icon: Icons.show_chart_rounded,
    ),
    VocabularyEssentialItem(
      id: 'v5',
      title: 'Formal Synonym Replace',
      subtitle: 'Swap informal words for C1/C2 terms',
      actionLabel: 'Open',
      icon: Icons.find_replace_rounded,
    ),
    VocabularyEssentialItem(
      id: 'v6',
      title: 'Pronunciation & Intonation',
      subtitle: 'Stress patterns & silent letters',
      actionLabel: 'Start',
      icon: Icons.volume_up_outlined,
    ),
  ];

  const EssentialVocabulariesSectionWidget({
    super.key,
    this.items = mockVocabularies,
    this.topics,
    this.onSeeAllTap,
    this.horizontalPadding = 0,
  });

  void _openRoadmap(BuildContext context) {
    if (onSeeAllTap != null) {
      onSeeAllTap!();
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const VocabularyRoadmapScreen(),
        ),
      );
    }
  }

  void _openTopicArticle(BuildContext context, GrammarTopic topic) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GrammarArticleScreen(
          topic: topic,
          customTitle: 'Vocabulary Masterclass',
        ),
      ),
    );
  }

  IconData _getTopicIcon(GrammarTopic topic) {
    final lower =
        '${topic.iconName} ${topic.title} ${topic.category}'.toLowerCase();
    if (lower.contains('psychology') || lower.contains('academic')) {
      return Icons.psychology_rounded;
    }
    if (lower.contains('eco') ||
        lower.contains('environment') ||
        lower.contains('climate')) {
      return Icons.eco_rounded;
    }
    if (lower.contains('chart') ||
        lower.contains('trend') ||
        lower.contains('data')) {
      return Icons.show_chart_rounded;
    }
    if (lower.contains('replace') || lower.contains('synonym')) {
      return Icons.find_replace_rounded;
    }
    if (lower.contains('voice') || lower.contains('speaking')) {
      return Icons.record_voice_over_outlined;
    }
    return Icons.auto_stories_rounded;
  }

  void _handleLegacyItemTap(BuildContext context, VocabularyEssentialItem item) {
    if (item.categoryId != null) {
      final category = PolysemyVocabData.getCategoryById(item.categoryId!);
      if (category != null) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PolysemyCategoryScreen(category: category),
          ),
        );
        return;
      }
    }
    if (onSeeAllTap != null) {
      onSeeAllTap!();
    } else {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const WordBankScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Use topic architecture by default or when topics provided
    final bool useTopicCards =
        topics != null || items == mockVocabularies;
    final List<GrammarTopic> activeTopics =
        topics ?? VocabularyTopicSeedData.topics;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title Header ("Vocabularies >")
        InkWell(
          onTap: () => _openRoadmap(context),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding + 4,
              vertical: 6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Vocabularies',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        if (useTopicCards)
          // Grammar-like Topic Banner Carousel (Height 244)
          SizedBox(
            height: 244,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 12,
              ),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: activeTopics.length,
              separatorBuilder: (context, index) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final topic = activeTopics[index];
                return _buildVocabularyTopicCard(context, topic, isDark);
              },
            ),
          )
        else
          // Legacy 3-row list if custom items explicitly provided
          _buildLegacyItemsList(context),
      ],
    );
  }

  Widget _buildVocabularyTopicCard(
    BuildContext context,
    GrammarTopic topic,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final icon = _getTopicIcon(topic);
    final eyebrow = topic.category.isNotEmpty
        ? topic.category.toUpperCase()
        : 'CEFR ${topic.cefrLevel}';

    return Container(
      width: 300,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(
            alpha: isDark ? 0.15 : 0.25,
          ),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.pitchBlack.withValues(alpha: isDark ? 0.35 : 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: () => _openTopicArticle(context, topic),
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            children: [
              // Background Decorative Monochrome Icon
              Positioned(
                right: -10,
                top: -10,
                child: Icon(
                  icon,
                  size: 140,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
                ),
              ),

              // Content Layout
              Padding(
                padding: const EdgeInsets.all(18.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Eyebrow label + CEFR badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.08,
                            ),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: theme.colorScheme.outline.withValues(
                                alpha: isDark ? 0.15 : 0.2,
                              ),
                            ),
                          ),
                          child: Text(
                            eyebrow,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            topic.cefrLevel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Main Title
                    Text(
                      topic.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        letterSpacing: -0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // Subtitle / Description
                    Text(
                      topic.description.isNotEmpty
                          ? topic.description
                          : 'Master essential vocabulary patterns for IELTS.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 12,
                        height: 1.35,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),

                    // Bottom Monochrome Glass Pill Action Card
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: theme.colorScheme.outline.withValues(
                                alpha: isDark ? 0.15 : 0.25,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.auto_stories_rounded,
                                size: 14,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  topic.rules.isNotEmpty
                                      ? '${topic.rules.length} ${topic.rules.length == 1 ? "Word Sense" : "Word Senses"}'
                                      : 'Vocabulary Guide',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.onSurface,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Study',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.surface,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegacyItemsList(BuildContext context) {
    final List<List<VocabularyEssentialItem>> pages = [];
    for (var i = 0; i < items.length; i += 3) {
      pages.add(
        items.sublist(i, (i + 3 > items.length) ? items.length : i + 3),
      );
    }

    return SizedBox(
      height: 240,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: 12,
        ),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: pages.length,
        separatorBuilder: (context, index) => const SizedBox(width: 16),
        itemBuilder: (context, pageIndex) {
          final pageItems = pages[pageIndex];
          return SizedBox(
            width: 320,
            child: Column(
              children: pageItems
                  .map((item) => _buildLegacyRow(context, item))
                  .toList(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLegacyRow(
    BuildContext context,
    VocabularyEssentialItem item,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(
            alpha: isDark ? 0.15 : 0.25,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _handleLegacyItemTap(context, item),
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: theme.colorScheme.outline.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Icon(
                    item.icon,
                    color: theme.colorScheme.onSurface,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: theme.colorScheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: theme.colorScheme.outline.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    item.actionLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.surface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
