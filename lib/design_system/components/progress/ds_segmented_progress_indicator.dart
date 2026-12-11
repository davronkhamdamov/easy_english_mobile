import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/theme/app_animations.dart';
import '../../../core/theme/app_colors.dart';

/// A reusable segmented progress indicator component with optional auto-stepping timer.
class DSSegmentedProgressIndicator extends StatefulWidget {
  final int totalSegments;
  final int? activeSegments;
  final int initialActiveSegments;
  final bool autoStep;
  final Duration autoStepInterval;
  final ValueChanged<int>? onStepChanged;
  final Color? activeColor;
  final Color? inactiveColor;
  final bool showCompletedSegments;
  final double height;
  final double gap;
  final EdgeInsetsGeometry padding;

  const DSSegmentedProgressIndicator({
    super.key,
    this.totalSegments = 3,
    this.activeSegments,
    this.initialActiveSegments = 2,
    this.autoStep = true,
    this.autoStepInterval = const Duration(seconds: 3),
    this.onStepChanged,
    this.activeColor,
    this.inactiveColor,
    this.showCompletedSegments = true,
    this.height = 4.5,
    this.gap = 10.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
  });

  @override
  State<DSSegmentedProgressIndicator> createState() =>
      _DSSegmentedProgressIndicatorState();
}

class _DSSegmentedProgressIndicatorState
    extends State<DSSegmentedProgressIndicator> {
  Timer? _timer;
  late int _currentActiveCount;

  @override
  void initState() {
    super.initState();
    _currentActiveCount = widget.activeSegments ?? widget.initialActiveSegments;
    if (widget.autoStep && widget.activeSegments == null) {
      _startAutoStepTimer();
    }
  }

  @override
  void didUpdateWidget(covariant DSSegmentedProgressIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.activeSegments != null &&
        widget.activeSegments != oldWidget.activeSegments) {
      _currentActiveCount = widget.activeSegments!;
    }
    if (widget.autoStep != oldWidget.autoStep ||
        widget.autoStepInterval != oldWidget.autoStepInterval) {
      _timer?.cancel();
      if (widget.autoStep && widget.activeSegments == null) {
        _startAutoStepTimer();
      }
    }
  }

  void _startAutoStepTimer() {
    _timer = Timer.periodic(widget.autoStepInterval, (_) {
      if (!mounted) return;
      setState(() {
        _currentActiveCount = (_currentActiveCount % widget.totalSegments) + 1;
      });
      widget.onStepChanged?.call(_currentActiveCount);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final animationDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppAnimations.normal;
    final effectiveActiveColor = widget.activeColor ?? AppColors.accentGreen;
    final effectiveInactiveColor =
        widget.inactiveColor ??
        (isDark ? AppColors.darkBorder : AppColors.lightBorder);

    final effectiveCount = widget.activeSegments ?? _currentActiveCount;

    return Padding(
      padding: widget.padding,
      child: Row(
        children: List.generate(widget.totalSegments, (index) {
          final isCurrent = index + 1 == effectiveCount;
          final isActive =
              isCurrent ||
              (widget.showCompletedSegments && index < effectiveCount);
          final onTap = widget.onStepChanged == null && !widget.autoStep
              ? null
              : () {
                  setState(() => _currentActiveCount = index + 1);
                  widget.onStepChanged?.call(index + 1);
                };
          return Expanded(
            child: Semantics(
              label: 'Step ${index + 1} of ${widget.totalSegments}',
              selected: isCurrent,
              button: onTap != null,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: onTap == null ? widget.height : 48,
                  child: Align(
                    alignment: Alignment.center,
                    child: AnimatedContainer(
                      duration: animationDuration,
                      curve: Curves.easeInOut,
                      margin: EdgeInsets.symmetric(horizontal: widget.gap / 2),
                      width: double.infinity,
                      height: widget.height,
                      decoration: BoxDecoration(
                        color: isActive
                            ? effectiveActiveColor
                            : effectiveInactiveColor,
                        borderRadius: BorderRadius.circular(widget.height / 2),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
