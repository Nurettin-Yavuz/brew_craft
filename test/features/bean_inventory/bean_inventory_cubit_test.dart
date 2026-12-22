import 'package:brew_craft/features/bean_inventory/cubit/bean_inventory_cubit.dart';
import 'package:brew_craft/features/bean_inventory/cubit/bean_inventory_state.dart';
import 'package:brew_craft/features/bean_inventory/data/bean_inventory_repository.dart';
import 'package:brew_craft/features/bean_inventory/models/coffee_bean_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('BeanInventoryCubit', () {
    late BeanInventoryRepository repository;
    late BeanInventoryCubit cubit;
    BeanInventoryCubit? activeCubit;

    Future<void> initWithMockPrefs([
      Map<String, Object> initialValues = const <String, Object>{},
    ]) async {
      SharedPreferences.setMockInitialValues(initialValues);
      final prefs = await SharedPreferences.getInstance();
      repository = BeanInventoryRepository(sharedPreferences: prefs);
      cubit = BeanInventoryCubit(repository: repository);
      activeCubit = cubit;
    }

    tearDown(() async {
      await activeCubit?.close();
      activeCubit = null;
    });

    CoffeeBeanModel createSampleBean({
      String id = 'custom_bean_1',
      String name = 'Kenya Nyeri AA',
      String roaster = 'Coffee Department',
      String origin = 'Kenya',
      RoastLevel roastLevel = RoastLevel.light,
      ProcessMethod processMethod = ProcessMethod.washed,
      DateTime? roastDate,
      double totalGrams = 250.0,
      double remainingGrams = 250.0,
      List<String> tastingNotes = const <String>['Frenk Üzümü', 'Greyfurt'],
    }) {
      return CoffeeBeanModel(
        id: id,
        name: name,
        roaster: roaster,
        origin: origin,
        roastLevel: roastLevel,
        processMethod: processMethod,
        roastDate: roastDate ?? DateTime.now().subtract(const Duration(days: 7)),
        totalGrams: totalGrams,
        remainingGrams: remainingGrams,
        tastingNotes: tastingNotes,
      );
    }

    test(
      'ilk açılışta 3 tohum çekirdek paketi yükler ve tazelik / düşük stok durumlarını doğru hesaplar',
      () async {
        await initWithMockPrefs();

        await cubit.loadBeans();

        expect(cubit.state.status, BeanInventoryStatus.loaded);
        expect(cubit.state.beans.length, 3);
        expect(cubit.state.visibleBeans.length, 3);
        expect(cubit.state.totalRemainingGrams, closeTo(687.0, 0.001));
        expect(cubit.state.lowStockCount, 1);

        final brazil = cubit.state.beans.firstWhere(
          (b) => b.id == 'seed_bean_brazil_cerrado',
        );
        expect(brazil.freshnessStatus, FreshnessStatus.resting);
        expect(brazil.isLowStock, isFalse);

        final ethiopia = cubit.state.beans.firstWhere(
          (b) => b.id == 'seed_bean_ethiopia_guji',
        );
        expect(ethiopia.freshnessStatus, FreshnessStatus.peak);
        expect(ethiopia.isLowStock, isFalse);

        final colombia = cubit.state.beans.firstWhere(
          (b) => b.id == 'seed_bean_colombia_el_paraiso',
        );
        expect(colombia.freshnessStatus, FreshnessStatus.peak);
        expect(colombia.isLowStock, isTrue);

        // Kalıcılık doğrulaması
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool(BeanInventoryRepository.seededStorageKey), isTrue);
        expect(
          prefs.getString(BeanInventoryRepository.beansStorageKey),
          isNotEmpty,
        );
      },
    );

    test('kavrum gününe göre mature ve stale tazelik durumlarını doğru belirler', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      final matureBean = createSampleBean(
        id: 'mature_bean',
        roastDate: today.subtract(const Duration(days: 45)),
      );
      final staleBean = createSampleBean(
        id: 'stale_bean',
        roastDate: today.subtract(const Duration(days: 75)),
      );

      expect(matureBean.freshnessStatus, FreshnessStatus.mature);
      expect(staleBean.freshnessStatus, FreshnessStatus.stale);
    });

    test('addBean, updateBean ve deleteBean CRUD akışları ile kalıcılığı korur', () async {
      await initWithMockPrefs();
      await cubit.loadBeans();

      final newBean = createSampleBean(
        id: '',
        roastDate: DateTime.now(),
      );
      await cubit.addBean(newBean);

      expect(cubit.state.beans.length, 4);
      final added = cubit.state.beans.firstWhere(
        (b) => b.name == 'Kenya Nyeri AA',
      );
      expect(added.id, isNotEmpty);

      // Güncelleme
      final updated = added.copyWith(
        name: 'Kenya Kirinyaga',
        remainingGrams: 120.0,
      );
      await cubit.updateBean(updated);

      expect(cubit.state.beans.length, 4);
      final foundUpdated = cubit.state.beans.firstWhere((b) => b.id == added.id);
      expect(foundUpdated.name, 'Kenya Kirinyaga');
      expect(foundUpdated.remainingGrams, 120.0);

      // Yeni cubit ile kalıcılık kontrolü
      final prefs = await SharedPreferences.getInstance();
      final reloadedCubit = BeanInventoryCubit(
        repository: BeanInventoryRepository(sharedPreferences: prefs),
      );
      await reloadedCubit.loadBeans();
      expect(reloadedCubit.state.beans.length, 4);
      expect(
        reloadedCubit.state.beans.any((b) => b.name == 'Kenya Kirinyaga'),
        isTrue,
      );

      // Silme
      await reloadedCubit.deleteBean(added.id);
      expect(reloadedCubit.state.beans.length, 3);
      expect(
        reloadedCubit.state.beans.any((b) => b.id == added.id),
        isFalse,
      );
      await reloadedCubit.close();
    });

    test('consumeGrams kalan gramajı düşer ve 0 altına inmesini engeller', () async {
      await initWithMockPrefs();
      await cubit.loadBeans();

      const targetId = 'seed_bean_colombia_el_paraiso';
      // Başlangıç: 42.0g
      await cubit.consumeGrams(targetId, 18.0);

      var colombia = cubit.state.beans.firstWhere((b) => b.id == targetId);
      expect(colombia.remainingGrams, closeTo(24.0, 0.001));
      expect(colombia.isDepleted, isFalse);

      // 0 veya negatif değer gönderildiğinde değişmemeli
      await cubit.consumeGrams(targetId, 0);
      await cubit.consumeGrams(targetId, -5);
      colombia = cubit.state.beans.firstWhere((b) => b.id == targetId);
      expect(colombia.remainingGrams, closeTo(24.0, 0.001));

      // Kalan gramajdan fazla tüketimde 0'a sabitlenmeli
      await cubit.consumeGrams(targetId, 100.0);
      colombia = cubit.state.beans.firstWhere((b) => b.id == targetId);
      expect(colombia.remainingGrams, 0.0);
      expect(colombia.isDepleted, isTrue);
      expect(colombia.isLowStock, isFalse);
    });

    test('toggleInStockFilter tükenen paketleri gizler ve tekrar açıldığında gösterir', () async {
      await initWithMockPrefs();
      await cubit.loadBeans();

      const targetId = 'seed_bean_colombia_el_paraiso';
      await cubit.consumeGrams(targetId, 50.0);

      expect(cubit.state.showOnlyInStock, isFalse);
      expect(cubit.state.visibleBeans.length, 3);

      cubit.toggleInStockFilter();
      expect(cubit.state.showOnlyInStock, isTrue);
      expect(cubit.state.visibleBeans.length, 2);
      expect(
        cubit.state.visibleBeans.any((b) => b.id == targetId),
        isFalse,
      );

      cubit.toggleInStockFilter();
      expect(cubit.state.showOnlyInStock, isFalse);
      expect(cubit.state.visibleBeans.length, 3);
    });

    test('bozuk JSON depolama verisinde error durumuna geçer', () async {
      await initWithMockPrefs(<String, Object>{
        BeanInventoryRepository.seededStorageKey: true,
        BeanInventoryRepository.beansStorageKey: 'bozuk-json-verisi',
      });

      await cubit.loadBeans();

      expect(cubit.state.status, BeanInventoryStatus.error);
      expect(cubit.state.errorMessage, isNotNull);
    });
  });
}
