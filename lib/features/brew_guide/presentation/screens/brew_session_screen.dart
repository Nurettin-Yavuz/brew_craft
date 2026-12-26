import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/brew_ring_painter.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../cubit/brew_timer_cubit.dart';
import '../../cubit/brew_timer_state.dart';
import '../widgets/brew_step_timeline.dart';

/// Tam ekran odaklanmış canlı demleme oturumu ve zamanlayıcı ekranı.
class BrewSessionScreen extends StatelessWidget {
  const BrewSessionScreen({super.key, this.onLogTasting});

  /// Demleme tamamlandığında kullanıcıyı tadım günlüğü kaydına yönlendiren
  /// opsiyonel geri çağırım.
  final void Function(BuildContext context, BrewTimerState state)? onLogTasting;

  @override
  Widget build(BuildContext context) {
    return BlocListener<BrewTimerCubit, BrewTimerState>(
      listenWhen: (previous, current) =>
          previous.activeStepIndex != current.activeStepIndex ||
          (current.status == TimerStatus.completed &&
              previous.status != TimerStatus.completed),
      listener: (context, state) {
        if (state.status == TimerStatus.completed) {
          HapticFeedback.heavyImpact();
        } else {
          HapticFeedback.mediumImpact();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.espresso,
            ),
            tooltip: 'Geri',
          ),
          title: BlocBuilder<BrewTimerCubit, BrewTimerState>(
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.selectedMethod.name,
                    style: AppTypography.titleLarge,
                  ),
                  Text(
                    '${state.coffeeGrams.round()}g kahve • ${state.totalWaterMl.round()}ml su (${formatRatio(state.ratio)})',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 12,
                      color: AppColors.muted,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          actions: [
            if (onLogTasting != null)
              BlocBuilder<BrewTimerCubit, BrewTimerState>(
                buildWhen: (previous, current) =>
                    previous.status != current.status,
                builder: (context, state) {
                  if (state.status != TimerStatus.completed) {
                    return const SizedBox.shrink();
                  }
                  return IconButton(
                    onPressed: () => onLogTasting!(context, state),
                    icon: const Icon(
                      Icons.bookmark_add_rounded,
                      color: AppColors.terracotta,
                    ),
                    tooltip: 'Tadım Günlüğüne Kaydet',
                  );
                },
              ),
          ],
        ),
        body: SafeArea(
          child: BlocBuilder<BrewTimerCubit, BrewTimerState>(
            builder: (context, state) {
              final method = state.selectedMethod;
              final steps = method.steps;
              final totalSeconds = state.totalDurationSeconds;
              final isCompleted = state.status == TimerStatus.completed;
              final activeStep = state.activeStep;
              final targetStepWater = state
                  .targetWaterForStep(state.activeStepIndex)
                  .round();

              final stepFractions = totalSeconds > 0
                  ? steps
                        .map((s) => s.durationSeconds / totalSeconds)
                        .toList(growable: false)
                  : const <double>[];

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final ringSize = math
                            .min(256.0, constraints.maxWidth * 0.72)
                            .clamp(196.0, 256.0);

                        return Center(
                          child: BrewRingWidget(
                            size: ringSize,
                            progress: isCompleted ? 1.0 : state.progress,
                            stepFractions: stepFractions,
                            activeStepIndex: state.activeStepIndex,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    isCompleted
                                        ? 'TAMAMLANDI'
                                        : 'ADIM ${state.activeStepIndex + 1}/${steps.length}',
                                    style: AppTypography.labelMedium.copyWith(
                                      color: isCompleted
                                          ? AppColors.sage
                                          : AppColors.terracotta,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    formatDuration(
                                      isCompleted
                                          ? totalSeconds
                                          : state.elapsedSeconds,
                                    ),
                                    style: AppTypography.monoLarge.copyWith(
                                      fontSize: ringSize < 220 ? 36 : 44,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    isCompleted
                                        ? 'Toplam ${formatDuration(totalSeconds)}'
                                        : 'Kalan adım: ${formatDuration(state.remainingStepSeconds)}',
                                    style: AppTypography.bodyMedium.copyWith(
                                      fontSize: 12.5,
                                      color: AppColors.muted,
                                      fontFeatures: const <FontFeature>[
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  if (!isCompleted && targetStepWater > 0) ...[
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.terracottaSoft,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        '+$targetStepWater ml',
                                        style: AppTypography.labelMedium
                                            .copyWith(
                                              color: AppColors.terracotta,
                                              letterSpacing: 0.4,
                                              fontFeatures: const <FontFeature>[
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    if (isCompleted)
                      _CompletedBanner(
                        methodName: method.name,
                        totalWaterMl: state.totalWaterMl.round(),
                        onNewBrew: () => context.read<BrewTimerCubit>().reset(),
                        onLogTasting: onLogTasting != null
                            ? () => onLogTasting!(context, state)
                            : null,
                      )
                    else
                      _ActiveInstructionCard(
                        stepTitle: activeStep.title,
                        instruction: activeStep.instruction,
                        targetWaterMl: targetStepWater,
                        cumulativeWaterMl: state
                            .cumulativeWaterForStep(state.activeStepIndex)
                            .round(),
                      ),
                    const SizedBox(height: 18),
                    _SessionControls(state: state),
                    const SizedBox(height: 26),
                    Text('DEMLEME ADIMLARI', style: AppTypography.labelMedium),
                    const SizedBox(height: 12),
                    BrewStepTimeline(
                      steps: steps,
                      totalWaterMl: state.totalWaterMl,
                      activeStepIndex: state.activeStepIndex,
                      isCompleted: isCompleted,
                      onStepTap: (index) {
                        context.read<BrewTimerCubit>().jumpToStep(index);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ActiveInstructionCard extends StatelessWidget {
  const _ActiveInstructionCard({
    required this.stepTitle,
    required this.instruction,
    required this.targetWaterMl,
    required this.cumulativeWaterMl,
  });

  final String stepTitle;
  final String instruction;
  final int targetWaterMl;
  final int cumulativeWaterMl;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      backgroundColor: AppColors.surface,
      borderColor: AppColors.terracotta.withValues(alpha: 0.45),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.terracotta,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(stepTitle, style: AppTypography.titleLarge)),
            ],
          ),
          const SizedBox(height: 8),
          Text(instruction, style: AppTypography.bodyLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              Text(
                targetWaterMl > 0
                    ? 'Bu adımda: +$targetWaterMl ml'
                    : 'Bu adımda: Döküş yok',
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.terracotta,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              Text(
                'Hedef toplam: $cumulativeWaterMl ml',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.muted,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompletedBanner extends StatelessWidget {
  const _CompletedBanner({
    required this.methodName,
    required this.totalWaterMl,
    required this.onNewBrew,
    this.onLogTasting,
  });

  final String methodName;
  final int totalWaterMl;
  final VoidCallback onNewBrew;
  final VoidCallback? onLogTasting;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      backgroundColor: AppColors.sageSoft.withValues(alpha: 0.65),
      borderColor: AppColors.sage.withValues(alpha: 0.5),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: AppColors.sage,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 18,
                  color: AppColors.surface,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Demleme Tamamlandı',
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColors.espresso,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '$methodName ile $totalWaterMl ml kahven servise hazır. Afiyet olsun.',
            style: AppTypography.bodyLarge,
          ),
          const SizedBox(height: 14),
          if (onLogTasting != null) ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onLogTasting,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.terracotta,
                  foregroundColor: AppColors.surface,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.edit_note_rounded, size: 20),
                label: const Text('Tadım Günlüğüne Kaydet'),
              ),
            ),
            const SizedBox(height: 10),
          ],
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onNewBrew,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.sage,
                foregroundColor: AppColors.surface,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Yeni Demleme'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionControls extends StatelessWidget {
  const _SessionControls({required this.state});

  final BrewTimerState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BrewTimerCubit>();

    final Widget primaryButton;
    switch (state.status) {
      case TimerStatus.idle:
        primaryButton = FilledButton.icon(
          onPressed: cubit.start,
          style: _primaryStyle(),
          icon: const Icon(Icons.play_arrow_rounded, size: 22),
          label: const Text('Başlat'),
        );
      case TimerStatus.running:
        primaryButton = FilledButton.icon(
          onPressed: cubit.pause,
          style: _primaryStyle(),
          icon: const Icon(Icons.pause_rounded, size: 22),
          label: const Text('Duraklat'),
        );
      case TimerStatus.paused:
        primaryButton = FilledButton.icon(
          onPressed: cubit.resume,
          style: _primaryStyle(),
          icon: const Icon(Icons.play_arrow_rounded, size: 22),
          label: const Text('Devam Et'),
        );
      case TimerStatus.completed:
        primaryButton = FilledButton.icon(
          onPressed: cubit.start,
          style: _primaryStyle(),
          icon: const Icon(Icons.replay_rounded, size: 20),
          label: const Text('Tekrar Başlat'),
        );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 360;
        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              primaryButton,
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: cubit.reset,
                      style: _secondaryStyle(),
                      icon: const Icon(Icons.restart_alt_rounded, size: 18),
                      label: const Text('Sıfırla'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: state.status == TimerStatus.completed
                          ? null
                          : cubit.nextStep,
                      style: _secondaryStyle(),
                      icon: const Icon(Icons.skip_next_rounded, size: 18),
                      label: const Text('Sonraki'),
                    ),
                  ),
                ],
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            primaryButton,
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: cubit.reset,
                    style: _secondaryStyle(),
                    icon: const Icon(Icons.restart_alt_rounded, size: 18),
                    label: const Text('Sıfırla'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: state.status == TimerStatus.completed
                        ? null
                        : cubit.nextStep,
                    style: _secondaryStyle(),
                    icon: const Icon(Icons.skip_next_rounded, size: 18),
                    label: const Text('Sonraki Adım'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  ButtonStyle _primaryStyle() {
    return FilledButton.styleFrom(
      backgroundColor: AppColors.terracotta,
      foregroundColor: AppColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: AppTypography.titleMedium.copyWith(color: AppColors.surface),
    );
  }

  ButtonStyle _secondaryStyle() {
    return OutlinedButton.styleFrom(
      foregroundColor: AppColors.espresso,
      backgroundColor: AppColors.surface,
      side: const BorderSide(color: AppColors.border, width: 1),
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: AppTypography.bodyMedium.copyWith(
        fontWeight: FontWeight.w600,
        color: AppColors.espresso,
      ),
    );
  }
}
