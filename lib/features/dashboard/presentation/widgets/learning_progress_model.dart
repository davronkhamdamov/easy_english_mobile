import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../domain/entities/dashboard_stats.dart';

/// A lightweight, locally rendered isometric model of the learner's mastery.
/// Each tower grows logarithmically so early and long-term progress stay visible.
class LearningProgressModel extends StatelessWidget {
  final DashboardStats? stats;

  const LearningProgressModel({super.key, this.stats});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final grammar = stats?.learnedGrammarCount ?? 0;
    final words = stats?.learnedVocabularyCount ?? 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.primaryContainer, colors.surface],
        ),
        border: Border.all(color: colors.primary.withValues(alpha: .12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your learning world',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            stats == null
                ? 'Your progress will appear here'
                : grammar + words == 0
                ? 'Learn something new. Watch your world grow.'
                : 'Every topic and word builds your world.',
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
          ),
          Semantics(
            label: stats == null
                ? 'Learning progress unavailable'
                : 'Learning world: $grammar grammar topics and $words words mastered',
            image: true,
            child: SizedBox(
              height: 196,
              width: double.infinity,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) => CustomPaint(
                  painter: _LearningWorldPainter(
                    grammar: grammar,
                    words: words,
                    reveal: value,
                    primary: colors.primary,
                    secondary: colors.tertiary,
                    base: colors.surface,
                    dark: colors.brightness == Brightness.dark,
                  ),
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legend('Grammar', colors.primary, colors.onSurfaceVariant),
              const SizedBox(width: 24),
              _legend('Vocabulary', colors.tertiary, colors.onSurfaceVariant),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legend(String label, Color color, Color textColor) => Row(
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(label, style: TextStyle(color: textColor, fontSize: 12)),
    ],
  );
}

class _LearningWorldPainter extends CustomPainter {
  final int grammar, words;
  final double reveal;
  final Color primary, secondary, base;
  final bool dark;

  _LearningWorldPainter({
    required this.grammar,
    required this.words,
    required this.reveal,
    required this.primary,
    required this.secondary,
    required this.base,
    required this.dark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    final scale = math.min(size.width / 320, size.height / 196);
    canvas.translate(size.width / 2, size.height / 2 + 22 * scale);
    canvas.scale(scale);
    Offset project(double x, double y, double z) =>
        Offset((x - y) * .87, (x + y) * .42 - z);

    void face(List<Offset> points, Color color) {
      final path = Path()..addPolygon(points, true);
      canvas.drawPath(path, Paint()..color = color);
    }

    void block(
      double x,
      double y,
      double z,
      double w,
      double d,
      double h,
      Color color,
    ) {
      final a = project(x, y, z + h);
      final b = project(x + w, y, z + h);
      final c = project(x + w, y + d, z + h);
      final e = project(x, y + d, z + h);
      face([
        e,
        c,
        project(x + w, y + d, z),
        project(x, y + d, z),
      ], Color.lerp(color, Colors.black, .18)!);
      face([
        b,
        c,
        project(x + w, y + d, z),
        project(x + w, y, z),
      ], Color.lerp(color, Colors.black, .34)!);
      face([a, b, c, e], Color.lerp(color, Colors.white, .28)!);
    }

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 48), width: 250, height: 44),
      Paint()
        ..color = primary.withValues(alpha: .16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    block(
      -74,
      -60,
      -15,
      148,
      120,
      16,
      Color.lerp(base, primary, dark ? .32 : .16)!,
    );
    block(-70, -56, 1, 140, 112, 5, Color.lerp(base, primary, .28)!);

    double height(int count) => count <= 0
        ? 7
        : 12 + (math.log(count + 1) * 17).clamp(0, 90).toDouble() * reveal;
    final grammarHeight = height(grammar);
    final wordHeight = height(words);
    // Back tower first, preserving correct occlusion of the projected faces.
    block(-42, -30, 6, 36, 36, grammarHeight, primary);
    block(14, -12, 6, 36, 36, wordHeight, secondary);
    for (final tower in [
      (-42.0, -30.0, grammarHeight, primary),
      (14.0, -12.0, wordHeight, secondary),
    ]) {
      block(tower.$1 - 2, tower.$2 - 2, tower.$3 + 6, 40, 40, 5, tower.$4);
      for (double z = 20; z < tower.$3; z += 19) {
        block(
          tower.$1,
          tower.$2,
          z,
          36,
          36,
          2,
          Color.lerp(tower.$4, Colors.white, .3)!,
        );
      }
    }
    // Stepping stones lead into the growing learning world.
    for (var i = 0; i < 3; i++) {
      block(-34 + i * 22, 34, 6, 14, 12, 3, Color.lerp(base, primary, .12)!);
    }
    final pole = project(-48, 34, 9);
    canvas.drawLine(
      pole,
      pole.translate(0, -35),
      Paint()
        ..color = primary
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
    face([
      pole.translate(0, -35),
      pole.translate(20, -29),
      pole.translate(0, -22),
    ], secondary);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LearningWorldPainter oldDelegate) =>
      grammar != oldDelegate.grammar ||
      words != oldDelegate.words ||
      reveal != oldDelegate.reveal ||
      primary != oldDelegate.primary ||
      secondary != oldDelegate.secondary ||
      base != oldDelegate.base ||
      dark != oldDelegate.dark;
}
