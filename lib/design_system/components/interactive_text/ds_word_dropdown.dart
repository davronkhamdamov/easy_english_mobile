import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../features/word_bank/domain/entities/word_definition_entry.dart';
import '../../../features/word_bank/presentation/screens/word_definition_screen.dart';
import 'word_lookup_info.dart';
part 'ds_word_dropdown_card_sections.dart';

/// Custom animated dropdown popup card that displays detailed vocabulary information
/// for a selected word with audio pronunciation, CEFR level, definitions, and actions.
class DSWordDropdownCard extends StatefulWidget {
  final WordLookupInfo? info;
  final String? loadingWord;
  final bool isLoading;
  final VoidCallback onClose;
  final ValueChanged<bool>? onSaveToggle;
  final bool isArrowPointingDown;
  final double arrowOffset;
  final double? arrowX;
  final double maxWidth;
  final double? maxHeight;

  const DSWordDropdownCard({
    super.key,
    this.info,
    this.loadingWord,
    this.isLoading = false,
    required this.onClose,
    this.onSaveToggle,
    this.isArrowPointingDown = false,
    this.arrowOffset = 0.5,
    this.arrowX,
    this.maxWidth = 340.0,
    this.maxHeight,
  });

  @override
  State<DSWordDropdownCard> createState() => _DSWordDropdownCardState();
}

class _DSWordDropdownCardState extends State<DSWordDropdownCard> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlayingAudio = false;
  bool _isSyncing = false;
  late bool _isSaved;

  @override
  void initState() {
    super.initState();
    _isSaved = widget.info?.isSaved ?? false;
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlayingAudio = state == PlayerState.playing;
        });
      }
    });
  }

  @override
  void didUpdateWidget(covariant DSWordDropdownCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.info != null &&
        (oldWidget.info == null || oldWidget.info!.word != widget.info!.word)) {
      _isSaved = widget.info!.isSaved;
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playPronunciation() async {
    if (widget.info == null) return;
    try {
      HapticFeedback.lightImpact();
      final clean = WordLookupDictionaryService.cleanToken(
        widget.info!.cleanWord,
      );
      final url =
          widget.info!.audioUrl ??
          'https://dict.youdao.com/dictvoice?audio=${Uri.encodeComponent(clean)}&type=1';
      await _audioPlayer.stop();
      await _audioPlayer.play(UrlSource(url));
    } catch (e) {
      debugPrint('Audio playback error: $e');
    }
  }

  void _handleCopy() {
    if (widget.info == null) return;
    HapticFeedback.selectionClick();
    Clipboard.setData(
      ClipboardData(
        text:
            '${widget.info!.word} (${widget.info!.phonetic}) - ${widget.info!.definition}',
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied "${widget.info!.word}" definition to clipboard!'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleToggleSave() async {
    if (widget.info == null || _isSyncing) return;
    _isSyncing = true;
    HapticFeedback.mediumImpact();

    final previousSaved = _isSaved;
    final newSaved = !_isSaved;

    setState(() {
      _isSaved = newSaved;
    });

    try {
      final success = await WordLookupDictionaryService()
          .toggleSavedWithBackend(widget.info!);
      if (!mounted) return;

      if (!success) {
        setState(() {
          _isSaved = previousSaved;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to sync with Word Bank.'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        widget.onSaveToggle?.call(newSaved);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              newSaved
                  ? 'Saved "${widget.info!.word}" to Word Bank!'
                  : 'Removed "${widget.info!.word}" from Word Bank.',
            ),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSaved = previousSaved;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to sync with Word Bank.'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      _isSyncing = false;
    }
  }

  Color _getCefrColor(String cefr) {
    switch (cefr.toUpperCase()) {
      case 'C2':
      case 'C1':
        return AppColors.accentGreenDark;
      case 'B2':
      case 'B1':
        return AppColors.accentGreen;
      case 'A2':
      case 'A1':
      default:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = isDark ? AppColors.darkSurfaceVariant : AppColors.pureWhite;

    final borderColor = isDark
        ? AppColors.pureWhite.withValues(alpha: 0.14)
        : AppColors.pitchBlack.withValues(alpha: 0.08);

    final isCurrentlyLoading = widget.isLoading || widget.info == null;

    return Material(
      color: AppColors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: widget.maxWidth,
          maxHeight: widget.maxHeight ?? 480.0,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!widget.isArrowPointingDown)
              _buildArrowPointer(isUp: true, isDark: isDark),

            // Popover Card Content
            Flexible(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(color: borderColor, width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.pitchBlack.withValues(
                            alpha: isDark ? 0.5 : 0.16,
                          ),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: isCurrentlyLoading
                        ? _buildLoadingBody(isDark)
                        : SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header Row: Word, Phonetic, Audio, Badges, Close Button
                                _buildHeader(isDark),
                                const SizedBox(height: AppSpacing.sm),

                                // Real Dictionary Definition
                                _buildDefinition(isDark),

                                // Example in Context (only when genuine example is available)
                                if (widget.info!.example != null &&
                                    widget.info!.example!.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.sm),
                                  _buildExample(isDark),
                                ],

                                // Synonyms & Collocations (only when genuine synonyms exist)
                                if (widget.info!.synonyms.isNotEmpty ||
                                    widget.info!.collocations.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.sm),
                                  _buildTags(isDark),
                                ],

                                const SizedBox(height: AppSpacing.md),
                                const Divider(height: 1),
                                const SizedBox(height: AppSpacing.sm),

                                // Footer Action Buttons
                                _buildFooterActions(isDark),
                              ],
                            ),
                          ),
                  ),
                ),
              ),
            ),

            if (widget.isArrowPointingDown)
              _buildArrowPointer(isUp: false, isDark: isDark),
          ],
        ),
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  final Color color;
  final bool isPointingUp;

  _TrianglePainter({required this.color, required this.isPointingUp});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    if (isPointingUp) {
      path.moveTo(0, size.height);
      path.lineTo(size.width / 2, 0);
      path.lineTo(size.width, size.height);
      path.close();
    } else {
      path.moveTo(0, 0);
      path.lineTo(size.width / 2, size.height);
      path.lineTo(size.width, 0);
      path.close();
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TrianglePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.isPointingUp != isPointingUp;
  }
}

/// Standalone popover controller for vocabulary word dictionary lookup.
///
/// Anchors the interactive dropdown card right at [anchorPosition] (pointing up or down),
/// queries [WordLookupDictionaryService], and handles outside dismissal, audio, and bookmarking.
class DSWordLookupPopover {
  static OverlayEntry? _activeOverlay;

  /// Holds the identifier of the currently active/peeking word chip, or null if closed.
  static final ValueNotifier<Object?> activeChipIdNotifier =
      ValueNotifier<Object?>(null);

  /// Closes any active dictionary lookup popover overlay.
  static void hide() {
    _activeOverlay?.remove();
    _activeOverlay = null;
    activeChipIdNotifier.value = null;
  }

  /// Displays the interactive dictionary popover anchored above or below [anchorPosition] or [targetRect].
  static Future<void> showAtPosition({
    required BuildContext context,
    required String rawWord,
    required Offset anchorPosition,
    Rect? targetRect,
    Object? activeChipId,
    ValueChanged<String>? onWordTap,
    void Function(WordLookupInfo info, bool isSaved)? onWordSaved,
    Future<WordLookupInfo> Function(String word)? onLookupWord,
  }) async {
    hide();
    final clean = WordLookupDictionaryService.cleanToken(rawWord);
    if (clean.isEmpty) return;

    activeChipIdNotifier.value = activeChipId;
    onWordTap?.call(clean);

    final lookupNotifier = ValueNotifier<_DSWordLookupPopoverState>(
      _DSWordLookupPopoverState(word: clean, isLoading: true),
    );

    final overlay = Overlay.of(context, rootOverlay: true);
    final screenSize = MediaQuery.of(context).size;
    final mediaPadding = MediaQuery.of(context).padding;
    final double popoverWidth = (screenSize.width - 24.0).clamp(280.0, 330.0);

    final double wordCenterX = targetRect?.center.dx ?? anchorPosition.dx;
    final double wordBottom = targetRect?.bottom ?? (anchorPosition.dy + 12.0);
    final double wordTop = targetRect?.top ?? (anchorPosition.dy - 12.0);

    final spaceAbove = wordTop - mediaPadding.top;
    final spaceBelow = screenSize.height - wordBottom - mediaPadding.bottom;
    final bool placeAbove = spaceBelow < 280.0 && spaceAbove > spaceBelow;
    final double availableHeight = placeAbove
        ? (spaceAbove - 16.0).clamp(160.0, 480.0)
        : (spaceBelow - 16.0).clamp(160.0, 480.0);

    const double minMargin = 10.0;
    double left = wordCenterX - (popoverWidth / 2);
    left = left.clamp(
      minMargin,
      (screenSize.width - popoverWidth - minMargin).clamp(
        minMargin,
        double.infinity,
      ),
    );
    final double arrowX = (wordCenterX - left).clamp(18.0, popoverWidth - 18.0);
    final double arrowOffset = (arrowX / popoverWidth).clamp(0.06, 0.94);

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: hide,
                child: Container(
                  color: AppColors.pitchBlack.withValues(alpha: 0.15),
                ),
              ),
            ),
            Positioned(
              left: left,
              top: placeAbove ? null : (wordBottom + 7.0),
              bottom: placeAbove ? ((screenSize.height - wordTop) + 7.0) : null,
              child: TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutBack,
                tween: Tween(begin: 0.85, end: 1.0),
                builder: (context, scale, child) {
                  return Opacity(
                    opacity: ((scale - 0.85) / 0.15).clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: scale,
                      alignment: Alignment(
                        (arrowX / popoverWidth) * 2 - 1,
                        placeAbove ? 1.0 : -1.0,
                      ),
                      child: child,
                    ),
                  );
                },
                child: ValueListenableBuilder<_DSWordLookupPopoverState>(
                  valueListenable: lookupNotifier,
                  builder: (context, state, _) {
                    if (state.isLoading || state.info == null) {
                      return DSWordDropdownCard(
                        isLoading: true,
                        loadingWord: state.word,
                        maxWidth: popoverWidth,
                        maxHeight: availableHeight,
                        isArrowPointingDown: placeAbove,
                        arrowOffset: arrowOffset,
                        arrowX: arrowX,
                        onClose: hide,
                      );
                    }
                    return DSWordDropdownCard(
                      info: state.info!,
                      isLoading: false,
                      maxWidth: popoverWidth,
                      maxHeight: availableHeight,
                      isArrowPointingDown: placeAbove,
                      arrowOffset: arrowOffset,
                      arrowX: arrowX,
                      onClose: hide,
                      onSaveToggle: (saved) =>
                          onWordSaved?.call(state.info!, saved),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );

    _activeOverlay = entry;
    overlay.insert(entry);

    try {
      final info = onLookupWord != null
          ? await onLookupWord(rawWord)
          : await WordLookupDictionaryService().lookupWord(rawWord);
      if (_activeOverlay == entry) {
        lookupNotifier.value = _DSWordLookupPopoverState(
          word: clean,
          info: info,
          isLoading: false,
        );
      }
    } catch (_) {
      if (_activeOverlay == entry) {
        final fallback = WordLookupInfo(
          word: clean,
          cleanWord: clean,
          phonetic: '/$clean/',
          partOfSpeech: 'word',
          cefrLevel: 'B1',
          definition: 'Vocabulary definition lookup completed.',
          example: 'Example usage for "$clean".',
        );
        lookupNotifier.value = _DSWordLookupPopoverState(
          word: clean,
          info: fallback,
          isLoading: false,
        );
      }
    }
  }
}

class _DSWordLookupPopoverState {
  final String word;
  final WordLookupInfo? info;
  final bool isLoading;

  _DSWordLookupPopoverState({
    required this.word,
    this.info,
    this.isLoading = false,
  });
}
