import 'package:flutter/material.dart';
import '../../../grammar/data/repositories/grammar_repository_impl.dart';
import '../../../grammar/domain/entities/grammar_topic.dart';
import '../../../grammar/domain/repositories/grammar_repository.dart';
import '../../../grammar/presentation/screens/grammar_article_screen.dart';
import '../../../grammar/presentation/widgets/grammar_topic_card.dart';

/// Lists vocabulary topics and opens their article lessons.
class VocabularyRoadmapScreen extends StatefulWidget {
  final List<GrammarTopic>? initialTopics;
  final GrammarRepository? repository;
  final Future<void> Function()? onRefresh;

  const VocabularyRoadmapScreen({
    super.key,
    this.initialTopics,
    this.repository,
    this.onRefresh,
  });

  @override
  State<VocabularyRoadmapScreen> createState() =>
      _VocabularyRoadmapScreenState();
}

class _VocabularyRoadmapScreenState extends State<VocabularyRoadmapScreen> {
  late final GrammarRepository _repository;
  List<GrammarTopic> _topics = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? GrammarRepositoryImpl();
    if (widget.initialTopics != null && widget.initialTopics!.isNotEmpty) {
      _topics = List.from(widget.initialTopics!);
    } else {
      _loadVocabularyTopics();
    }
  }

  Future<void> _loadVocabularyTopics() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final remoteTopics = await _repository
          .getTopicsByType('vocabulary')
          .timeout(const Duration(seconds: 2));
      if (mounted) {
        setState(() {
          _topics = remoteTopics;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _topics = [];
          _errorMessage = 'Vocabulary lessons could not be loaded.';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleRefresh() async {
    if (widget.onRefresh != null) {
      await widget.onRefresh!();
      return;
    }
    await _loadVocabularyTopics();
  }

  void _openTopicArticle(GrammarTopic topic) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GrammarArticleScreen(
          topic: topic,
          customTitle: 'Vocabulary Masterclass',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Vocabulary Roadmap',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading && _topics.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              key: const Key('vocabulary_roadmap_refresh_indicator'),
              color: theme.colorScheme.primary,
              backgroundColor: theme.colorScheme.surface,
              onRefresh: _handleRefresh,
              child: _topics.isEmpty
                  ? CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _errorMessage ??
                                      'No vocabulary lessons are published yet.',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyLarge,
                                ),
                                if (_errorMessage != null) ...[
                                  const SizedBox(height: 12),
                                  TextButton(
                                    onPressed: _handleRefresh,
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(top: 8, bottom: 24),
                      itemCount: _topics.length,
                      itemBuilder: (context, index) {
                        final topic = _topics[index];
                        return GrammarTopicCard(
                          topic: topic,
                          onTap: () => _openTopicArticle(topic),
                        );
                      },
                    ),
            ),
    );
  }
}
