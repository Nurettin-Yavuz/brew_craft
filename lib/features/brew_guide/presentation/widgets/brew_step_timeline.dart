import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../models/brew_step_model.dart';

/// Adım adım döküş zaman çizelgesi.
///
/// [activeStepIndex] null bırakıldığında tüm adımlar önizleme modunda nötr
/// gösterilir. Canlı demleme sırasında aktif adım Terracotta, tamamlanan adımlar
/// ise Sage onay işaretiyle vurgulanır.
class BrewStepTimeline extends StatelessWidget {
  const BrewStepTimeline({
    super.key,
    required this.steps,
    required this.totalWaterMl,
    this.activeStepIndex,
    this.isCompleted = false,
    this.onStepTap,
  });

  final List<BrewStepModel> steps;
  final double totalWaterMl;
  final int? activeStepIndex;
  final bool isCompleted;
  final ValueChanged<int>? onStepTap;

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) {
      return const SizedBox.shrink();
    }

    var cumulativeFraction = 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List<Widget>.generate(steps.length, (index) {
        final step = steps[index];
        final pourWaterMl = (totalWaterMl * step.waterFraction).round();
        cumulativeFraction = (cumulativeFraction + step.waterFraction).clamp(
          0.0,
          1.0,
        );
        final cumulativeWaterMl = (totalWaterMl * cumulativeFraction).round();

        final bool stepDone =
            isCompleted ||
            (activeStepIndex != null && index < activeStepIndex!);
        final bool stepActive =
            !isCompleted && activeStepIndex != null && index == activeStepIndex;
        final bool isLast = index == steps.length - 1;

        return _TimelineStepTile(
          index: index,
          step: step,
          pourWaterMl: pourWaterMl,
          cumulativeWaterMl: cumulativeWaterMl,
          isDone: stepDone,
          isActive: stepActive,
          isLast: isLast,
          onTap: onStepTap != null ? () => onStepTap!(index) : null,
        );
      }),
    );
  }
}

class _TimelineStepTile extends StatelessWidget {
  const _TimelineStepTile({
    required this.index,
    required this.step,
    required this.pourWaterMl,
    required this.cumulativeWaterMl,
    required this.isDone,
    required this.isActive,
    required this.isLast,
    this.onTap,
  });

  final int index;
  final BrewStepModel step;
  final int pourWaterMl;
  final int cumulativeWaterMl;
  final bool isDone;
  final bool isActive;
  final bool isLast;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color accentColor = isDone
        ? AppColors.sage
        : (isActive ? AppColors.terracotta : AppColors.border);

    final Widget content = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: isDone
                        ? AppColors.sageSoft
                        : (isActive
                              ? AppColors.terracotta
                              : AppColors.surfaceSecondary),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: accentColor,
                      width: isActive ? 1.5 : 1,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: isDone
                      ? const Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: AppColors.sage,
                        )
                      : Text(
                          '${index + 1}',
                          style: AppTypography.labelMedium.copyWith(
                            fontSize: 11,
                            letterSpacing: 0,
                            color: isActive
                                ? AppColors.surface
                                : AppColors.espresso,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: isDone
                          ? AppColors.sage.withValues(alpha: 0.45)
                          : AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: isLast ? 0 : 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.terracottaSoft.withValues(alpha: 0.32)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isActive
                      ? AppColors.terracotta
                      : (isDone
                            ? AppColors.sage.withValues(alpha: 0.4)
                            : AppColors.border),
                  width: isActive ? 1.2 : 0.8,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          step.title,
                          style: AppTypography.titleMedium.copyWith(
                            color: isDone
                                ? AppColors.roast
                                : AppColors.espresso,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.terracotta.withValues(alpha: 0.14)
                              : AppColors.surfaceSecondary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          formatDuration(step.durationSeconds),
                          style: AppTypography.labelMedium.copyWith(
                            letterSpacing: 0.2,
                            color: isActive
                                ? AppColors.terracotta
                                : AppColors.roast,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    step.instruction,
                    style: AppTypography.bodyMedium.copyWith(
                      color: isDone ? AppColors.muted : AppColors.roast,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      _WaterChip(
                        icon: Icons.water_drop_outlined,
                        text: pourWaterMl > 0
                            ? '+$pourWaterMl ml döküş'
                            : 'Döküş yok (bekleme)',
                        highlight: isActive && pourWaterMl > 0,
                      ),
                      _WaterChip(
                        icon: Icons.scale_outlined,
                        text: 'Toplam $cumulativeWaterMl ml',
                        highlight: false,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) {
      return content;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: content,
    );
  }
}

class _WaterChip extends StatelessWidget {
  const _WaterChip({
    required this.icon,
    required this.text,
    required this.highlight,
  });

  final IconData icon;
  final String text;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final color = highlight ? AppColors.terracotta : AppColors.muted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 12,
            fontWeight: highlight ? FontWeight.w600 : FontWeight.w500,
            color: highlight ? AppColors.terracotta : AppColors.roast,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
