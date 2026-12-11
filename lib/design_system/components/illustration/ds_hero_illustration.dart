import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../../core/theme/app_colors.dart';

enum DSHeroIllustrationVariant {
  aiPractice('ai_practice'),
  progress('progress'),
  vocabulary('vocabulary'),
  grammarBreakdown('grammar_breakdown'),
  wordLookups('word_lookups'),
  youListen('you_listen');

  const DSHeroIllustrationVariant(this._fileName);

  final String _fileName;

  String get assetPath => 'assets/animations/welcome/$_fileName.json';
}

/// Locally bundled Lottie artwork for the welcome slides.
class DSHeroIllustration extends StatefulWidget {
  final double height;
  final Color lineColor;
  final Color? accentColor;
  final DSHeroIllustrationVariant variant;
  final bool active;

  const DSHeroIllustration({
    super.key,
    this.height = 290.0,
    this.lineColor = AppColors.pitchBlack,
    this.accentColor,
    this.variant = DSHeroIllustrationVariant.aiPractice,
    this.active = false,
  });

  @override
  State<DSHeroIllustration> createState() => _DSHeroIllustrationState();
}

class _DSHeroIllustrationState extends State<DSHeroIllustration>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this);
  bool _motionEnabled = false;
  bool _playbackEnabled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motionEnabled =
        !MediaQuery.disableAnimationsOf(context) && TickerMode.of(context);
    _updatePlayback();
  }

  @override
  void didUpdateWidget(covariant DSHeroIllustration oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.variant != widget.variant) _controller.duration = null;
    _updatePlayback();
  }

  void _updatePlayback() {
    final play =
        widget.active && _motionEnabled && _controller.duration != null;
    if (_playbackEnabled == play) return;
    _playbackEnabled = play;
    _controller.reset();
    if (play) _controller.repeat(count: 2);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accentColor = widget.accentColor ?? scheme.primary;
    final lineColor = scheme.brightness == Brightness.dark
        ? AppColors.pureWhite
        : widget.lineColor;

    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: RepaintBoundary(
        child: Lottie.asset(
          widget.variant.assetPath,
          controller: _controller,
          fit: BoxFit.contain,
          delegates: LottieDelegates(
            values: [
              ValueDelegate.color(const ['**', 'Outline'], value: lineColor),
              ValueDelegate.strokeColor(const [
                '**',
                'Outline',
              ], value: lineColor),
              ValueDelegate.color(const [
                '**',
                'Surface',
              ], value: scheme.surface),
              ValueDelegate.color(const ['**', 'Accent'], value: accentColor),
              ValueDelegate.strokeColor(const [
                '**',
                'Accent',
              ], value: accentColor),
            ],
          ),
          onLoaded: (composition) {
            _controller.duration = composition.duration;
            _updatePlayback();
          },
        ),
      ),
    );
  }
}
