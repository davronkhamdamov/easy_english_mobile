import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../design_system/components/badge/ds_badge.dart';
import '../../../../design_system/components/card/ds_card.dart';
import '../../../../design_system/components/interactive_text/ds_interactive_text.dart';
import '../../../../design_system/components/interactive_text/word_lookup_info.dart';

mixin ListeningDemo<T extends StatefulWidget> on State<T> {
  bool _isPlayingVideoSnippet = false;
  double _playbackSpeed = 1.0;

  Widget buildListeningDemo(
    bool isDark, {
    required ValueChanged<String> onWordTap,
    required void Function(WordLookupInfo, bool) onWordSaved,
  }) {
    return DSCard(
      variant: DSCardVariant.elevated,
      header: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(
                Icons.ondemand_video_rounded,
                size: 18,
                color: AppColors.secondary,
              ),
              const SizedBox(width: 6),
              Text(
                'Synchronized Transcript Player',
                style: AppTypography.label.copyWith(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const DSBadge(label: 'YOU-LISTEN', variant: DSBadgeVariant.neutral),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Mock Video Frame
          Container(
            width: double.infinity,
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.pitchBlack.withValues(alpha: 0.87),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  iconSize: 42,
                  icon: Icon(
                    _isPlayingVideoSnippet
                        ? Icons.pause_circle_filled_rounded
                        : Icons.play_circle_fill_rounded,
                    color: AppColors.pureWhite,
                  ),
                  onPressed: () {
                    setState(
                      () => _isPlayingVideoSnippet = !_isPlayingVideoSnippet,
                    );
                  },
                ),
                Positioned(
                  bottom: 8,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.pitchBlack.withValues(alpha: 0.54),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      '01:24 / 04:50',
                      style: TextStyle(
                        color: AppColors.pureWhite,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  right: 12,
                  child: PopupMenuButton<double>(
                    initialValue: _playbackSpeed,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.pitchBlack.withValues(alpha: 0.54),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${_playbackSpeed}x',
                        style: const TextStyle(
                          color: AppColors.pureWhite,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    itemBuilder: (ctx) => [
                      const PopupMenuItem(value: 0.75, child: Text('0.75x')),
                      const PopupMenuItem(
                        value: 1.0,
                        child: Text('1.0x (Normal)'),
                      ),
                      const PopupMenuItem(value: 1.25, child: Text('1.25x')),
                      const PopupMenuItem(value: 1.5, child: Text('1.5x')),
                    ],
                    onSelected: (spd) => setState(() => _playbackSpeed = spd),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Interactive Transcript with DSInteractiveText
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceVariant
                  : AppColors.lightSurfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.subtitles_rounded,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Live Interactive Subtitle (Tap words below):',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.darkTextMuted
                            : AppColors.lightTextMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                DSInteractiveText(
                  'The cognitive architecture of memory demonstrates how episodic experiences are consolidated into long-term recall.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                  onWordTap: onWordTap,
                  onWordSaved: onWordSaved,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
