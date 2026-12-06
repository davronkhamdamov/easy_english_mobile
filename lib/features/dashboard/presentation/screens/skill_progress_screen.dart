import 'package:flutter/material.dart';

import '../../../grammar/presentation/screens/grammar_roadmap_screen.dart';
import '../../../mock_exam/presentation/screens/mock_exam_selection_screen.dart';
import '../../../practice/presentation/screens/vocabulary_roadmap_screen.dart';
import '../../../sentence_builder/presentation/screens/sentence_builder_screen.dart';
import '../../../speaking/presentation/screens/speaking_screen.dart';
import '../../../writing/presentation/screens/writing_screen.dart';
import '../../domain/entities/skill_progress.dart';
import '../widgets/learning_progress_model.dart';
import 'skill_progress_milestones.dart';

typedef LoadSkillProgress = Future<SkillProgress?> Function();
typedef RecordSkillBand = Future<SkillProgress> Function(ProgressSkill, double);

class SkillProgressScreen extends StatefulWidget {
  const SkillProgressScreen({
    super.key,
    required this.initialProgress,
    this.loadProgress,
    this.recordBand,
    this.preview = false,
  });

  final SkillProgress? initialProgress;
  final LoadSkillProgress? loadProgress;
  final RecordSkillBand? recordBand;
  final bool preview;

  @override
  State<SkillProgressScreen> createState() => _SkillProgressScreenState();
}

class _SkillProgressScreenState extends State<SkillProgressScreen> {
  late SkillProgress? _progress = widget.initialProgress;

  @override
  void initState() {
    super.initState();
    if (_progress == null && widget.loadProgress != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _refresh();
      });
    }
  }

  Future<SkillProgress?> _refresh() async {
    try {
      final updated = await widget.loadProgress?.call();
      if (mounted && updated != null) setState(() => _progress = updated);
      return _progress;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not refresh skill progress.')),
        );
      }
      return _progress;
    }
  }

  Future<SkillProgress> _recordBand(ProgressSkill skill, double band) async {
    final updated = await widget.recordBand!(skill, band);
    if (mounted) setState(() => _progress = updated);
    return updated;
  }

  void _openSkill(ProgressSkill skill) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _SkillPyramidScreen(
          skill: skill,
          initialProgress: _progress,
          refresh: _refresh,
          recordBand: widget.recordBand == null ? null : _recordBand,
          preview: widget.preview,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = _progress;
    return Scaffold(
      appBar: AppBar(title: const Text('Skill Progress')),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          notificationPredicate: (notification) =>
              widget.loadProgress != null && notification.depth == 0,
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (widget.preview)
                Text('Sample progress', style: theme.textTheme.titleMedium),
              Text(
                progress == null
                    ? 'Progress unavailable'
                    : '${progress.completedLayers} of ${SkillProgress.totalLayers} milestones earned',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  const gap = 12.0;
                  final count = constraints.maxWidth >= 660 ? 3 : 2;
                  final width =
                      (constraints.maxWidth - gap * (count - 1)) / count;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final skill in ProgressSkill.values)
                        SizedBox(
                          width: width,
                          child: _SkillCard(
                            skill: skill,
                            progress: progress,
                            onTap: () => _openSkill(skill),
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
    );
  }
}

class _SkillCard extends StatelessWidget {
  const _SkillCard({
    required this.skill,
    required this.progress,
    required this.onTap,
  });

  final ProgressSkill skill;
  final SkillProgress? progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final layers = progress?.layersFor(skill) ?? 0;
    final assessment = progress?.assessments[skill];
    final band = assessment?.band;
    final status = switch (band) {
      final double value =>
        '${assessment!.recorded ? 'Recorded' : 'Practice'} band ${value.toStringAsFixed(1)}',
      null
          when skill != ProgressSkill.grammar &&
              skill != ProgressSkill.vocabulary &&
              layers == 0 =>
        'Assessment needed',
      _ => '$layers of ${SkillProgress.levelsPerSkill} layers',
    };
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(skill.label, style: theme.textTheme.titleMedium),
              SizedBox(
                height: 100,
                child: GlassPyramidPreview(
                  layers: layers,
                  glow: layers == SkillProgress.levelsPerSkill,
                ),
              ),
              Text(status, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkillPyramidScreen extends StatefulWidget {
  const _SkillPyramidScreen({
    required this.skill,
    required this.initialProgress,
    required this.refresh,
    required this.recordBand,
    required this.preview,
  });

  final ProgressSkill skill;
  final SkillProgress? initialProgress;
  final LoadSkillProgress refresh;
  final RecordSkillBand? recordBand;
  final bool preview;

  @override
  State<_SkillPyramidScreen> createState() => _SkillPyramidScreenState();
}

class _SkillPyramidScreenState extends State<_SkillPyramidScreen> {
  late SkillProgress? _progress = widget.initialProgress;
  late int _selectedLayer = _layers.clamp(0, SkillProgress.levelsPerSkill - 1);
  bool _saving = false;

  int get _layers => _progress?.layersFor(widget.skill) ?? 0;

  Future<void> _openPractice({bool useVocabulary = false}) async {
    final screen = switch (widget.skill) {
      ProgressSkill.listening ||
      ProgressSkill.reading => const MockExamSelectionScreen(),
      ProgressSkill.writing => const WritingScreen(initialTaskType: 'task2'),
      ProgressSkill.speaking => const SpeakingScreen(),
      ProgressSkill.grammar => const GrammarRoadmapScreen(),
      ProgressSkill.vocabulary when useVocabulary =>
        const SentenceBuilderScreen(startWithTarget: true),
      ProgressSkill.vocabulary => const VocabularyRoadmapScreen(),
    };
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
    if (!mounted) return;
    final progress = await widget.refresh();
    if (mounted) setState(() => _progress = progress);
  }

  Future<void> _recordBand() async {
    final form = GlobalKey<FormState>();
    double? assessedBand;
    final band = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Record a ${widget.skill.label.toLowerCase()} band'),
        content: Form(
          key: form,
          child: TextFormField(
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Assessed band',
              helperText: 'Use a result from a scored assessment.',
              helperMaxLines: 2,
            ),
            validator: (input) {
              final value = double.tryParse(input?.replaceAll(',', '.') ?? '');
              if (value == null ||
                  !value.isFinite ||
                  value < 1 ||
                  value > 9 ||
                  value * 2 != (value * 2).round()) {
                return 'Enter a whole or half band from 1 to 9.';
              }
              assessedBand = value;
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(context, assessedBand);
              }
            },
            child: const Text('Save band'),
          ),
        ],
      ),
    );
    if (!mounted || band == null) return;

    setState(() => _saving = true);
    try {
      final progress = await widget.recordBand!(widget.skill, band);
      if (mounted) setState(() => _progress = progress);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save the band. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _unlockRequirement() {
    final skill = widget.skill;
    if (skill == ProgressSkill.vocabulary) {
      final required =
          VocabularySkillProgress.learnedWordsPerLayer[_selectedLayer];
      final learned = _progress?.vocabulary.learnedWords ?? 0;
      return 'Learn $required distinct words to earn this layer. '
          'You have learned $learned.';
    }
    if (skill == ProgressSkill.grammar) {
      final level = SkillProgress.grammarLevels[_selectedLayer];
      final topics = _progress?.grammar[level];
      if (topics == null || topics.total == 0) {
        return 'Roadmap lessons for this level are unavailable.';
      }
      return '${topics.completed} of ${topics.total} $level topics complete. '
          'Finish this level and any earlier levels to earn this layer.';
    }
    if (skill.canRecordBand) {
      return _selectedLayer == 0
          ? 'Record an assessed ${skill.label.toLowerCase()} band to earn this layer.'
          : 'Record an assessed band of ${SkillProgress.bandThresholds[_selectedLayer - 1]} or higher.';
    }
    if (_selectedLayer == 0) {
      return 'Answer at least three questions correctly in a saved mock section.';
    }
    return 'Earn band ${SkillProgress.bandThresholds[_selectedLayer - 1]} or higher '
        'in a scored 40-question ${skill == ProgressSkill.reading ? 'Academic Reading' : 'Listening'} section.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final skill = widget.skill;
    final contexts = _progress?.vocabulary.correctContextAnswers;
    final words = _progress?.vocabulary.wordsUsedCorrectly;
    final milestone = skillMilestones[skill]![_selectedLayer];
    final selectedLabel = milestoneLabel(skill, _selectedLayer);
    final earned = _selectedLayer < _layers;
    return Scaffold(
      appBar: AppBar(title: Text('${skill.label} Progress')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Text(
              '$_layers of ${SkillProgress.levelsPerSkill} layers earned',
              style: theme.textTheme.titleMedium,
            ),
            if (skill == ProgressSkill.vocabulary) ...[
              const SizedBox(height: 8),
              const Text(
                'Understand words in context and use them naturally in your own sentences.',
              ),
              if (contexts != null && words != null)
                Text(
                  '$contexts correct context ${contexts == 1 ? 'answer' : 'answers'} · '
                  '$words ${words == 1 ? 'word' : 'words'} used correctly',
                ),
            ],
            _AnnotatedPyramid(
              layers: _layers,
              selectedLayer: _selectedLayer,
              label: selectedLabel,
              onLayerSelected: (layer) =>
                  setState(() => _selectedLayer = layer),
            ),
            Wrap(
              spacing: 8,
              children: [
                for (
                  var layer = 0;
                  layer < SkillProgress.levelsPerSkill;
                  layer++
                )
                  ChoiceChip(
                    label: Text(milestoneLabel(skill, layer)),
                    selected: layer == _selectedLayer,
                    avatar: Icon(
                      layer < _layers
                          ? Icons.check_circle_outline
                          : Icons.lock_outline,
                      size: 16,
                    ),
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _selectedLayer = layer),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              earned ? '$selectedLabel · Earned' : selectedLabel,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(milestone.goal, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 12),
            Text('Practice example', style: theme.textTheme.titleSmall),
            Text(milestone.exercise),
            if (!earned && !widget.preview) ...[
              const SizedBox(height: 12),
              Text('How to earn this layer', style: theme.textTheme.titleSmall),
              Text(_unlockRequirement()),
            ],
            if (!widget.preview) ...[
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: _saving ? null : _openPractice,
                child: Text(switch (skill) {
                  ProgressSkill.grammar => 'Open grammar roadmap',
                  ProgressSkill.vocabulary => 'Practise meanings in context',
                  _ => 'Open ${skill.label.toLowerCase()} practice',
                }),
              ),
              if (skill == ProgressSkill.vocabulary)
                OutlinedButton(
                  onPressed: () => _openPractice(useVocabulary: true),
                  child: const Text('Practise using words'),
                ),
              if (skill.canRecordBand && widget.recordBand != null)
                FilledButton(
                  onPressed: _saving ? null : _recordBand,
                  child: Text(
                    _saving ? 'Saving band…' : 'Record an assessed band',
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AnnotatedPyramid extends StatelessWidget {
  const _AnnotatedPyramid({
    required this.layers,
    required this.selectedLayer,
    required this.label,
    required this.onLayerSelected,
  });

  final int layers;
  final int selectedLayer;
  final String label;
  final ValueChanged<int> onLayerSelected;

  // Right-edge points of the six tiers in the rendered GLB, from base to tip.
  static const _anchors = [
    Offset(.9545, .6011),
    Offset(.8827, .5225),
    Offset(.8109, .4439),
    Offset(.7390, .3654),
    Offset(.6672, .2868),
    Offset(.5954, .2082),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      height: 218,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final imageWidth = constraints.maxWidth * .68;
          final imageSize = Size(imageWidth, constraints.maxHeight);
          final fittedSize = applyBoxFit(
            BoxFit.contain,
            const Size(800, 620),
            imageSize,
          ).destination;
          final imageRect = Alignment.center.inscribe(
            fittedSize,
            Offset.zero & imageSize,
          );
          Offset project(Offset point) => Offset(
            imageRect.left + point.dx * imageRect.width,
            imageRect.top + point.dy * imageRect.height,
          );
          final anchor = project(_anchors[selectedLayer]);
          return Stack(
            children: [
              SizedBox(
                width: imageWidth,
                height: constraints.maxHeight,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTapUp: (tap) {
                    final y = tap.localPosition.dy;
                    final nearest =
                        List.generate(_anchors.length, (index) => index).reduce(
                          (a, b) =>
                              (project(_anchors[a]).dy - y).abs() <
                                  (project(_anchors[b]).dy - y).abs()
                              ? a
                              : b,
                        );
                    onLayerSelected(nearest);
                  },
                  child: GlassPyramidPreview(
                    layers: layers,
                    glow: layers == SkillProgress.levelsPerSkill,
                    showLockedLayers: true,
                  ),
                ),
              ),
              Positioned(
                left: anchor.dx,
                top: anchor.dy - 1,
                width: imageWidth - anchor.dx + 4,
                height: 2,
                child: IgnorePointer(child: ColoredBox(color: colors.primary)),
              ),
              Positioned(
                left: anchor.dx - 3,
                top: anchor.dy - 3,
                child: IgnorePointer(
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.primary,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: imageWidth + 8,
                right: 0,
                top: anchor.dy - 10,
                child: ExcludeSemantics(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
