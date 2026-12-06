import 'package:flutter/material.dart';

import '../../domain/entities/skill_progress.dart';

class LearningProgressModel extends StatelessWidget {
  const LearningProgressModel({super.key, this.progress, this.onTap});

  final SkillProgress? progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final layers = progress?.overallLayers ?? 0;
    final radius = BorderRadius.circular(28);
    return Material(
      color: colors.surface,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.surfaceContainerHighest, colors.surface],
          ),
          border: Border.all(color: colors.outline.withValues(alpha: .45)),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Overall Progress',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                    if (onTap != null)
                      Icon(
                        Icons.chevron_right_rounded,
                        color: colors.onSurfaceVariant,
                      ),
                  ],
                ),
                Text(
                  progress == null
                      ? 'Progress unavailable'
                      : '${progress!.completedLayers} of ${SkillProgress.totalLayers} milestones earned',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 196,
                  child: GlassPyramidPreview(layers: layers, glow: layers == 6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GlassPyramidPreview extends StatelessWidget {
  const GlassPyramidPreview({
    super.key,
    this.layers = SkillProgress.levelsPerSkill,
    this.glow = false,
    this.showLockedLayers = false,
  });

  final int layers;
  final bool glow;
  final bool showLockedLayers;

  static const fullAsset = 'assets/models/glass_pyramid_preview.png';

  Widget _image(String asset) =>
      Image.asset(asset, excludeFromSemantics: true, fit: BoxFit.contain);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Glass pyramid',
      value: glow ? 'Complete' : null,
      image: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (glow)
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    Color(0x9980D9FF),
                    Color(0x3380D9FF),
                    Color(0x0080D9FF),
                  ],
                ),
              ),
            ),
          if (layers == 0 ||
              (showLockedLayers && layers < SkillProgress.levelsPerSkill))
            Opacity(opacity: layers == 0 ? .42 : .17, child: _image(fullAsset)),
          if (layers > 0)
            AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 350),
              child: SizedBox.expand(
                key: ValueKey(layers),
                child: _image(
                  layers == SkillProgress.levelsPerSkill
                      ? fullAsset
                      : 'assets/models/glass_pyramid_layers_$layers.png',
                ),
              ),
            ),
        ],
      ),
    );
  }
}
