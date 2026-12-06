import 'dart:math' as math;

import 'package:flutter/material.dart';

enum LearningProgressForm {
  towers('Towers'),
  pyramids('Pyramids'),
  terraces('Terraces');

  const LearningProgressForm(this.label);

  final String label;
}

/// A locally rendered isometric view of grammar and vocabulary mastery.
class LearningProgressScene extends StatelessWidget {
  final int? grammar;
  final int? words;
  final LearningProgressForm form;

  const LearningProgressScene({
    super.key,
    required this.grammar,
    required this.words,
    this.form = LearningProgressForm.towers,
  });

  // Logarithmic growth keeps early and long-term progress visible.
  double _height(int? count) => count == null || count <= 0
      ? 7
      : 12 + math.min(math.log(count + 1) * 17, 90);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: grammar == null || words == null
          ? 'Learning progress unavailable'
          : 'Learning world: $grammar grammar topics and $words words mastered',
      image: true,
      child: SizedBox(
        height: 196,
        width: double.infinity,
        child: TweenAnimationBuilder<Offset>(
          tween: Tween(
            begin: Offset(
              (grammar ?? 0) > 0 ? 12 : 7,
              (words ?? 0) > 0 ? 12 : 7,
            ),
            end: Offset(_height(grammar), _height(words)),
          ),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (context, heights, child) => CustomPaint(
            painter: _LearningWorldPainter(
              form: form,
              grammarHeight: heights.dx,
              wordHeight: heights.dy,
              primary: colors.primary,
              secondary: colors.tertiary,
              base: colors.surface,
              dark: colors.brightness == Brightness.dark,
            ),
          ),
        ),
      ),
    );
  }
}

class _LearningWorldPainter extends CustomPainter {
  final LearningProgressForm form;
  final double grammarHeight, wordHeight;
  final Color primary, secondary, base;
  final bool dark;

  _LearningWorldPainter({
    required this.form,
    required this.grammarHeight,
    required this.wordHeight,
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

    void pyramid(double x, double y, double height, Color color) {
      const halfSide = 28.0;
      final apex = project(x, y, 6 + height);
      final corner = project(x + halfSide, y + halfSide, 6);
      face([
        apex,
        project(x - halfSide, y + halfSide, 6),
        corner,
      ], Color.lerp(color, Colors.white, .35)!);
      face([
        apex,
        corner,
        project(x + halfSide, y - halfSide, 6),
      ], Color.lerp(color, Colors.black, .15)!);
    }

    void terraces(double x, double y, double height, Color color) {
      const levels = 4;
      final levelHeight = height / levels;
      for (var level = 0; level < levels; level++) {
        final side = 56.0 - 10 * level;
        block(
          x - side / 2,
          y - side / 2,
          6 + level * levelHeight,
          side,
          side,
          levelHeight,
          Color.lerp(color, Colors.white, .08 * level)!,
        );
      }
    }

    void towers() {
      // Back tower first, preserving correct occlusion of the projected faces.
      block(-42, -30, 6, 36, 36, grammarHeight, primary);
      block(14, -12, 6, 36, 36, wordHeight, secondary);
      for (final (x, y, height, color) in [
        (-42.0, -30.0, grammarHeight, primary),
        (14.0, -12.0, wordHeight, secondary),
      ]) {
        block(x - 2, y - 2, height + 6, 40, 40, 5, color);
        for (double z = 20; z < height; z += 19) {
          block(x, y, z, 36, 36, 2, Color.lerp(color, Colors.white, .3)!);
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

    switch (form) {
      case LearningProgressForm.towers:
        towers();
      case LearningProgressForm.pyramids:
        pyramid(-42, 14, grammarHeight, primary);
        pyramid(42, -7, wordHeight, secondary);
      case LearningProgressForm.terraces:
        terraces(-42, 14, grammarHeight, primary);
        terraces(42, -7, wordHeight, secondary);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LearningWorldPainter oldDelegate) =>
      form != oldDelegate.form ||
      grammarHeight != oldDelegate.grammarHeight ||
      wordHeight != oldDelegate.wordHeight ||
      primary != oldDelegate.primary ||
      secondary != oldDelegate.secondary ||
      base != oldDelegate.base ||
      dark != oldDelegate.dark;
}
