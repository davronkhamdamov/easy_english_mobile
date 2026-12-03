import 'package:flutter/material.dart';
import '../../../grammar/data/repositories/grammar_repository_impl.dart';
import '../../../grammar/domain/entities/grammar_topic.dart';
import '../../../grammar/domain/repositories/grammar_repository.dart';
import '../../../grammar/presentation/screens/grammar_article_screen.dart';
import '../../../grammar/presentation/widgets/grammar_topic_card.dart';

/// Vocabulary Roadmap Screen displaying all structured vocabulary topics
/// with CEFR filtering and rich markdown article lessons.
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
  String _selectedCefrLevel = 'All';
  bool _isLoading = false;
  String? _errorMessage;

  static const List<String> _cefrFilters = ['All', 'B1', 'B2', 'C1', 'C2'];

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
          .timeout(const Duration(seconds: 2), onTimeout: () => []);
      if (mounted) {
        setState(() {
          _topics = remoteTopics;
          _errorMessage = remoteTopics.isEmpty
              ? 'No vocabulary lessons are published yet.'
              : null;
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

  List<GrammarTopic> get _filteredTopics {
    if (_selectedCefrLevel == 'All') {
      return _topics;
    }
    return _topics
        .where(
          (t) => t.cefrLevel.toUpperCase().contains(
            _selectedCefrLevel.toUpperCase(),
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayedTopics = _filteredTopics;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Vocabulary Roadmap',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // CEFR Level Filter Bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: _cefrFilters.map((level) {
                final isSelected = _selectedCefrLevel == level;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(level),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedCefrLevel = level);
                      }
                    },
                    selectedColor: theme.colorScheme.primaryContainer,
                    checkmarkColor: theme.colorScheme.onPrimaryContainer,
                    labelStyle: TextStyle(
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isSelected
                          ? theme.colorScheme.onPrimaryContainer
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 1),

          // Topics List or Status
          Expanded(
            child: _isLoading && _topics.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    key: const Key('vocabulary_roadmap_refresh_indicator'),
                    color: theme.colorScheme.primary,
                    backgroundColor: theme.colorScheme.surface,
                    onRefresh: _handleRefresh,
                    child: displayedTopics.isEmpty
                        ? Center(
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.auto_stories_rounded,
                                    size: 48,
                                    color: theme.colorScheme.outline,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _errorMessage ??
                                        'No vocabulary topics found for $_selectedCefrLevel.',
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                  const SizedBox(height: 12),
                                  ElevatedButton(
                                    onPressed: () {
                                      setState(
                                        () => _selectedCefrLevel = 'All',
                                      );
                                    },
                                    child: const Text('Show All Topics'),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(top: 8, bottom: 24),
                            itemCount: displayedTopics.length,
                            itemBuilder: (context, index) {
                              final topic = displayedTopics[index];
                              return GrammarTopicCard(
                                topic: topic,
                                onTap: () => _openTopicArticle(topic),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}
