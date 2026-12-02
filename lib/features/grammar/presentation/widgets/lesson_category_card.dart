import 'package:flutter/material.dart';
import '../../domain/entities/grammar_lesson_category.dart';
import '../../domain/entities/grammar_topic.dart';
import '../../domain/repositories/grammar_repository.dart';

class LessonCategoryCard extends StatefulWidget {
  final GrammarLessonCategory category;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final GrammarRepository repository;

  const LessonCategoryCard({
    super.key,
    required this.category,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    required this.repository,
  });

  @override
  State<LessonCategoryCard> createState() => _LessonCategoryCardState();
}

class _LessonCategoryCardState extends State<LessonCategoryCard> {
  late Future<List<GrammarTopic>> _topics;

  @override
  void initState() {
    super.initState();
    _loadTopics();
  }

  void _loadTopics() {
    _topics = widget.repository.getTopicsByType(widget.category.id);
  }

  @override
  void didUpdateWidget(covariant LessonCategoryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.category != widget.category ||
        oldWidget.repository != widget.repository) {
      _loadTopics();
    }
  }

  String? _levelRange(List<GrammarTopic> topics) {
    const order = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
    final levels = topics
        .map((topic) => topic.cefrLevel.trim().toUpperCase())
        .toSet();
    final sorted = order.where(levels.contains).toList();
    if (sorted.isEmpty) return null;
    return sorted.length == 1 ? sorted.first : '${sorted.first}–${sorted.last}';
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final icon = widget.icon;
    final isSelected = widget.isSelected;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final selectedBackground = isDark
        ? const Color(0xFF272438)
        : theme.colorScheme.primaryContainer;
    final iconBackground = isDark
        ? const Color(0xFF39364B)
        : theme.colorScheme.surface;
    return Container(
      width: 300,
      decoration: BoxDecoration(
        color: isSelected ? selectedBackground : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.6)
              : theme.colorScheme.outline.withValues(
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
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          child: Stack(
            children: [
              Positioned(
                right: -12,
                top: -14,
                child: Icon(
                  icon,
                  size: 130,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.045),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: iconBackground.withValues(
                              alpha: isDark ? 0.9 : 0.8,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            icon,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            category.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.only(right: 26),
                      child: Text(
                        category.description.isEmpty
                            ? 'Browse topics in this category.'
                            : category.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const Spacer(),
                    FutureBuilder<List<GrammarTopic>>(
                      future: _topics,
                      builder: (context, snapshot) {
                        final topics = snapshot.data;
                        final levels = topics == null
                            ? null
                            : _levelRange(topics);
                        final summary = snapshot.hasError
                            ? 'Browse lessons'
                            : topics == null
                            ? 'Loading lessons…'
                            : '${topics.length} ${topics.length == 1 ? 'lesson' : 'lessons'}';
                        return Row(
                          children: [
                            Icon(
                              Icons.menu_book_rounded,
                              size: 14,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                summary,
                                style: theme.textTheme.labelMedium,
                              ),
                            ),
                            if (levels != null)
                              Text(
                                levels,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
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
                          Expanded(
                            child: Text(
                              'Explore lessons',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: theme.colorScheme.primary,
                          ),
                        ],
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
}
