import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../cubit/brew_timer_cubit.dart';
import '../../cubit/brew_timer_state.dart';

/// Canlı kahve/su oran ve gramaj hesaplayıcı kartı.
class RatioCalculatorCard extends StatelessWidget {
  const RatioCalculatorCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BrewTimerCubit, BrewTimerState>(
      builder: (context, state) {
        final method = state.selectedMethod;
        final totalWater = state.totalWaterMl.round();
        final portionText = _formatPortion(
          methodId: method.id,
          totalWaterMl: state.totalWaterMl,
        );

        final gramStep = 1.0;
        final gramDivisions =
            ((method.maxCoffeeGrams - method.minCoffeeGrams) / gramStep)
                .round();

        final ratioStep = method.id == 'espresso' ? 0.1 : 0.5;
        final ratioDivisions =
            ((method.maxRatio - method.minRatio) / ratioStep).round();

        return SurfaceCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ORAN HESAPLAYICI',
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.terracotta,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Reçeteni ayarla',
                          style: AppTypography.titleLarge,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border, width: 0.7),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '$totalWater ml',
                          style: AppTypography.titleLarge.copyWith(
                            color: AppColors.terracotta,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          portionText,
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 11.5,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _SliderRow(
                label: 'KAHVE GRAMAJI',
                valueText: '${state.coffeeGrams.round()} g',
                value: state.coffeeGrams,
                min: method.minCoffeeGrams,
                max: method.maxCoffeeGrams,
                divisions: gramDivisions > 0 ? gramDivisions : null,
                onChanged: (value) {
                  context.read<BrewTimerCubit>().setCoffeeGrams(
                    value.roundToDouble(),
                  );
                },
              ),
              const SizedBox(height: 10),
              _SliderRow(
                label: 'KAHVE / SU ORANI',
                valueText: formatRatio(state.ratio),
                value: state.ratio,
                min: method.minRatio,
                max: method.maxRatio,
                divisions: ratioDivisions > 0 ? ratioDivisions : null,
                onChanged: (value) {
                  final snapped =
                      (value / ratioStep).round() * ratioStep;
                  context.read<BrewTimerCubit>().setRatio(snapped);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  static String _formatPortion({
    required String methodId,
    required double totalWaterMl,
  }) {
    if (methodId == 'espresso') {
      final shots = (totalWaterMl / 35).clamp(1, 4).round();
      return '~$shots shot espresso';
    }
    final cups = totalWaterMl / 220;
    if (cups < 1.0) {
      return '~1 küçük fincan';
    }
    final rounded = (cups * 2).round() / 2;
    final formatted = rounded == rounded.truncateToDouble()
        ? '${rounded.toInt()}'
        : rounded.toStringAsFixed(1);
    return '~$formatted fincan';
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTypography.labelMedium),
            Text(
              valueText,
              style: AppTypography.titleMedium.copyWith(
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.terracotta,
            inactiveTrackColor: AppColors.surfaceSecondary,
            thumbColor: AppColors.terracotta,
            overlayColor: AppColors.terracotta.withValues(alpha: 0.14),
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
