import 'package:flutter/material.dart';
import '../../../../design_system/components/rich_markdown/ds_rich_markdown.dart';
import '../../domain/entities/writing_prompt.dart';

class WritingPromptCard extends StatelessWidget {
  final WritingPrompt? prompt;
  final String fallbackPromptText;
  final List<WritingPrompt> availablePrompts;
  final ValueChanged<WritingPrompt>? onPromptSelected;

  const WritingPromptCard({
    super.key,
    this.prompt,
    this.fallbackPromptText = '',
    this.availablePrompts = const [],
    this.onPromptSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = prompt;

    if (p == null && fallbackPromptText.isEmpty) {
      return const SizedBox.shrink();
    }

    final promptText = p?.promptText ?? fallbackPromptText;
    final title = p?.title ?? 'IELTS Writing Prompt';
    final topic = p?.topic ?? 'General';
    final isTask1 = p?.taskTypeInt == 1 || p?.taskType.toLowerCase() == 'task1';
    final imageUrl = p?.imageUrl ?? '';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Chip(
              avatar: Icon(
                Icons.category_outlined,
                size: 14,
                color: theme.colorScheme.onSurface,
              ),
              label: Text(
                topic,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              side: BorderSide(
                color: theme.colorScheme.outline.withValues(alpha: 0.3),
              ),
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(height: 10),

            if (!isTask1 &&
                availablePrompts.length > 1 &&
                onPromptSelected != null) ...[
              DropdownButton<WritingPrompt>(
                isExpanded: true,
                value: prompt,
                underline: const SizedBox(),
                icon: const Icon(Icons.arrow_drop_down_circle_outlined),
                items: availablePrompts.map((item) {
                  return DropdownMenuItem<WritingPrompt>(
                    value: item,
                    child: Text(
                      item.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) onPromptSelected!(val);
                },
              ),
              const Divider(height: 16),
            ] else ...[
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
            ],

            DSRichMarkdown(promptText, enableInteractiveWordLookup: true),
            if (imageUrl.isNotEmpty)
              DSRichMarkdown('![Writing task figure](<$imageUrl>)'),
          ],
        ),
      ),
    );
  }
}
