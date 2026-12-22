import 'package:equatable/equatable.dart';

import '../models/brew_method_model.dart';
import '../models/brew_step_model.dart';

/// Demleme zamanlayicisinin calisma durumlari.
enum TimerStatus { idle, running, paused, completed }

/// Aktif demleme tarifini, oran ayarlarini ve zamanlayici ilerlemesini tutar.
final class BrewTimerState extends Equatable {
  const BrewTimerState({
    required this.selectedMethod,
    required this.coffeeGrams,
    required this.ratio,
    required this.status,
    required this.elapsedSeconds,
  });

  /// Verilen [method] icin varsayilan degerlerle baslangic durumu olusturur.
  factory BrewTimerState.initial(BrewMethodModel method) {
    return BrewTimerState(
      selectedMethod: method,
      coffeeGrams: method.defaultCoffeeGrams,
      ratio: method.defaultRatio,
      status: TimerStatus.idle,
      elapsedSeconds: 0,
    );
  }

  final BrewMethodModel selectedMethod;
  final double coffeeGrams;
  final double ratio;
  final TimerStatus status;
  final int elapsedSeconds;

  /// Secili kahve gramaji ve orana gore hesaplanan toplam su miktari (ml).
  double get totalWaterMl => coffeeGrams * ratio;

  /// Secili yontemin toplam demleme suresi (saniye).
  int get totalDurationSeconds => selectedMethod.totalDurationSeconds;

  /// Gecen sureye gore aktif adimin 0 tabanli indeksi.
  int get activeStepIndex {
    final steps = selectedMethod.steps;
    if (steps.isEmpty) {
      return 0;
    }

    var accumulated = 0;
    for (var i = 0; i < steps.length; i++) {
      accumulated += steps[i].durationSeconds;
      if (elapsedSeconds < accumulated) {
        return i;
      }
    }
    return steps.length - 1;
  }

  /// Su an icinde bulunulan demleme adimi.
  BrewStepModel get activeStep => selectedMethod.steps[activeStepIndex];

  /// Aktif adimin bitmesine kalan saniye.
  int get remainingStepSeconds {
    if (selectedMethod.steps.isEmpty) {
      return 0;
    }
    final stepEnd = stepEndSeconds(activeStepIndex);
    final remaining = stepEnd - elapsedSeconds;
    return remaining.clamp(0, activeStep.durationSeconds);
  }

  /// Toplam demleme ilerlemesi (0.0 - 1.0).
  double get progress {
    final total = totalDurationSeconds;
    if (total <= 0) {
      return 0.0;
    }
    return (elapsedSeconds / total).clamp(0.0, 1.0);
  }

  /// Verilen [index] adiminin baslangic saniyesi.
  int stepStartSeconds(int index) {
    final steps = selectedMethod.steps;
    if (steps.isEmpty) {
      return 0;
    }
    final safeIndex = index.clamp(0, steps.length - 1);
    var sum = 0;
    for (var i = 0; i < safeIndex; i++) {
      sum += steps[i].durationSeconds;
    }
    return sum;
  }

  /// Verilen [index] adiminin bitis saniyesi.
  int stepEndSeconds(int index) {
    final steps = selectedMethod.steps;
    if (steps.isEmpty) {
      return 0;
    }
    final safeIndex = index.clamp(0, steps.length - 1);
    return stepStartSeconds(safeIndex) + steps[safeIndex].durationSeconds;
  }

  /// Verilen [index] adiminda dokulmesi gereken ek su miktari (ml).
  double targetWaterForStep(int index) {
    final steps = selectedMethod.steps;
    if (steps.isEmpty) {
      return 0.0;
    }
    final safeIndex = index.clamp(0, steps.length - 1);
    return totalWaterMl * steps[safeIndex].waterFraction;
  }

  /// Verilen [index] adimi tamamlandiginda ulasilmasi gereken kumulatif su (ml).
  double cumulativeWaterForStep(int index) {
    final steps = selectedMethod.steps;
    if (steps.isEmpty) {
      return 0.0;
    }
    final safeIndex = index.clamp(0, steps.length - 1);
    var fractionSum = 0.0;
    for (var i = 0; i <= safeIndex; i++) {
      fractionSum += steps[i].waterFraction;
    }
    return totalWaterMl * fractionSum.clamp(0.0, 1.0);
  }

  BrewTimerState copyWith({
    BrewMethodModel? selectedMethod,
    double? coffeeGrams,
    double? ratio,
    TimerStatus? status,
    int? elapsedSeconds,
  }) {
    return BrewTimerState(
      selectedMethod: selectedMethod ?? this.selectedMethod,
      coffeeGrams: coffeeGrams ?? this.coffeeGrams,
      ratio: ratio ?? this.ratio,
      status: status ?? this.status,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
    );
  }

  @override
  List<Object?> get props => [
    selectedMethod,
    coffeeGrams,
    ratio,
    status,
    elapsedSeconds,
  ];
}
