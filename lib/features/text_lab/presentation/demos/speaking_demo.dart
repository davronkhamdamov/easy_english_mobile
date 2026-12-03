import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../design_system/components/badge/ds_badge.dart';
import '../../../../design_system/components/button/ds_button.dart';
import '../../../../design_system/components/card/ds_card.dart';

mixin SpeakingDemo<T extends StatefulWidget> on State<T> {
  bool _isPlayingAudio = false;
  bool _isRecording = false;
  bool _hasRecorded = true;
  double _speakingMatchScore = 96.0;

  Widget buildSpeakingDemo(bool isDark) {
    return DSCard(
      variant: DSCardVariant.elevated,
      header: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(
                Icons.record_voice_over_rounded,
                size: 18,
                color: AppColors.warning,
              ),
              const SizedBox(width: 6),
              Text(
                'Phonetics & Stress Analyzer',
                style: AppTypography.label.copyWith(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const DSBadge(label: 'IPA ANALYSIS', variant: DSBadgeVariant.warning),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Word & Syllable display
          Center(
            child: Column(
              children: [
                const Text(
                  'ubiquitous',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '/juːˈbɪk.wɪ.təs/',
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'monospace',
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: Icon(
                        _isPlayingAudio
                            ? Icons.volume_up_rounded
                            : Icons.volume_down_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() => _isPlayingAudio = true);
                        Future.delayed(const Duration(milliseconds: 900), () {
                          if (mounted) setState(() => _isPlayingAudio = false);
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // Syllable breakdown pill
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceVariant
                        : AppColors.lightSurfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'u • BIQ • ui • tous  (Stress on 2nd syllable)',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Recording action area
          Row(
            children: [
              Expanded(
                child: DSButton(
                  text: _isRecording ? 'Listening...' : 'Record & Analyze',
                  variant: _isRecording
                      ? DSButtonVariant.danger
                      : DSButtonVariant.primary,
                  size: DSButtonSize.sm,
                  leftIcon: Icon(_isRecording ? Icons.mic : Icons.mic_none),
                  onPressed: () {
                    setState(() => _isRecording = !_isRecording);
                    if (_isRecording) {
                      Future.delayed(const Duration(seconds: 2), () {
                        if (mounted) {
                          setState(() {
                            _isRecording = false;
                            _hasRecorded = true;
                            _speakingMatchScore = 98.0;
                          });
                        }
                      });
                    }
                  },
                ),
              ),
              if (_hasRecorded) ...[
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.speed_rounded,
                        size: 16,
                        color: AppColors.success,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${_speakingMatchScore.toStringAsFixed(0)}% Match',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
