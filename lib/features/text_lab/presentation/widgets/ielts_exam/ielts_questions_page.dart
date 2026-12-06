import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../design_system/components/badge/ds_badge.dart';
import '../../../../../design_system/components/rich_markdown/ds_rich_markdown.dart';
import '../../../../../design_system/components/rich_markdown/ds_rich_markdown_theme.dart';
import '../../../domain/entities/ielts_test_models.dart';
import 'ielts_choice_answers.dart';
import 'ielts_matching_answer.dart';
import 'ielts_text_answer.dart';

class IeltsQuestionsPage extends StatelessWidget {
  const IeltsQuestionsPage({
    super.key,
    required this.questions,
    required this.answers,
    required this.textControllers,
    required this.answeredCount,
    required this.bandScore,
    required this.onSingleChoice,
    required this.onMultiChoice,
    required this.onTextChanged,
    required this.onMatch,
    this.onExplain,
  });

  final List<IeltsTestQuestion> questions;
  final Map<String, Object?> answers;
  final Map<String, TextEditingController> textControllers;
  final int answeredCount;
  final double? bandScore;
  final void Function(String questionId, String option) onSingleChoice;
  final void Function(String questionId, String option, int maxPicks)
  onMultiChoice;
  final void Function(String questionId, String text) onTextChanged;
  final void Function(String questionId, String item, String option) onMatch;
  final ValueChanged<IeltsTestQuestion>? onExplain;

  bool get submitted => bandScore != null;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      key: const ValueKey('ielts_questions_scroll_view'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question summary banner
          _buildQuestionsHeaderSummary(isDark),
          const SizedBox(height: 20),

          // Render each question by its specific IELTS format
          for (final question in questions)
            _buildQuestionCard(context, question, isDark),
        ],
      ),
    );
  }

  Widget _buildQuestionsHeaderSummary(bool isDark) {
    final total = questions.length;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Questions Overview',
                  style: AppTypography.label.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$answeredCount of $total question sections completed',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          DSBadge(
            label: submitted ? 'BAND $bandScore' : '$answeredCount / $total',
            variant: submitted
                ? DSBadgeVariant.success
                : (answeredCount == total
                      ? DSBadgeVariant.success
                      : DSBadgeVariant.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(
    BuildContext context,
    IeltsTestQuestion question,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: isDark
              ? AppColors.darkBorder.withValues(alpha: 0.8)
              : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question Header: Question Type Badge & Number
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Question ${question.questionNumber}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              DSBadge(
                label: question.type.displayName,
                variant: DSBadgeVariant.neutral,
              ),
              if (question.paragraphReference != null) ...[
                const Spacer(),
                Text(
                  question.paragraphReference!,
                  style: TextStyle(
                    fontSize: 11,
                    fontStyle: FontStyle.italic,
                    color: isDark
                        ? AppColors.darkTextMuted
                        : AppColors.lightTextMuted,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),

          // Prompt Instruction
          Text(
            question.prompt,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              fontStyle: FontStyle.italic,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 10),

          // Question Prompt Text
          Text(
            question.questionText,
            style: AppTypography.bodyMd.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 14),

          _buildAnswerInput(question),

          // Post-Submission Explanation Box
          if (submitted) ...[
            const SizedBox(height: 14),
            _buildExplanationBox(context, question, isDark),
            if (onExplain case final explain?) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  clipBehavior: Clip.antiAlias,
                  child: Ink(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF6D35BE), Color(0xFF3546AB)],
                      ),
                    ),
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        textStyle: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      onPressed: () => explain(question),
                      icon: const Icon(Icons.auto_awesome, size: 16),
                      label: const Text('Analyze with AI'),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildAnswerInput(IeltsTestQuestion question) {
    final id = question.id;
    final answer = answers[id];
    return switch (question.type) {
      IeltsQuestionType.multipleChoiceSingle ||
      IeltsQuestionType.trueFalseNotGiven ||
      IeltsQuestionType.yesNoNotGiven => IeltsSingleChoiceAnswer(
        question: question,
        selectedOption: answer as String?,
        submitted: submitted,
        onSelected: (option) => onSingleChoice(id, option),
      ),
      IeltsQuestionType.multipleChoiceMulti => IeltsMultiChoiceAnswer(
        question: question,
        selectedOptions: (answer as Set<String>?) ?? const {},
        submitted: submitted,
        onToggle: (option, maxPicks) => onMultiChoice(id, option, maxPicks),
      ),
      IeltsQuestionType.fillInTheBlank ||
      IeltsQuestionType.shortAnswer => IeltsTextAnswer(
        question: question,
        controller: textControllers[id],
        submitted: submitted,
        onChanged: (text) => onTextChanged(id, text),
      ),
      IeltsQuestionType.matchingHeadings ||
      IeltsQuestionType.matchingFeatures => IeltsMatchingAnswer(
        question: question,
        selections: (answer as Map<String, String>?) ?? const {},
        submitted: submitted,
        onMatch: (item, option) => onMatch(id, item, option),
      ),
    };
  }

  Widget _buildExplanationBox(
    BuildContext context,
    IeltsTestQuestion question,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: primaryColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                color: primaryColor,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                'Official Examiner Explanation & Citation',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          DSRichMarkdown(
            question.explanation,
            shrinkWrap: true,
            enableInteractiveWordLookup: true,
            themeData:
                (isDark
                        ? DSRichMarkdownThemeData.dark(baseFontSize: 12.5)
                        : DSRichMarkdownThemeData.light(baseFontSize: 12.5))
                    .copyWith(
                      blockSpacing: 4.0,
                      p:
                          (isDark
                                  ? DSRichMarkdownThemeData.dark(
                                      baseFontSize: 12.5,
                                    )
                                  : DSRichMarkdownThemeData.light(
                                      baseFontSize: 12.5,
                                    ))
                              .p
                              .copyWith(
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                    ),
          ),
        ],
      ),
    );
  }
}
