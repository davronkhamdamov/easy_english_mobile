import 'package:flutter/material.dart';

import '../../../dashboard/domain/entities/skill_progress.dart';
import '../../../dashboard/presentation/screens/skill_progress_screen.dart';
import '../../../dashboard/presentation/widgets/learning_progress_model.dart';
import '../../../dashboard/presentation/widgets/learning_progress_scene.dart';

enum _SampleProgress {
  early('Early', 2, 8),
  growing('Growing', 14, 48),
  advanced('Advanced', 80, 190);

  const _SampleProgress(this.label, this.grammar, this.words);

  final String label;
  final int grammar;
  final int words;
}

class ProgressModelGalleryScreen extends StatefulWidget {
  const ProgressModelGalleryScreen({super.key});

  @override
  State<ProgressModelGalleryScreen> createState() =>
      _ProgressModelGalleryScreenState();
}

class _ProgressModelGalleryScreenState
    extends State<ProgressModelGalleryScreen> {
  _SampleProgress _sample = _SampleProgress.growing;

  static const _skillPreview = SkillProgress(
    assessments: {
      ProgressSkill.listening: SkillAssessment(foundation: true),
      ProgressSkill.reading: SkillAssessment(band: 6),
      ProgressSkill.speaking: SkillAssessment(band: 8),
    },
    grammar: {'A1': (completed: 4, total: 4), 'A2': (completed: 3, total: 4)},
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('3D Progress Models')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Sample progress', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final sample in _SampleProgress.values)
                        ChoiceChip(
                          label: Text(sample.label),
                          selected: _sample == sample,
                          onSelected: (selected) {
                            if (selected) setState(() => _sample = sample);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    liveRegion: true,
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 4,
                      children: [
                        _ModelLegendItem(
                          color: colors.primary,
                          label: '${_sample.grammar} grammar topics',
                        ),
                        _ModelLegendItem(
                          color: colors.tertiary,
                          label: '${_sample.words} vocabulary words',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.layers_outlined),
                      label: const Text('Preview skill pyramids'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const SkillProgressScreen(
                            initialProgress: _skillPreview,
                            preview: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const gap = 12.0;
                      final width = constraints.maxWidth;
                      final cardWidth = width >= 600
                          ? (width - gap) / 2
                          : width;

                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          _ProgressModelCard(
                            width: cardWidth,
                            title: 'Glass pyramid',
                            child: const SizedBox(
                              height: 196,
                              child: Column(
                                children: [
                                  Expanded(child: GlassPyramidPreview()),
                                  Text('Static preview'),
                                  SizedBox(height: 8),
                                ],
                              ),
                            ),
                          ),
                          for (final form in LearningProgressForm.values)
                            _ProgressModelCard(
                              width: cardWidth,
                              title: form.label,
                              child: LearningProgressScene(
                                form: form,
                                grammar: _sample.grammar,
                                words: _sample.words,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressModelCard extends StatelessWidget {
  const _ProgressModelCard({
    required this.width,
    required this.title,
    required this.child,
  });

  final double width;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.outlineVariant),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.primaryContainer, colors.surface],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.titleMedium),
          ),
          child,
        ],
      ),
    );
  }
}

class _ModelLegendItem extends StatelessWidget {
  const _ModelLegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 8, color: color),
        const SizedBox(width: 6),
        Flexible(child: Text(label)),
      ],
    );
  }
}
