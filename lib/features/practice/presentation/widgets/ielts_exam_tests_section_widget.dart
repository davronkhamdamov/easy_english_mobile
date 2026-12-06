import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../design_system/components/loading/test_loading_skeleton.dart';
import '../../domain/entities/ielts_practice_test.dart';
import '../screens/practice_test_overview_screen.dart';
import '../screens/practice_tests_list_screen.dart';

/// IELTS Practice Tests Section displaying IELTS practice exam papers.
///
/// Fully matching the production architecture and visual design of
/// [GrammarBannerCarouselWidget] and [EssentialVocabulariesSectionWidget]:
/// - Clean section header with arrow icon (without "Test 1, 2, 3" badges).
/// - Horizontally scrollable carousel of test papers (height: 244, width: 300).
/// - Clean card design with background decorative icon, category eyebrow, CEFR badge,
///   two-line title, subtitle, and bottom monochrome glass pill action card.
/// - Tapping a test card opens its available practice exercises.
class IeltsExamTestsSectionWidget extends StatelessWidget {
  final List<IeltsPracticeTest>? testItems;
  final double horizontalPadding;
  final ValueChanged<IeltsPracticeTest>? onOpenTest;
  final VoidCallback? onSeeAllTap;
  final bool isLoading;
  final VoidCallback? onRetry;
  final ValueChanged<WidgetBuilder?>? onPracticePaused;

  const IeltsExamTestsSectionWidget({
    super.key,
    this.testItems,
    this.horizontalPadding = 16,
    this.onOpenTest,
    this.onSeeAllTap,
    this.isLoading = false,
    this.onRetry,
    this.onPracticePaused,
  });

  void _openTest(BuildContext context, IeltsPracticeTest test) {
    if (onOpenTest != null) {
      onOpenTest!(test);
    } else {
      Navigator.of(context).push(
        PracticeTestOverviewScreen.route(test, onPracticePaused: onPracticePaused),
      );
    }
  }

  void _openAllTests(BuildContext context, List<IeltsPracticeTest> tests) {
    if (onSeeAllTap != null) {
      onSeeAllTap!();
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PracticeTestsListScreen(
            initialTests: tests.isEmpty ? null : tests,
            onPracticePaused: onPracticePaused,
          ),
        ),
      );
    }
  }

  IconData _getTopicIcon(IeltsPracticeTest test) {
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
    final tests = testItems ?? const <IeltsPracticeTest>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title Header ("Practice Tests >") matching Grammar header exactly
        InkWell(
          onTap: () => _openAllTests(context, tests),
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
                  'Practice Tests',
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

        if (tests.isNotEmpty || isLoading)
          SizedBox(
            height: 244,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 12,
              ),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: tests.isEmpty ? 1 : tests.length,
              separatorBuilder: (context, index) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                if (tests.isEmpty) {
                  return const SizedBox(
                    width: 300,
                    child: TestLoadingSkeleton(compact: true),
                  );
                }
                return _buildTestCard(context, tests[index], isDark);
              },
            ),
          ),
        if (onRetry != null)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding + 4),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                const Text('Practice tests could not be loaded.'),
                TextButton(onPressed: onRetry, child: const Text('Retry')),
              ],
            ),
          )
        else if (tests.isEmpty && !isLoading)
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding + 4,
              vertical: 12,
            ),
            child: Text(
              'No practice tests are published yet.',
              style: theme.textTheme.bodyMedium,
            ),
          ),
      ],
    );
  }

  Widget _buildTestCard(
    BuildContext context,
    IeltsPracticeTest test,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final icon = _getTopicIcon(test);
    final eyebrow = test.category.isNotEmpty
        ? test.category.toUpperCase()
        : 'IELTS EXAM';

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
          onTap: () => _openTest(context, test),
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
                    // Eyebrow label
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Main Title
                    Text(
                      test.title,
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
                      test.description.isNotEmpty
                          ? test.description
                          : test.skills.join(' • '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 12,
                        height: 1.35,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),

                    // Bottom Monochrome Glass Pill Action Card matching Grammars exactly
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
                                Icons.assignment_turned_in_rounded,
                                size: 14,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  test.summary,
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
                                  'Exam',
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
}
