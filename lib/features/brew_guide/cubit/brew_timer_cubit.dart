import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/brew_method_catalog.dart';
import '../models/brew_method_model.dart';
import 'brew_timer_state.dart';

/// Demleme yontemi secimi, oran hesaplama ve adim adim zamanlayici yonetimi.
final class BrewTimerCubit extends Cubit<BrewTimerState> {
  BrewTimerCubit({BrewMethodModel? initialMethod})
    : super(
        BrewTimerState.initial(
          initialMethod ?? BrewMethodCatalog.defaultMethod,
        ),
      );

  Timer? _ticker;

  /// Yeni bir demleme yontemi secer ve zamanlayiciyi varsayilan degerlerle sifirlar.
  void selectMethod(BrewMethodModel method) {
    if (method.id == state.selectedMethod.id &&
        state.status == TimerStatus.idle &&
        state.elapsedSeconds == 0) {
      return;
    }
    _cancelTicker();
    emit(BrewTimerState.initial(method));
  }

  /// Kahve gramajini secili yontemin izin verdigi aralik icinde gunceller.
  void setCoffeeGrams(double grams) {
    final clamped = grams.clamp(
      state.selectedMethod.minCoffeeGrams,
      state.selectedMethod.maxCoffeeGrams,
    );
    emit(state.copyWith(coffeeGrams: clamped));
  }

  /// Kahve/su oranini secili yontemin izin verdigi aralik icinde gunceller.
  void setRatio(double ratio) {
    final clamped = ratio.clamp(
      state.selectedMethod.minRatio,
      state.selectedMethod.maxRatio,
    );
    emit(state.copyWith(ratio: clamped));
  }

  /// Zamanlayiciyi baslatir. Tamamlanmis durumdaysa sifirdan yeniden baslatir.
  void start() {
    if (state.status == TimerStatus.running) {
      return;
    }
    final startElapsed = state.status == TimerStatus.completed
        ? 0
        : state.elapsedSeconds;
    emit(
      state.copyWith(
        status: TimerStatus.running,
        elapsedSeconds: startElapsed,
      ),
    );
    _startTicker();
  }

  /// Calisan zamanlayiciyi duraklatir.
  void pause() {
    _cancelTicker();
    if (state.status != TimerStatus.running) {
      return;
    }
    emit(state.copyWith(status: TimerStatus.paused));
  }

  /// Duraklatilmis zamanlayiciyi kaldigi yerden devam ettirir.
  void resume() {
    if (state.status != TimerStatus.paused) {
      return;
    }
    emit(state.copyWith(status: TimerStatus.running));
    _startTicker();
  }

  /// Zamanlayiciyi basa alir ve bosta durumuna dondurur.
  void reset() {
    _cancelTicker();
    emit(state.copyWith(status: TimerStatus.idle, elapsedSeconds: 0));
  }

  /// Belirtilen adimin baslangic saniyesine atlar.
  void jumpToStep(int index) {
    final steps = state.selectedMethod.steps;
    if (steps.isEmpty) {
      return;
    }
    final safeIndex = index.clamp(0, steps.length - 1);
    final targetElapsed = state.stepStartSeconds(safeIndex);
    final nextStatus = state.status == TimerStatus.completed
        ? TimerStatus.paused
        : state.status;
    emit(state.copyWith(elapsedSeconds: targetElapsed, status: nextStatus));
  }

  /// Bir sonraki adima gecer; son adimdaysa demlemeyi tamamlandi olarak isaretler.
  void nextStep() {
    final steps = state.selectedMethod.steps;
    if (steps.isEmpty) {
      return;
    }
    final nextIndex = state.activeStepIndex + 1;
    if (nextIndex < steps.length) {
      jumpToStep(nextIndex);
      return;
    }
    _cancelTicker();
    emit(
      state.copyWith(
        elapsedSeconds: state.totalDurationSeconds,
        status: TimerStatus.completed,
      ),
    );
  }

  void _startTicker() {
    _cancelTicker();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final total = state.totalDurationSeconds;
      final nextElapsed = state.elapsedSeconds + 1;
      if (nextElapsed >= total) {
        _cancelTicker();
        emit(
          state.copyWith(elapsedSeconds: total, status: TimerStatus.completed),
        );
      } else {
        emit(state.copyWith(elapsedSeconds: nextElapsed));
      }
    });
  }

  void _cancelTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  Future<void> close() {
    _cancelTicker();
    return super.close();
  }
}
