import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/services/review_rating.dart';
import '../../domain/services/sm2_algorithm.dart';
import '../../domain/entities/flashcard_item.dart';

class FlashcardRatingButtons extends StatelessWidget {
  final ValueChanged<ReviewRating> onRatingSelected;
  final FlashcardItem? card;
  final bool enabled;

  const FlashcardRatingButtons({
    super.key,
    required this.onRatingSelected,
    this.card,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildButton(
            context,
            rating: ReviewRating.again,
            color: AppColors.danger,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildButton(
            context,
            rating: ReviewRating.hard,
            color: AppColors.warning,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildButton(
            context,
            rating: ReviewRating.good,
            color: AppColors.info,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildButton(
            context,
            rating: ReviewRating.easy,
            color: AppColors.success,
          ),
        ),
      ],
    );
  }

  Widget _buildButton(
    BuildContext context, {
    required ReviewRating rating,
    required Color color,
  }) {
    return ElevatedButton(
      onPressed: enabled ? () => onRatingSelected(rating) : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.1),
        foregroundColor: color,
        side: BorderSide(color: color.withValues(alpha: 0.5)),
        padding: const EdgeInsets.symmetric(vertical: 12),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            rating.label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 2),
          Text(
            '${SM2Algorithm.calculate(currentEF: card?.easinessFactor ?? 2.5, currentRepetition: card?.repetitionCount ?? 0, currentInterval: card?.intervalDays ?? 0, currentMastery: card?.masteryLevel ?? 0, rating: rating).intervalDays}d',
            style: TextStyle(fontSize: 10, color: color.withValues(alpha: 0.8)),
          ),
        ],
      ),
    );
  }
}
