import '../models/coffee_bean_model.dart';

/// Uygulama ilk acildiginda cekirdek kilerini dolduran ornek nitelikli kahve paketleri.
abstract final class BeanSeedData {
  /// Farkli tazelik ve stok durumlarini temsil eden 3 baslangic cekirdek paketi uretir.
  static List<CoffeeBeanModel> initialBeans({DateTime? referenceDate}) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return <CoffeeBeanModel>[
      CoffeeBeanModel(
        id: 'seed_bean_ethiopia_guji',
        name: 'Etiyopya Guji Hambela',
        roaster: 'Kronotrop Roastery',
        origin: 'Etiyopya',
        roastLevel: RoastLevel.light,
        processMethod: ProcessMethod.natural,
        roastDate: today.subtract(const Duration(days: 11)),
        totalGrams: 250.0,
        remainingGrams: 185.0,
        tastingNotes: const <String>['Çiçeksi', 'Narenciye', 'Kırmızı Meyve'],
      ),
      CoffeeBeanModel(
        id: 'seed_bean_colombia_el_paraiso',
        name: 'Kolombiya El Paraiso',
        roaster: 'Null Coffee Roasters',
        origin: 'Kolombiya',
        roastLevel: RoastLevel.medium,
        processMethod: ProcessMethod.anaerobic,
        roastDate: today.subtract(const Duration(days: 24)),
        totalGrams: 250.0,
        remainingGrams: 42.0,
        tastingNotes: const <String>['Tropikal', 'Karamel', 'Vanilya'],
      ),
      CoffeeBeanModel(
        id: 'seed_bean_brazil_cerrado',
        name: 'Brezilya Cerrado Mineiro',
        roaster: 'Petra Roasting Co.',
        origin: 'Brezilya',
        roastLevel: RoastLevel.medium,
        processMethod: ProcessMethod.honey,
        roastDate: today.subtract(const Duration(days: 2)),
        totalGrams: 500.0,
        remainingGrams: 460.0,
        tastingNotes: const <String>['Çikolata', 'Fındık', 'Bal'],
      ),
    ];
  }
}
