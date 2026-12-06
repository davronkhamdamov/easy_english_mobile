import 'package:flutter/material.dart';

/// Text input field and action button widget for sentence submission.
class SentenceInputField extends StatelessWidget {
  final TextEditingController controller;
  final String targetWord;
  final bool enabled;
  final bool useAllSelectedWords;
  final Widget submitButton;

  const SentenceInputField({
    super.key,
    required this.controller,
    required this.targetWord,
    this.enabled = true,
    this.useAllSelectedWords = false,
    required this.submitButton,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Sentence:',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          readOnly: !enabled,
          maxLength: 1000,
          maxLines: 4,
          onTapOutside: (_) => FocusScope.of(context).unfocus(),
          style: TextStyle(color: theme.colorScheme.onSurface),
          decoration: InputDecoration(
            hintText: useAllSelectedWords
                ? 'Use all the selected words in one sentence.'
                : targetWord.isEmpty
                ? 'Write a sentence about anything.'
                : 'Type your sentence incorporating "$targetWord"...',
            hintStyle: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.5,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: theme.colorScheme.outline.withValues(
                  alpha: isDark ? 0.15 : 0.2,
                ),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: theme.colorScheme.outline.withValues(
                  alpha: isDark ? 0.15 : 0.2,
                ),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: theme.colorScheme.onSurface,
                width: 1.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, height: 50, child: submitButton),
      ],
    );
  }
}
