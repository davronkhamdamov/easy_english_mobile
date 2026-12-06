import 'package:flutter/material.dart';
import '../../data/repositories/grammar_repository_impl.dart';
import '../../domain/entities/grammar_lesson_category.dart';
import '../../domain/repositories/grammar_repository.dart';
import '../screens/general_lessons_screen.dart';
import 'lesson_category_card.dart';

class GeneralLessonsCarouselWidget extends StatefulWidget {
  final GrammarRepository? repository;
  final double horizontalPadding;

  const GeneralLessonsCarouselWidget({
    super.key,
    this.repository,
    this.horizontalPadding = 0,
  });

  @override
  State<GeneralLessonsCarouselWidget> createState() =>
      _GeneralLessonsCarouselWidgetState();
}

class _GeneralLessonsCarouselWidgetState
    extends State<GeneralLessonsCarouselWidget> {
  late final GrammarRepository _repository;
  late final Future<List<GrammarLessonCategory>> _categories;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? GrammarRepositoryImpl();
    _categories = _repository.getLessonCategories();
  }

  IconData _iconFor(String name) => switch (name.toLowerCase()) {
    'edit' || 'edit_note' || 'writing' => Icons.edit_note_rounded,
    'mic' || 'speaking' => Icons.mic_none_rounded,
    'lightbulb' || 'tips' => Icons.lightbulb_outline_rounded,
    'school' => Icons.school_outlined,
    _ => Icons.auto_stories_rounded,
  };

  void _openCategory(BuildContext context, GrammarLessonCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GeneralLessonCategoryScreen(
          category: category,
          repository: _repository,
        ),
      ),
    );
  }

  void _openLessons(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GeneralLessonsScreen(repository: _repository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder<List<GrammarLessonCategory>>(
      future: _categories,
      builder: (context, snapshot) {
        final isLoading = snapshot.connectionState != ConnectionState.done;
        final categories = (snapshot.data ?? const <GrammarLessonCategory>[])
            .where((category) => category.id != 'grammar')
            .toList();
        if (!isLoading && categories.isEmpty && !snapshot.hasError) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => _openLessons(context),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.horizontalPadding + 4,
                  vertical: 6,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'General Lessons',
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
            if (isLoading)
              const SizedBox(
                height: 224,
                child: Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: 'Loading lesson categories',
                  ),
                ),
              )
            else if (snapshot.hasError)
              SizedBox(
                height: 120,
                child: Center(
                  child: Text(
                    'Could not load lesson categories.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              SizedBox(
                height: 224,
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.horizontalPadding,
                    vertical: 12,
                  ),
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return LessonCategoryCard(
                      repository: _repository,
                      category: category,
                      icon: _iconFor(category.iconName),
                      isSelected: false,
                      onTap: () => _openCategory(context, category),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
