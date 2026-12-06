import 'package:flutter/material.dart';
import '../../data/datasources/ielts_practice_test_remote_datasource.dart';
import '../../domain/entities/ielts_practice_test.dart';
import 'practice_test_overview_screen.dart';

/// Screen displaying the complete list of IELTS practice tests.
///
/// Navigated to when the user taps "Practice Tests >" on the Practice page,
/// matching how "Grammars >" opens [GrammarRoadmapScreen] and "Vocabularies >"
/// opens [VocabularyRoadmapScreen].
class PracticeTestsListScreen extends StatefulWidget {
  final List<IeltsPracticeTest>? initialTests;
  final Future<void> Function()? onRefresh;
  final ValueChanged<WidgetBuilder?>? onPracticePaused;

  const PracticeTestsListScreen({
    super.key,
    this.initialTests,
    this.onRefresh,
    this.onPracticePaused,
  });

  @override
  State<PracticeTestsListScreen> createState() =>
      _PracticeTestsListScreenState();
}

class _PracticeTestsListScreenState extends State<PracticeTestsListScreen> {
  late List<IeltsPracticeTest> _tests;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tests = widget.initialTests ?? [];
    if (widget.initialTests == null) {
      _loadTests();
    }
  }

  Future<void> _loadTests() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final tests = await IeltsPracticeTestRemoteDataSource().fetchTests();
      if (mounted) setState(() => _tests = tests);
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage = 'Practice tests could not be loaded.');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleRefresh() async {
    if (widget.onRefresh != null) {
      await widget.onRefresh!();
      return;
    }
    await _loadTests();
  }

  void _openTest(IeltsPracticeTest test) {
    Navigator.of(context).push(
      PracticeTestOverviewScreen.route(
        test,
        onPracticePaused: widget.onPracticePaused,
      ),
    );
  }

  IconData _getTestIcon(IeltsPracticeTest test) {
    final lower = '${test.category} ${test.title}'.toLowerCase();
    if (lower.contains('canopy') ||
        lower.contains('forest') ||
        lower.contains('architecture') ||
        lower.contains('eco')) {
      return Icons.eco_rounded;
    }
    if (lower.contains('neuro') ||
        lower.contains('brain') ||
        lower.contains('cognitive') ||
        lower.contains('psychology')) {
      return Icons.psychology_rounded;
    }
    if (lower.contains('ocean') ||
        lower.contains('marine') ||
        lower.contains('water') ||
        lower.contains('energy') ||
        lower.contains('tidal')) {
      return Icons.water_rounded;
    }
    return Icons.assignment_turned_in_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Practice Tests',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: RefreshIndicator(
        key: const Key('practice_tests_list_refresh_indicator'),
        onRefresh: _handleRefresh,
        color: theme.colorScheme.primary,
        backgroundColor: theme.colorScheme.surface,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(_errorMessage!, textAlign: TextAlign.center),
              )
            else if (_tests.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No practice tests are published yet.',
                  textAlign: TextAlign.center,
                ),
              )
            else
              // List of Test Cards
              ..._tests.asMap().entries.map((entry) {
                final index = entry.key;
                final test = entry.value;
                final icon = _getTestIcon(test);

                return Card(
                  key: Key('practice_test_item_$index'),
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: theme.colorScheme.outline.withValues(
                        alpha: isDark ? 0.15 : 0.25,
                      ),
                    ),
                  ),
                  elevation: 2,
                  color: theme.colorScheme.surface,
                  child: InkWell(
                    onTap: () => _openTest(test),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Category Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.08,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              test.category.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                                letterSpacing: 0.8,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Title with Icon
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withValues(
                                    alpha: 0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  icon,
                                  size: 20,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  test.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    height: 1.25,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Subtitle
                          Text(
                            test.description.isNotEmpty
                                ? test.description
                                : test.skills.join(' • '),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Divider(height: 1),
                          const SizedBox(height: 12),

                          // Bottom Action Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 14,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    test.summary,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Text(
                                    'Take Exam',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 16,
                                    color: theme.colorScheme.primary,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
