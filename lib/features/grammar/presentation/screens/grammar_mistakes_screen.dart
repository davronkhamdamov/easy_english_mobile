import 'package:flutter/material.dart';
import '../../domain/entities/grammar_mistake_record.dart';
import '../providers/grammar_provider.dart';
import '../widgets/grammar_error_widget.dart';
import '../widgets/mistake_record_card.dart';
import 'grammar_exercise_screen.dart';

class GrammarMistakesScreen extends StatefulWidget {
  final GrammarProvider? provider;

  const GrammarMistakesScreen({super.key, this.provider});

  @override
  State<GrammarMistakesScreen> createState() => _GrammarMistakesScreenState();
}

class _GrammarMistakesScreenState extends State<GrammarMistakesScreen> {
  late GrammarProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = widget.provider ?? GrammarProvider();
    _provider.addListener(_onProviderChange);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.loadMistakes();
    });
  }

  void _onProviderChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _provider.removeListener(_onProviderChange);
    if (widget.provider == null) _provider.dispose();
    super.dispose();
  }

  void _retryMistake(GrammarMistakeRecord mistake) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GrammarExerciseScreen(
          initialSentence: mistake.originalText,
          provider: _provider,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mistakes = _provider.mistakes;
    final weaknessCounts = <String, int>{};
    for (final mistake in mistakes.where((item) => !item.isResolved)) {
      weaknessCounts.update(
        mistake.ruleCategory,
        (count) => count + mistake.occurrenceCount,
        ifAbsent: () => mistake.occurrenceCount,
      );
    }
    final rankedWeaknesses = weaknessCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final isLoading = _provider.isLoading;
    final errorMessage = _provider.errorMessage;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Grammar Mistake Log',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _provider.loadMistakes(),
          ),
        ],
      ),
      body: isLoading && mistakes.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null && mistakes.isEmpty
          ? GrammarErrorWidget(
              errorMessage: errorMessage,
              onRetry: () => _provider.loadMistakes(),
            )
          : RefreshIndicator(
              color: theme.colorScheme.primary,
              backgroundColor: theme.colorScheme.surface,
              onRefresh: () => _provider.loadMistakes(),
              child: mistakes.isEmpty
                  ? Center(
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.check_circle_outline_rounded,
                              size: 48,
                              color: theme.colorScheme.outline,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No grammar mistakes logged!',
                              style: theme.textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () => _provider.loadMistakes(),
                              child: const Text('Refresh'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 24, top: 8),
                      children: [
                        if (rankedWeaknesses.isNotEmpty) ...[
                          _WeakAreasCard(weaknesses: rankedWeaknesses),
                          const SizedBox(height: 8),
                        ],
                        ...mistakes.map(
                          (item) => MistakeRecordCard(
                            mistake: item,
                            onRetry: () => _retryMistake(item),
                          ),
                        ),
                      ],
                    ),
            ),
    );
  }
}

class _WeakAreasCard extends StatelessWidget {
  final List<MapEntry<String, int>> weaknesses;

  const _WeakAreasCard({required this.weaknesses});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final topAreas = weaknesses.take(3).toList();

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.insights_rounded, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Your weak areas',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Ranked by repeated mistakes. Practice these rules to strengthen your grammar.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            ...topAreas.asMap().entries.map((entry) {
              final rank = entry.key + 1;
              final area = entry.value;
              return Padding(
                padding: const EdgeInsets.only(top: 7),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: theme.colorScheme.errorContainer,
                      child: Text(
                        '$rank',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onErrorContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        area.key,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '${area.value} ${area.value == 1 ? 'mistake' : 'mistakes'}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
