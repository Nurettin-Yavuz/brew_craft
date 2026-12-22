import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../tasting_journal/presentation/screens/tasting_editor_screen.dart';
import '../../cubit/brew_timer_cubit.dart';
import '../../cubit/brew_timer_state.dart';
import '../../data/brew_method_catalog.dart';
import '../../models/brew_method_model.dart';
import '../widgets/brew_method_card.dart';
import '../widgets/brew_step_timeline.dart';
import '../widgets/ratio_calculator_card.dart';
import '../widgets/roast_water_tips_card.dart';
import 'brew_session_screen.dart';

/// Nitelikli kahve demleme yöntemlerini, oran hesaplayıcıyı ve tarif adımlarını
/// sunan ana demleme rehberi ekranı.
class BrewGuideScreen extends StatelessWidget {
  const BrewGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocBuilder<BrewTimerCubit, BrewTimerState>(
          buildWhen: (previous, current) =>
              previous.selectedMethod != current.selectedMethod ||
              previous.coffeeGrams != current.coffeeGrams ||
              previous.ratio != current.ratio,
          builder: (context, state) {
            final selectedMethod = state.selectedMethod;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NİTELİKLİ DEMLEME',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.terracotta,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Demleme Rehberi',
                    style: AppTypography.displayLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Yöntemini seç, kahve-su oranını ayarla ve adım adım eşlik eden zamanlayıcıyla demle.',
                    style: AppTypography.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'YÖNTEM SEÇİMİ',
                        style: AppTypography.labelMedium,
                      ),
                      Text(
                        '${BrewMethodCatalog.methods.length} tarif',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _MethodSelector(
                    methods: BrewMethodCatalog.methods,
                    selectedMethod: selectedMethod,
                    onSelect: (method) {
                      context.read<BrewTimerCubit>().selectMethod(method);
                    },
                  ),
                  const SizedBox(height: 20),
                  _SelectedMethodSummary(method: selectedMethod),
                  const SizedBox(height: 20),
                  const RatioCalculatorCard(),
                  const SizedBox(height: 20),
                  const RoastWaterTipsCard(),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'DÖKÜŞ ZAMAN ÇİZELGESİ',
                        style: AppTypography.labelMedium,
                      ),
                      Text(
                        '${selectedMethod.steps.length} adım • ${formatDuration(selectedMethod.totalDurationSeconds)}',
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 12,
                          color: AppColors.muted,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  BrewStepTimeline(
                    steps: selectedMethod.steps,
                    totalWaterMl: state.totalWaterMl,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        final cubit = context.read<BrewTimerCubit>();
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => BlocProvider<BrewTimerCubit>.value(
                              value: cubit,
                              child: BrewSessionScreen(
                                onLogTasting: (sessionContext, timerState) {
                                  Navigator.of(sessionContext).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => TastingEditorScreen(
                                        prefilledMethodId:
                                            timerState.selectedMethod.id,
                                        prefilledCoffeeGrams:
                                            timerState.coffeeGrams,
                                        prefilledWaterMl:
                                            timerState.totalWaterMl.round(),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.terracotta,
                        foregroundColor: AppColors.surface,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: AppTypography.titleMedium.copyWith(
                          color: AppColors.surface,
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 22),
                      label: const Text('Demlemeyi Başlat'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MethodSelector extends StatelessWidget {
  const _MethodSelector({
    required this.methods,
    required this.selectedMethod,
    required this.onSelect,
  });

  final List<BrewMethodModel> methods;
  final BrewMethodModel selectedMethod;
  final ValueChanged<BrewMethodModel> onSelect;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width < 560) {
          final cardWidth = (width * 0.78).clamp(240.0, 300.0);
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: List<Widget>.generate(methods.length, (index) {
                  final method = methods[index];
                  return Padding(
                    padding: EdgeInsets.only(
                      right: index == methods.length - 1 ? 0 : 12,
                    ),
                    child: SizedBox(
                      width: cardWidth,
                      child: BrewMethodCard(
                        method: method,
                        isSelected: method.id == selectedMethod.id,
                        onTap: () => onSelect(method),
                      ),
                    ),
                  );
                }),
              ),
            ),
          );
        }

        final columns = width >= 880 ? 3 : 2;
        const spacing = 12.0;
        final itemWidth = (width - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: methods.map((method) {
            return SizedBox(
              width: itemWidth,
              child: BrewMethodCard(
                method: method,
                isSelected: method.id == selectedMethod.id,
                onTap: () => onSelect(method),
              ),
            );
          }).toList(growable: false),
        );
      },
    );
  }
}

class _SelectedMethodSummary extends StatelessWidget {
  const _SelectedMethodSummary({required this.method});

  final BrewMethodModel method;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      backgroundColor: AppColors.surfaceSecondary,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            method.name,
            style: AppTypography.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            method.description,
            style: AppTypography.bodyMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _SpecChip(
                icon: Icons.thermostat_rounded,
                label: 'Su ${method.waterTempC}°C',
              ),
              _SpecChip(
                icon: Icons.grain_rounded,
                label: 'Öğütüm: ${method.grindSize}',
              ),
              _SpecChip(
                icon: Icons.timer_outlined,
                label: 'Süre ${formatDuration(method.totalDurationSeconds)}',
              ),
              _SpecChip(
                icon: Icons.signal_cellular_alt_rounded,
                label: 'Zorluk: ${method.difficulty}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpecChip extends StatelessWidget {
  const _SpecChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.terracotta),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppColors.espresso,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
