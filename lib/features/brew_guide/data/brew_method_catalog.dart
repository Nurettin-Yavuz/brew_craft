import '../models/brew_method_model.dart';
import '../models/brew_step_model.dart';

/// BrewCraft uygulamasinin yerlesik nitelikli kahve demleme tarifleri katalogu.
abstract final class BrewMethodCatalog {
  /// Desteklenen 6 nitelikli kahve demleme yontemi.
  static const List<BrewMethodModel> methods = <BrewMethodModel>[
    BrewMethodModel(
      id: 'v60',
      name: 'Hario V60',
      tagline: 'Berrak gövde, parlak ve katmanlı aromalar',
      description:
          'Konik yapısı ve spiral oluklarıyla hızlı akış sağlayan V60, tek kökenli '
          'çekirdeklerin çiçeksi ve meyvemsi notalarını öne çıkarır.',
      grindSize: 'Orta-İnce',
      waterTempC: 93,
      difficulty: 'Orta',
      defaultCoffeeGrams: 15,
      minCoffeeGrams: 10,
      maxCoffeeGrams: 36,
      defaultRatio: 16.0,
      minRatio: 14.0,
      maxRatio: 18.0,
      steps: <BrewStepModel>[
        BrewStepModel(
          title: 'Ön Demleme (Bloom)',
          instruction:
              'Tüm kahveyi ıslatacak şekilde merkezden dışa dairesel döküş yapın ve '
              'gaz çıkışını (degassing) bekleyin.',
          durationSeconds: 40,
          waterFraction: 0.18,
        ),
        BrewStepModel(
          title: 'İlk Dairesel Döküş',
          instruction:
              'Yavaş ve sabit bir akışla spiral çizerek su seviyesini dengeli biçimde '
              'yükseltin.',
          durationSeconds: 45,
          waterFraction: 0.42,
        ),
        BrewStepModel(
          title: 'İkinci Döküş',
          instruction:
              'Kenarlara değmeden merkez odaklı kontrollü döküşle hedef su miktarına '
              'ulaşın.',
          durationSeconds: 40,
          waterFraction: 0.40,
        ),
        BrewStepModel(
          title: 'Süzülme (Drawdown)',
          instruction:
              'Dripper’ı hafifçe dairesel sallayın (Rao spin) ve kahve yatağı düz '
              'kalacak şekilde süzülmeyi tamamlayın.',
          durationSeconds: 45,
          waterFraction: 0.0,
        ),
      ],
    ),
    BrewMethodModel(
      id: 'chemex',
      name: 'Chemex',
      tagline: 'İpeksi doku ve çay benzeri tertemiz fincan',
      description:
          'Kalın kâğıt filtresi yağların büyük bölümünü tutarak son derece temiz, '
          'tatlı ve zarif bir içim profili sunar.',
      grindSize: 'Orta-Kalın',
      waterTempC: 94,
      difficulty: 'Orta',
      defaultCoffeeGrams: 30,
      minCoffeeGrams: 18,
      maxCoffeeGrams: 50,
      defaultRatio: 16.5,
      minRatio: 15.0,
      maxRatio: 18.0,
      steps: <BrewStepModel>[
        BrewStepModel(
          title: 'Ön Demleme (Bloom)',
          instruction:
              'Kuru kahve kalmayacak şekilde nazikçe ıslatın ve aromaların açılması '
              'için bekleyin.',
          durationSeconds: 45,
          waterFraction: 0.16,
        ),
        BrewStepModel(
          title: 'Ana Döküş',
          instruction:
              'Merkezden başlayarak genişleyen halkalarla sabit hızda su ekleyin.',
          durationSeconds: 70,
          waterFraction: 0.44,
        ),
        BrewStepModel(
          title: 'Tamamlama Döküşü',
          instruction:
              'Filtre duvarlarına su sıçratmadan hedef hacme ulaşana kadar döküşü '
              'sürdürün.',
          durationSeconds: 65,
          waterFraction: 0.40,
        ),
        BrewStepModel(
          title: 'Son Süzülme',
          instruction:
              'Suyun kalın filtreden tamamen süzülmesini bekleyin; ardından filtreyi '
              'çıkarıp karafı hafifçe çalkalayın.',
          durationSeconds: 60,
          waterFraction: 0.0,
        ),
      ],
    ),
    BrewMethodModel(
      id: 'aeropress',
      name: 'AeroPress',
      tagline: 'Dengeli, yoğun ve pratik basınçlı demleme',
      description:
          'Daldırma ve hafif hava basıncını birleştiren AeroPress, düşük acılıkla '
          'dolgun gövdeli ve tatlı bir fincan üretir.',
      grindSize: 'İnce-Orta',
      waterTempC: 90,
      difficulty: 'Kolay',
      defaultCoffeeGrams: 14,
      minCoffeeGrams: 10,
      maxCoffeeGrams: 22,
      defaultRatio: 15.0,
      minRatio: 11.0,
      maxRatio: 17.0,
      steps: <BrewStepModel>[
        BrewStepModel(
          title: 'Islatma ve Karıştırma',
          instruction:
              'İlk suyu ekleyin ve kahve topaklarını açmak için 3-4 kez nazikçe '
              'karıştırın.',
          durationSeconds: 20,
          waterFraction: 0.30,
        ),
        BrewStepModel(
          title: 'Kalan Suyu Ekleme',
          instruction:
              'Hedef su miktarının tamamını hazneye doldurun ve pistonu üstten '
              'yerleştirip vakum oluşturun.',
          durationSeconds: 25,
          waterFraction: 0.70,
        ),
        BrewStepModel(
          title: 'Demlenme (Steep)',
          instruction:
              'Çözünmenin dengelenmesi için sabit bekleyin; sürenin sonunda hafifçe '
              'dairesel sallayın.',
          durationSeconds: 45,
          waterFraction: 0.0,
        ),
        BrewStepModel(
          title: 'Yavaş Basım',
          instruction:
              'Sabit ve yumuşak bir baskıyla tıslama sesi duyana kadar pistonu aşağı '
              'indirin.',
          durationSeconds: 30,
          waterFraction: 0.0,
        ),
      ],
    ),
    BrewMethodModel(
      id: 'french_press',
      name: 'French Press',
      tagline: 'Dolgun gövde, zengin doğal kahve yağları',
      description:
          'Metal filtreli tam daldırma yöntemi sayesinde kahvenin doğal yağlarını '
          'korur; çikolata ve fındık notalarını belirginleştirir.',
      grindSize: 'Kalın',
      waterTempC: 94,
      difficulty: 'Kolay',
      defaultCoffeeGrams: 20,
      minCoffeeGrams: 12,
      maxCoffeeGrams: 48,
      defaultRatio: 15.0,
      minRatio: 12.0,
      maxRatio: 17.0,
      steps: <BrewStepModel>[
        BrewStepModel(
          title: 'Ön Islatma',
          instruction:
              'Kalın öğütülmüş kahveyi tamamen ıslatın ve kabuk oluşumunu başlatın.',
          durationSeconds: 30,
          waterFraction: 0.25,
        ),
        BrewStepModel(
          title: 'Suyu Tamamlama',
          instruction:
              'Kalan sıcak suyu tek seferde ekleyin ve kapağı pistonu indirmeden '
              'üzerine kapatın.',
          durationSeconds: 30,
          waterFraction: 0.75,
        ),
        BrewStepModel(
          title: 'Demlenme Süresi',
          instruction:
              'Karıştırmadan bekleyin; kahve parçacıklarının aromayı suya dengeli '
              'biçimde bırakmasını sağlayın.',
          durationSeconds: 150,
          waterFraction: 0.0,
        ),
        BrewStepModel(
          title: 'Kabuğu Kırma ve Süzme',
          instruction:
              'Yüzeydeki kabuğu kaşıkla hafifçe kırın, köpüğü alın ve pistonu yavaşça '
              'aşağı bastırıp servis edin.',
          durationSeconds: 30,
          waterFraction: 0.0,
        ),
      ],
    ),
    BrewMethodModel(
      id: 'espresso',
      name: 'Espresso',
      tagline: 'Yüksek basınçlı, kremalı ve yoğun konsantre',
      description:
          '9 bar basınç altında kısa sürede ekstrakte edilen espresso, kadifemsi '
          'kreması ve yüksek aromatik yoğunluğuyla sütlü içeceklerin de temelidir.',
      grindSize: 'Çok İnce',
      waterTempC: 93,
      difficulty: 'İleri',
      defaultCoffeeGrams: 18,
      minCoffeeGrams: 14,
      maxCoffeeGrams: 22,
      defaultRatio: 2.0,
      minRatio: 1.5,
      maxRatio: 3.0,
      steps: <BrewStepModel>[
        BrewStepModel(
          title: 'Ön Demleme (Pre-infusion)',
          instruction:
              'Düşük basınçla kahve yatağını eşit şekilde doyurun; ilk damlaların '
              'belirmesini izleyin.',
          durationSeconds: 7,
          waterFraction: 0.20,
        ),
        BrewStepModel(
          title: 'Ana Ekstraksiyon',
          instruction:
              '9 bar basınçta bal kıvamında, kesintisiz ve koyu fındık renginde akış '
              'sağlayın.',
          durationSeconds: 14,
          waterFraction: 0.55,
        ),
        BrewStepModel(
          title: 'Bitiş ve Kesme',
          instruction:
              'Akış rengi açılmaya başladığında hedef gramajda ekstraksiyonu durdurun '
              've hemen servis edin.',
          durationSeconds: 8,
          waterFraction: 0.25,
        ),
      ],
    ),
    BrewMethodModel(
      id: 'cold_brew',
      name: 'Cold Brew',
      tagline: 'Düşük asiditeli, karamelize ve ferah soğuk demleme',
      description:
          'Soğuk suyla uzun süreli ekstraksiyon sayesinde acı bileşenler yerine '
          'tatlı, çikolatalı ve pürüzsüz notalar fincana taşınır.',
      grindSize: 'Çok Kalın',
      waterTempC: 18,
      difficulty: 'Kolay',
      defaultCoffeeGrams: 50,
      minCoffeeGrams: 30,
      maxCoffeeGrams: 100,
      defaultRatio: 10.0,
      minRatio: 7.0,
      maxRatio: 14.0,
      steps: <BrewStepModel>[
        BrewStepModel(
          title: 'Soğuk Ön Islatma',
          instruction:
              'Çok kalın öğütülmüş kahveyi soğuk filtrelenmiş suyla ıslatıp nazikçe '
              'karıştırın.',
          durationSeconds: 45,
          waterFraction: 0.20,
        ),
        BrewStepModel(
          title: 'Hazneyi Doldurma',
          instruction:
              'Kalan soğuk suyu ekleyin, yüzeydeki kahveyi kaşıkla batırın ve kapağı '
              'hava almayacak şekilde kapatın.',
          durationSeconds: 45,
          waterFraction: 0.80,
        ),
        BrewStepModel(
          title: 'Soğuk Demlenme Başlangıcı',
          instruction:
              'Hazneyi buzdolabına alın. En iyi sonuç için toplam 12-16 saat soğuk '
              'ekstraksiyon önerilir.',
          durationSeconds: 180,
          waterFraction: 0.0,
        ),
        BrewStepModel(
          title: 'Çift Süzme Hazırlığı',
          instruction:
              'Demleme tamamlandığında önce metal, ardından kâğıt filtreden geçirerek '
              'buzla veya sütle servis edin.',
          durationSeconds: 60,
          waterFraction: 0.0,
        ),
      ],
    ),
  ];

  /// Varsayilan olarak secili gelen ilk demleme yontemi.
  static BrewMethodModel get defaultMethod => methods.first;

  /// Verilen [id] ile eslesen yontemi bulur; bulunamazsa varsayilana doner.
  static BrewMethodModel findById(String id) {
    for (final method in methods) {
      if (method.id == id) {
        return method;
      }
    }
    return defaultMethod;
  }
}
