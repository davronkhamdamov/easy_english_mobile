import 'package:flutter/material.dart';

import '../../data/datasources/vocabulary_test_remote_datasource.dart';
import '../../domain/entities/vocabulary_test_category.dart';
import '../screens/vocab_context_quiz_screen.dart';

class VocabularyLessonTests extends StatefulWidget {
  const VocabularyLessonTests({
    super.key,
    required this.lessonId,
    this.dataSource,
  });

  final String lessonId;
  final VocabularyTestRemoteDataSource? dataSource;

  @override
  State<VocabularyLessonTests> createState() => _VocabularyLessonTestsState();
}

class _VocabularyLessonTestsState extends State<VocabularyLessonTests> {
  late final _dataSource =
      widget.dataSource ?? VocabularyTestRemoteDataSource();
  late var _categories = _dataSource.fetchCategories(widget.lessonId);
  String? _openingCategoryId;

  void _retry() {
    final categories = _dataSource.fetchCategories(widget.lessonId);
    setState(() {
      _categories = categories;
    });
  }

  Future<void> _openTest(VocabularyTestCategory category) async {
    if (_openingCategoryId != null) return;
    setState(() => _openingCategoryId = category.id);
    try {
      final words = await _dataSource.fetchWords(category.id);
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => VocabContextQuizScreen(
            title: category.title,
            items: words,
            showBandEstimate: false,
            saveProgress: (answers) =>
                _dataSource.submitAnswers(category.id, answers),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open this test. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _openingCategoryId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<VocabularyTestCategory>>(
      future: _categories,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox.shrink();
        }
        if (snapshot.hasError) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Vocabulary tests could not be loaded.'),
              TextButton(onPressed: _retry, child: const Text('Retry')),
            ],
          );
        }
        final categories = snapshot.data ?? const [];
        if (categories.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Test yourself',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final category in categories)
              Card(
                child: ListTile(
                  title: Text(category.title),
                  subtitle: Text(
                    [
                      if (category.description.isNotEmpty) category.description,
                      '${category.wordCount} ${category.wordCount == 1 ? 'word' : 'words'}',
                    ].join('\n'),
                  ),
                  trailing: _openingCategoryId == category.id
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right_rounded),
                  enabled: _openingCategoryId == null,
                  onTap: () => _openTest(category),
                ),
              ),
          ],
        );
      },
    );
  }
}
