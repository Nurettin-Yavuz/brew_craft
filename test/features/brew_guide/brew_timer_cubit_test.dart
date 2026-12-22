import 'package:brew_craft/features/brew_guide/cubit/brew_timer_cubit.dart';
import 'package:brew_craft/features/brew_guide/cubit/brew_timer_state.dart';
import 'package:brew_craft/features/brew_guide/data/brew_method_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BrewTimerCubit', () {
    late BrewTimerCubit cubit;

    setUp(() {
      cubit = BrewTimerCubit();
    });

    tearDown(() async {
      await cubit.close();
    });

    test('varsayılan yöntem (V60) ve başlangıç değerleri ile başlar', () {
      final defaultMethod = BrewMethodCatalog.defaultMethod;

      expect(cubit.state.selectedMethod, defaultMethod);
      expect(cubit.state.selectedMethod.id, 'v60');
      expect(cubit.state.coffeeGrams, defaultMethod.defaultCoffeeGrams);
      expect(cubit.state.ratio, defaultMethod.defaultRatio);
      expect(cubit.state.totalWaterMl, 240.0);
      expect(cubit.state.status, TimerStatus.idle);
      expect(cubit.state.elapsedSeconds, 0);
      expect(cubit.state.activeStepIndex, 0);
      expect(cubit.state.progress, 0.0);
    });

    test('setCoffeeGrams ve setRatio dinamik su miktarını hesaplar ve sınırlar', () {
      cubit.setCoffeeGrams(20);
      expect(cubit.state.coffeeGrams, 20);
      expect(cubit.state.totalWaterMl, 320.0);

      cubit.setRatio(15.0);
      expect(cubit.state.ratio, 15.0);
      expect(cubit.state.totalWaterMl, 300.0);

      // Sınır dışı değerler seçili yöntemin min/max aralığına sıkıştırılır.
      cubit.setCoffeeGrams(2);
      expect(cubit.state.coffeeGrams, cubit.state.selectedMethod.minCoffeeGrams);

      cubit.setCoffeeGrams(200);
      expect(cubit.state.coffeeGrams, cubit.state.selectedMethod.maxCoffeeGrams);

      cubit.setRatio(1.0);
      expect(cubit.state.ratio, cubit.state.selectedMethod.minRatio);

      cubit.setRatio(50.0);
      expect(cubit.state.ratio, cubit.state.selectedMethod.maxRatio);
    });

    test('selectMethod yeni yönteme geçer ve zamanlayıcıyı sıfırlar', () {
      final chemex = BrewMethodCatalog.findById('chemex');
      cubit.start();
      cubit.jumpToStep(2);

      cubit.selectMethod(chemex);

      expect(cubit.state.selectedMethod, chemex);
      expect(cubit.state.coffeeGrams, chemex.defaultCoffeeGrams);
      expect(cubit.state.ratio, chemex.defaultRatio);
      expect(cubit.state.totalWaterMl, 495.0);
      expect(cubit.state.status, TimerStatus.idle);
      expect(cubit.state.elapsedSeconds, 0);
      expect(cubit.state.activeStepIndex, 0);
    });

    test('start, pause, resume ve reset durum geçişlerini doğru yönetir', () {
      cubit.start();
      expect(cubit.state.status, TimerStatus.running);

      // Zaten çalışırken start tekrar çağrılırsa durum değişmez.
      cubit.start();
      expect(cubit.state.status, TimerStatus.running);

      cubit.pause();
      expect(cubit.state.status, TimerStatus.paused);

      cubit.resume();
      expect(cubit.state.status, TimerStatus.running);

      cubit.jumpToStep(1);
      expect(cubit.state.elapsedSeconds, greaterThan(0));

      cubit.reset();
      expect(cubit.state.status, TimerStatus.idle);
      expect(cubit.state.elapsedSeconds, 0);
      expect(cubit.state.activeStepIndex, 0);
    });

    test('pause sadece running durumunda, resume sadece paused durumunda etkilidir', () {
      // Idle iken pause ve resume etkisizdir.
      cubit.pause();
      expect(cubit.state.status, TimerStatus.idle);

      cubit.resume();
      expect(cubit.state.status, TimerStatus.idle);
    });

    test('jumpToStep ve nextStep adım geçişlerini ve tamamlanmayı yönetir', () {
      final steps = cubit.state.selectedMethod.steps;
      expect(steps.length, 4);

      cubit.jumpToStep(2);
      expect(cubit.state.activeStepIndex, 2);
      expect(
        cubit.state.elapsedSeconds,
        steps[0].durationSeconds + steps[1].durationSeconds,
      );

      // Sınır dışı indeks güvenli aralığa çekilir.
      cubit.jumpToStep(-5);
      expect(cubit.state.activeStepIndex, 0);
      expect(cubit.state.elapsedSeconds, 0);

      cubit.nextStep();
      expect(cubit.state.activeStepIndex, 1);

      cubit.nextStep();
      expect(cubit.state.activeStepIndex, 2);

      cubit.nextStep();
      expect(cubit.state.activeStepIndex, 3);

      // Son adımda nextStep demlemeyi tamamlar.
      cubit.nextStep();
      expect(cubit.state.status, TimerStatus.completed);
      expect(cubit.state.elapsedSeconds, cubit.state.totalDurationSeconds);
      expect(cubit.state.progress, 1.0);

      // Tamamlanmış durumda start yeniden sıfırdan başlatır.
      cubit.start();
      expect(cubit.state.status, TimerStatus.running);
      expect(cubit.state.elapsedSeconds, 0);
    });

    test('adım bazlı hedef su ve kalan süre hesaplamaları doğrudur', () {
      // V60 varsayılan: 15g * 16 = 240ml
      expect(cubit.state.targetWaterForStep(0), closeTo(240.0 * 0.18, 0.001));
      expect(cubit.state.cumulativeWaterForStep(0), closeTo(240.0 * 0.18, 0.001));
      expect(
        cubit.state.cumulativeWaterForStep(2),
        closeTo(240.0 * (0.18 + 0.42 + 0.40), 0.001),
      );
      expect(cubit.state.remainingStepSeconds, 40);
    });
  });
}
