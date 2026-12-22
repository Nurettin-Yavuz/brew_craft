import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

        final presets = _presetsForMethod(
          methodId: method.id,
          minGrams: method.minCoffeeGrams,
          maxGrams: method.maxCoffeeGrams,
        );

        const gramStep = 1.0;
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
              const SizedBox(height: 16),
              Text(
                'HIZLI PORSİYON',
                style: AppTypography.labelMedium,
              ),
              const SizedBox(height: 8),
              Row(
                children: List<Widget>.generate(presets.length, (index) {
                  final preset = presets[index];
                  final isSelected =
                      state.coffeeGrams.round() == preset.grams.round();

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: index == presets.length - 1 ? 0 : 8,
                      ),
                      child: _PortionPresetPill(
                        label: preset.label,
                        grams: preset.grams,
                        isSelected: isSelected,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          context.read<BrewTimerCubit>().setCoffeeGrams(
                            preset.grams,
                          );
                        },
                      ),
                    ),
                  );
                }),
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

  static List<_PortionPreset> _presetsForMethod({
    required String methodId,
    required double minGrams,
    required double maxGrams,
  }) {
    final raw = methodId == 'espresso'
        ? const <_PortionPreset>[
            _PortionPreset(label: 'Tek Shot', grams: 9),
            _PortionPreset(label: 'Çift Shot', grams: 18),
            _PortionPreset(label: 'Lungo', grams: 20),
          ]
        : const <_PortionPreset>[
            _PortionPreset(label: '1 Fincan', grams: 15),
            _PortionPreset(label: '2 Fincan', grams: 30),
            _PortionPreset(label: 'Karaf', grams: 45),
          ];

    return raw
        .map(
          (preset) => _PortionPreset(
            label: preset.label,
            grams: preset.grams.clamp(minGrams, maxGrams).roundToDouble(),
          ),
        )
        .toList(growable: false);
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

final class _PortionPreset {
  const _PortionPreset({
    required this.label,
    required this.grams,
  });

  final String label;
  final double grams;
}

class _PortionPresetPill extends StatelessWidget {
  const _PortionPresetPill({
    required this.label,
    required this.grams,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final double grams;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        splashColor: AppColors.terracotta.withValues(alpha: 0.10),
        highlightColor: AppColors.terracotta.withValues(alpha: 0.05),
        child: AnimatedContainer(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.terracottaSoft
                : AppColors.surfaceSecondary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? AppColors.terracotta.withValues(alpha: 0.65)
                  : AppColors.border,
              width: isSelected ? 1.0 : 0.7,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected
                      ? AppColors.terracotta
                      : AppColors.espresso,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${grams.round()} g',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelMedium.copyWith(
                  fontSize: 10.5,
                  letterSpacing: 0.4,
                  color: isSelected ? AppColors.terracotta : AppColors.muted,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
