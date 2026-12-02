import 'package:flutter/material.dart';
import '../card/ds_card.dart';

/// Neutral placeholders while test content is being fetched.
class TestLoadingSkeleton extends StatefulWidget {
  final bool compact;
  const TestLoadingSkeleton({super.key, this.compact = false});

  @override
  State<TestLoadingSkeleton> createState() => _TestLoadingSkeletonState();
}

class _TestLoadingSkeletonState extends State<TestLoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.5;
    } else {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _bar(double height, {double width = 1}) => FractionallySizedBox(
    widthFactor: width,
    alignment: Alignment.centerLeft,
    child: Container(
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading test',
      liveRegion: true,
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: Tween<double>(begin: 0.4, end: 1).animate(
            CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
          ),
          child: DSCard(
            interactive: false,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _bar(22, width: 0.55),
                const SizedBox(height: 18),
                _bar(widget.compact ? 46 : 100),
                const SizedBox(height: 16),
                _bar(14),
                const SizedBox(height: 10),
                _bar(14, width: 0.72),
                if (!widget.compact) ...[
                  const SizedBox(height: 24),
                  _bar(48),
                  const SizedBox(height: 12),
                  _bar(48),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
