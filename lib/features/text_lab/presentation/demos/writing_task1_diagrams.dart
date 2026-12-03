import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class Task1RenewablesChart extends StatelessWidget {
  const Task1RenewablesChart({super.key, required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> countries = [
      {'country': 'Norway', 'start': 64, 'end': 88, 'color': AppColors.primary},
      {
        'country': 'Germany',
        'start': 17,
        'end': 52,
        'color': AppColors.secondary,
      },
      {'country': 'Spain', 'start': 33, 'end': 48, 'color': AppColors.success},
      {
        'country': 'United Kingdom',
        'start': 7,
        'end': 41,
        'color': AppColors.warning,
      },
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Data Overview: 2010 vs 2025 (%)',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                'All Nations Increased',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...countries.map((item) {
            final start = item['start'] as int;
            final end = item['end'] as int;
            final name = item['country'] as String;
            final color = item['color'] as Color;

            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '2010: $start%  ➔  2025: $end% (+${end - start}%)',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: SizedBox(
                      height: 8,
                      child: Row(
                        children: [
                          Expanded(
                            flex: end,
                            child: Container(color: color),
                          ),
                          Expanded(
                            flex: 100 - end,
                            child: Container(
                              color: isDark
                                  ? AppColors.pureWhite.withValues(alpha: 0.1)
                                  : AppColors.pitchBlack.withValues(
                                      alpha: 0.06,
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class Task1DesalinationDiagram extends StatelessWidget {
  const Task1DesalinationDiagram({super.key, required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final stages = [
      {'step': '1', 'title': 'Intake & Grill', 'desc': 'Screen coarse debris'},
      {'step': '2', 'title': 'Pre-filtration', 'desc': 'Sand beds filtration'},
      {
        'step': '3',
        'title': 'Reverse Osmosis',
        'desc': 'High pressure RO membranes',
      },
      {'step': '4', 'title': 'Mineralization', 'desc': 'Lime & tap delivery'},
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Industrial Process Flow Sequence',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(stages.length, (i) {
              final stage = stages[i];
              return Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceVariant
                              : AppColors.lightSurfaceVariant,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 9,
                              backgroundColor: AppColors.primary,
                              child: Text(
                                stage['step']!,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.pureWhite,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              stage['title']!,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              stage['desc']!,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 8.5,
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (i < stages.length - 1)
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 14,
                        color: AppColors.primary,
                      ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
