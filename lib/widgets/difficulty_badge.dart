import 'package:flutter/material.dart';
import 'package:travel_tawau/config/app_theme.dart';

class DifficultyBadge extends StatelessWidget {
  final String difficulty;
  final bool isLarge;

  const DifficultyBadge({
    super.key,
    required this.difficulty,
    this.isLarge = false,
  });

  Color get _color {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return AppTheme.difficultyEasy;
      case 'medium':
        return AppTheme.difficultyMedium;
      case 'hard':
        return AppTheme.difficultyHard;
      default:
        return AppTheme.grey500;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLarge ? AppTheme.spacing16 : AppTheme.spacing12,
        vertical: isLarge ? AppTheme.spacing8 : AppTheme.spacing4,
      ),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        border: Border.all(color: _color, width: 1.5),
      ),
      child: Text(
        '${difficulty[0].toUpperCase()}${difficulty.substring(1)} Level',
        style: (isLarge ? AppTheme.bodyMedium : AppTheme.bodySmall).copyWith(
          color: _color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
