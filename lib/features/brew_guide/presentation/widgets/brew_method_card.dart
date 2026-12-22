import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../models/brew_method_model.dart';

/// Seçilebilir nitelikli kahve demleme yöntemi kartı.
class BrewMethodCard extends StatelessWidget {
  const BrewMethodCard({
    super.key,
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  final BrewMethodModel method;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final difficultyColor = _difficultyColor(method.difficulty);

    return SurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      backgroundColor: isSelected
          ? AppColors.terracottaSoft.withValues(alpha: 0.35)
          : AppColors.surface,
      borderColor: isSelected ? AppColors.terracotta : AppColors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method.name,
                      style: AppTypography.titleLarge.copyWith(
                        color: isSelected
                            ? AppColors.espresso
                            : AppColors.espresso,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      method.tagline,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.roast,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _DifficultyBadge(
                label: method.difficulty,
                color: difficultyColor,
                isSelected: isSelected,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 1,
            color: isSelected
                ? AppColors.terracotta.withValues(alpha: 0.18)
                : AppColors.border.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              _MetaSpec(
                icon: Icons.thermostat_rounded,
                label: '${method.waterTempC}°C',
              ),
              _MetaSpec(
                icon: Icons.grain_rounded,
                label: method.grindSize,
              ),
              _MetaSpec(
                icon: Icons.timer_outlined,
                label: formatDuration(method.totalDurationSeconds),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Color _difficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Kolay':
        return AppColors.sage;
      case 'İleri':
        return AppColors.terracotta;
      default:
        return AppColors.amber;
    }
  }
}

class _DifficultyBadge extends StatelessWidget {
  const _DifficultyBadge({
    required this.label,
    required this.color,
    required this.isSelected,
  });

  final String label;
  final Color color;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.surface
            : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: color.withValues(alpha: isSelected ? 0.45 : 0.25),
          width: 0.7,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label.toUpperCase(),
            style: AppTypography.labelMedium.copyWith(
              fontSize: 10,
              letterSpacing: 0.8,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaSpec extends StatelessWidget {
  const _MetaSpec({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: AppColors.muted,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: AppColors.roast,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
