import 'package:flutter/material.dart';
import '../../../../design_system/components/rich_markdown/ds_rich_markdown.dart';
import '../../data/repositories/grammar_repository_impl.dart';
import '../../domain/entities/grammar_lesson_category.dart';
import '../../domain/entities/grammar_topic.dart';
import '../../domain/repositories/grammar_repository.dart';
import '../widgets/grammar_topic_card.dart';
import '../widgets/lesson_category_card.dart';
import 'grammar_article_screen.dart';

/// Lists categories before opening the lessons in a selected category.
class GeneralLessonsScreen extends StatefulWidget {
  final GrammarRepository? repository;

  const GeneralLessonsScreen({super.key, this.repository});

  @override
  State<GeneralLessonsScreen> createState() => _GeneralLessonsScreenState();
}

class _GeneralLessonsScreenState extends State<GeneralLessonsScreen> {
  late final GrammarRepository _repository;
  late Future<List<GrammarLessonCategory>> _categories;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? GrammarRepositoryImpl();
    _categories = _repository.getLessonCategories();
  }

  Future<void> _refresh() async {
    final categories = _repository.getLessonCategories();
    setState(() {
      _categories = categories;
    });
    await categories;
  }

  IconData _iconFor(String name) => switch (name.toLowerCase()) {
    'edit' || 'edit_note' || 'writing' => Icons.edit_note_rounded,
    'mic' || 'speaking' => Icons.mic_none_rounded,
    'lightbulb' || 'tips' => Icons.lightbulb_outline_rounded,
    'school' => Icons.school_outlined,
    _ => Icons.auto_stories_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'General Lessons',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<List<GrammarLessonCategory>>(
        future: _categories,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _LessonListMessage(
              message: 'Could not load lesson categories.',
              onRetry: _refresh,
            );
          }
          final categories = (snapshot.data ?? const <GrammarLessonCategory>[])
              .where((category) => category.id != 'grammar')
              .toList();
          if (categories.isEmpty) {
            return _LessonListMessage(
              message: 'No lesson categories yet.',
              onRetry: _refresh,
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 8, bottom: 24),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 7,
                  ),
                  child: SizedBox(
                    height: 200,
                    child: LessonCategoryCard(
                      repository: _repository,
                      category: category,
                      icon: _iconFor(category.iconName),
                      isSelected: false,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => GeneralLessonCategoryScreen(
                            category: category,
                            repository: _repository,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class GeneralLessonCategoryScreen extends StatefulWidget {
  final GrammarLessonCategory category;
  final GrammarRepository repository;

  const GeneralLessonCategoryScreen({
    super.key,
    required this.category,
    required this.repository,
  });

  @override
  State<GeneralLessonCategoryScreen> createState() =>
      _GeneralLessonCategoryScreenState();
}

class _GeneralLessonCategoryScreenState
    extends State<GeneralLessonCategoryScreen> {
  late Future<List<GrammarTopic>> _topics;

  @override
  void initState() {
    super.initState();
    _topics = widget.repository.getTopicsByType(widget.category.id);
  }

  Future<void> _refresh() async {
    final topics = widget.repository.getTopicsByType(widget.category.id);
    setState(() {
      _topics = topics;
    });
    await topics;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.category.name,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
    body: FutureBuilder<List<GrammarTopic>>(
      future: _topics,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _LessonListMessage(
            message: 'Could not load lessons.',
            onRetry: _refresh,
          );
        }
        final topics = snapshot.data ?? const <GrammarTopic>[];
        if (topics.isEmpty) {
          return _LessonListMessage(
            message: 'No lessons in this category yet.',
            onRetry: _refresh,
          );
        }
        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 8, bottom: 24),
            itemCount: topics.length,
            itemBuilder: (context, index) {
              final topic = topics[index];
              return GrammarTopicCard(
                topic: topic,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => topic.type == 'vocabulary'
                        ? GrammarArticleScreen(topic: topic)
                        : _GeneralLessonDetailScreen(
                            topic: topic,
                            category: widget.category.name,
                          ),
                  ),
                ),
              );
            },
          ),
        );
      },
    ),
  );
}

class _LessonListMessage extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _LessonListMessage({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () async {
            try {
              await onRetry();
            } catch (_) {
              // The FutureBuilder displays the failed request with another retry.
            }
          },
          child: const Text('Retry'),
        ),
      ],
    ),
  );
}

class _GeneralLessonDetailScreen extends StatelessWidget {
  final GrammarTopic topic;
  final String category;

  const _GeneralLessonDetailScreen({
    required this.topic,
    required this.category,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(category)),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          topic.title,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (topic.description.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(topic.description, style: Theme.of(context).textTheme.bodyLarge),
        ],
        const SizedBox(height: 16),
        DSRichMarkdown(topic.markdownContent),
      ],
    ),
  );
}
