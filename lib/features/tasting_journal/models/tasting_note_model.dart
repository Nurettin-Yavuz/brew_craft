import 'package:equatable/equatable.dart';

/// Kahvenin 5 temel duyusal boyutunu (1.0 - 5.0) temsil eder.
final class FlavorProfile extends Equatable {
  const FlavorProfile({
    required this.acidity,
    required this.body,
    required this.sweetness,
    required this.aroma,
    required this.aftertaste,
  });

  /// Varsayilan dengeli lezzet profili.
  const FlavorProfile.balanced()
    : acidity = 3.0,
      body = 3.0,
      sweetness = 3.0,
      aroma = 3.0,
      aftertaste = 3.0;

  /// JSON haritasindan [FlavorProfile] uretir; eksik alanlar guvenli varsayilana doner.
  factory FlavorProfile.fromJson(Map<String, dynamic> json) {
    return FlavorProfile(
      acidity: _parseScore(json['acidity']),
      body: _parseScore(json['body']),
      sweetness: _parseScore(json['sweetness']),
      aroma: _parseScore(json['aroma']),
      aftertaste: _parseScore(json['aftertaste']),
    );
  }

  final double acidity;
  final double body;
  final double sweetness;
  final double aroma;
  final double aftertaste;

  static double _parseScore(Object? value) {
    if (value is num) {
      return value.toDouble().clamp(1.0, 5.0);
    }
    return 3.0;
  }

  /// Radar grafigi ve etiketli gosterimler icin Turkce anahtarli harita dondurur.
  Map<String, double> toMap() => <String, double>{
    'Asidite': acidity,
    'Gövde': body,
    'Tatlılık': sweetness,
    'Aroma': aroma,
    'Bitiş': aftertaste,
  };

  /// Kalici depolama icin JSON haritasina donusturur.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'acidity': acidity,
    'body': body,
    'sweetness': sweetness,
    'aroma': aroma,
    'aftertaste': aftertaste,
  };

  FlavorProfile copyWith({
    double? acidity,
    double? body,
    double? sweetness,
    double? aroma,
    double? aftertaste,
  }) {
    return FlavorProfile(
      acidity: acidity ?? this.acidity,
      body: body ?? this.body,
      sweetness: sweetness ?? this.sweetness,
      aroma: aroma ?? this.aroma,
      aftertaste: aftertaste ?? this.aftertaste,
    );
  }

  @override
  List<Object?> get props => [acidity, body, sweetness, aroma, aftertaste];
}

/// Kullanicinin kaydettigi tek bir nitelikli kahve tadim notunu temsil eder.
final class TastingNoteModel extends Equatable {
  const TastingNoteModel({
    required this.id,
    required this.beanName,
    required this.roaster,
    required this.origin,
    required this.methodId,
    required this.methodName,
    required this.rating,
    required this.coffeeGrams,
    required this.waterMl,
    required this.brewDate,
    required this.notes,
    required this.flavorProfile,
    this.isFavorite = false,
    this.flavorTags = const <String>[],
    this.beanId,
  });

  /// Tadim kayitlarinda secilebilecek hazir Turkce aroma/lezzet etiketleri.
  static const List<String> availableFlavorTags = <String>[
    'Çiçeksi',
    'Narenciye',
    'Kırmızı Meyve',
    'Çikolata',
    'Karamel',
    'Fındık',
    'Bal',
    'Vanilya',
    'Baharatlı',
    'Tropikal',
  ];

  /// JSON haritasindan [TastingNoteModel] uretir.
  factory TastingNoteModel.fromJson(Map<String, dynamic> json) {
    final rawProfile = json['flavorProfile'];
    final flavorProfile = rawProfile is Map<String, dynamic>
        ? FlavorProfile.fromJson(rawProfile)
        : rawProfile is Map
        ? FlavorProfile.fromJson(Map<String, dynamic>.from(rawProfile))
        : const FlavorProfile.balanced();

    final rawDate = json['brewDate'];
    final parsedDate = rawDate is String
        ? (DateTime.tryParse(rawDate) ?? DateTime.now())
        : DateTime.now();

    final rawFavorite = json['isFavorite'];
    final isFavorite = rawFavorite is bool ? rawFavorite : false;

    final rawFlavorTags = json['flavorTags'];
    final flavorTags = rawFlavorTags is List
        ? List<String>.unmodifiable(rawFlavorTags.whereType<String>())
        : const <String>[];

    final rawBeanId = json['beanId'];
    final beanId = rawBeanId is String && rawBeanId.trim().isNotEmpty
        ? rawBeanId
        : null;

    return TastingNoteModel(
      id: (json['id'] as String?) ?? '',
      beanName: (json['beanName'] as String?) ?? '',
      roaster: (json['roaster'] as String?) ?? '',
      origin: (json['origin'] as String?) ?? '',
      methodId: (json['methodId'] as String?) ?? 'v60',
      methodName: (json['methodName'] as String?) ?? 'Hario V60',
      rating: ((json['rating'] as num?)?.toDouble() ?? 4.0).clamp(1.0, 5.0),
      coffeeGrams: (json['coffeeGrams'] as num?)?.toDouble() ?? 15.0,
      waterMl: (json['waterMl'] as num?)?.toDouble() ?? 240.0,
      brewDate: parsedDate,
      notes: (json['notes'] as String?) ?? '',
      flavorProfile: flavorProfile,
      isFavorite: isFavorite,
      flavorTags: flavorTags,
      beanId: beanId,
    );
  }

  final String id;
  final String beanName;
  final String roaster;
  final String origin;
  final String methodId;
  final String methodName;
  final double rating;
  final double coffeeGrams;
  final double waterMl;
  final DateTime brewDate;
  final String notes;
  final FlavorProfile flavorProfile;
  final bool isFavorite;
  final List<String> flavorTags;
  final String? beanId;

  /// Kalici depolama icin JSON haritasina donusturur.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'beanName': beanName,
    'roaster': roaster,
    'origin': origin,
    'methodId': methodId,
    'methodName': methodName,
    'rating': rating,
    'coffeeGrams': coffeeGrams,
    'waterMl': waterMl,
    'brewDate': brewDate.toIso8601String(),
    'notes': notes,
    'flavorProfile': flavorProfile.toJson(),
    'isFavorite': isFavorite,
    'flavorTags': flavorTags,
    'beanId': beanId,
  };

  TastingNoteModel copyWith({
    String? id,
    String? beanName,
    String? roaster,
    String? origin,
    String? methodId,
    String? methodName,
    double? rating,
    double? coffeeGrams,
    double? waterMl,
    DateTime? brewDate,
    String? notes,
    FlavorProfile? flavorProfile,
    bool? isFavorite,
    List<String>? flavorTags,
    String? beanId,
    bool clearBeanId = false,
  }) {
    return TastingNoteModel(
      id: id ?? this.id,
      beanName: beanName ?? this.beanName,
      roaster: roaster ?? this.roaster,
      origin: origin ?? this.origin,
      methodId: methodId ?? this.methodId,
      methodName: methodName ?? this.methodName,
      rating: rating ?? this.rating,
      coffeeGrams: coffeeGrams ?? this.coffeeGrams,
      waterMl: waterMl ?? this.waterMl,
      brewDate: brewDate ?? this.brewDate,
      notes: notes ?? this.notes,
      flavorProfile: flavorProfile ?? this.flavorProfile,
      isFavorite: isFavorite ?? this.isFavorite,
      flavorTags: flavorTags ?? this.flavorTags,
      beanId: clearBeanId ? null : (beanId ?? this.beanId),
    );
  }

  @override
  List<Object?> get props => [
    id,
    beanName,
    roaster,
    origin,
    methodId,
    methodName,
    rating,
    coffeeGrams,
    waterMl,
    brewDate,
    notes,
    flavorProfile,
    isFavorite,
    flavorTags,
    beanId,
  ];
}
