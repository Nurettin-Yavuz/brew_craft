import '../models/tasting_note_model.dart';

/// Uygulama ilk acildiginda tadim gunlugunu ve haftalik grafigi zenginlestiren
/// ornek Turkce tadim kayitlari.
abstract final class TastingSeedData {
  /// Bugunden geriye son 6 gun icine dagitilmis 4 nitelikli kahve tadim kaydi uretir.
  static List<TastingNoteModel> initialNotes({DateTime? referenceDate}) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 9, 30);

    return <TastingNoteModel>[
      TastingNoteModel(
        id: 'seed_ethiopia_yirgacheffe',
        beanName: 'Etiyopya Yirgacheffe Kochere',
        roaster: 'Kronotrop Roastery',
        origin: 'Etiyopya',
        methodId: 'v60',
        methodName: 'Hario V60',
        rating: 4.8,
        coffeeGrams: 15.0,
        waterMl: 240.0,
        brewDate: today,
        notes:
            'Yasemin çiçeği ve bergamot aromaları çok belirgin. Soğudukça beyaz '
            'şeftali tatlılığı öne çıkıyor, bitişi tertemiz.',
        flavorProfile: const FlavorProfile(
          acidity: 4.6,
          body: 3.1,
          sweetness: 4.5,
          aroma: 4.9,
          aftertaste: 4.4,
        ),
        isFavorite: true,
        flavorTags: const <String>['Çiçeksi', 'Narenciye', 'Bal'],
      ),
      TastingNoteModel(
        id: 'seed_colombia_huila',
        beanName: 'Kolombiya Huila Pink Bourbon',
        roaster: 'Null Coffee Roasters',
        origin: 'Kolombiya',
        methodId: 'chemex',
        methodName: 'Chemex',
        rating: 4.5,
        coffeeGrams: 30.0,
        waterMl: 495.0,
        brewDate: today.subtract(const Duration(days: 1, hours: 2)),
        notes:
            'Karamelize portakal kabuğu ve esmer şeker dengesi çok keyifli. '
            'Chemex filtresi fincanı ipeksi ve pürüzsüz hale getirdi.',
        flavorProfile: const FlavorProfile(
          acidity: 4.0,
          body: 3.6,
          sweetness: 4.7,
          aroma: 4.3,
          aftertaste: 4.2,
        ),
        flavorTags: const <String>['Narenciye', 'Karamel', 'Vanilya'],
      ),
      TastingNoteModel(
        id: 'seed_kenya_nyeri',
        beanName: 'Kenya Nyeri AA',
        roaster: 'Coffeenutz',
        origin: 'Kenya',
        methodId: 'aeropress',
        methodName: 'AeroPress',
        rating: 4.6,
        coffeeGrams: 14.0,
        waterMl: 210.0,
        brewDate: today.subtract(const Duration(days: 3, hours: 1)),
        notes:
            'Frenk üzümü ve kırmızı greyfurt asiditesi canlı ama keskin değil. '
            '90°C su sıcaklığı tatlılığı belirgin biçimde yumuşattı.',
        flavorProfile: const FlavorProfile(
          acidity: 4.8,
          body: 3.8,
          sweetness: 4.1,
          aroma: 4.5,
          aftertaste: 4.3,
        ),
        isFavorite: true,
        flavorTags: const <String>['Kırmızı Meyve', 'Narenciye', 'Tropikal'],
      ),
      TastingNoteModel(
        id: 'seed_brazil_santos',
        beanName: 'Brezilya Santos Mogiana',
        roaster: 'Petra Roasting Co.',
        origin: 'Brezilya',
        methodId: 'espresso',
        methodName: 'Espresso',
        rating: 4.3,
        coffeeGrams: 18.0,
        waterMl: 36.0,
        brewDate: today.subtract(const Duration(days: 5, hours: 3)),
        notes:
            'Kavrulmuş fındık, bitter çikolata ve yoğun krema. 29 saniyelik '
            'ekstraksiyonda tatlı ve uzun bir bitiş verdi.',
        flavorProfile: const FlavorProfile(
          acidity: 2.6,
          body: 4.8,
          sweetness: 4.2,
          aroma: 4.0,
          aftertaste: 4.4,
        ),
        flavorTags: const <String>['Çikolata', 'Fındık', 'Karamel'],
      ),
    ];
  }
}
