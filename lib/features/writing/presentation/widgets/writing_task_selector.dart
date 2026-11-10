import 'package:flutter/material.dart';

class WritingTaskSelector extends StatelessWidget {
  final String selectedTaskType; // 'task1' or 'task2'
  final ValueChanged<String> onTaskSelected;

  const WritingTaskSelector({
    super.key,
    required this.selectedTaskType,
    required this.onTaskSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTask1 = selectedTaskType.toLowerCase() == 'task1';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: ChoiceChip(
              showCheckmark: false,
              label: Center(
                child: Text(
                  'Task 1',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isTask1
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ),
              selected: isTask1,
              selectedColor: theme.colorScheme.primary,
              labelStyle: TextStyle(
                color: isTask1
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurface,
              ),
              onSelected: (_) => onTaskSelected('task1'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ChoiceChip(
              showCheckmark: false,
              label: Center(
                child: Text(
                  'Task 2',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: !isTask1
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ),
              selected: !isTask1,
              selectedColor: theme.colorScheme.primary,
              labelStyle: TextStyle(
                color: !isTask1
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurface,
              ),
              onSelected: (_) => onTaskSelected('task2'),
            ),
          ),
        ],
      ),
    );
  }
}
