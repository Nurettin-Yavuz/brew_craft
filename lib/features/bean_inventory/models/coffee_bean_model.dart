import 'package:equatable/equatable.dart';

/// Kahve cekirdeginin kavrum profilini belirtir.
enum RoastLevel {
  light,
  medium,
  dark;

  /// Kullanici arayuzunde gosterilecek Turkce kavrum etiketi.
  String get label => switch (this) {
    RoastLevel.light => 'Açık',
    RoastLevel.medium => 'Orta',
    RoastLevel.dark => 'Koyu',
  };
}

/// Kahve cekirdeginin islenme yontemini belirtir.
enum ProcessMethod {
  washed,
  natural,
  honey,
  anaerobic;

  /// Kullanici arayuzunde gosterilecek Turkce islem etiketi.
  String get label => switch (this) {
    ProcessMethod.washed => 'Yıkanmış',
    ProcessMethod.natural => 'Doğal',
    ProcessMethod.honey => 'Bal İşlem',
    ProcessMethod.anaerobic => 'Anaerobik',
  };
}

/// Kavrum tarihine gore cekirdegin tazelik donemini belirtir.
enum FreshnessStatus {
  resting,
  peak,
  mature,
  stale;

  /// Kullanici arayuzunde gosterilecek Turkce tazelik etiketi.
  String get label => switch (this) {
    FreshnessStatus.resting => 'Dinleniyor',
    FreshnessStatus.peak => 'En Taze Dönem',
    FreshnessStatus.mature => 'Olgun',
    FreshnessStatus.stale => 'Bayatlamaya Yakın',
  };
}

/// Kilerdeki tek bir kahve cekirdegi paketini ve kalan stogunu temsil eder.
final class CoffeeBeanModel extends Equatable {
  const CoffeeBeanModel({
    required this.id,
    required this.name,
    required this.roaster,
    required this.origin,
    required this.roastLevel,
    required this.processMethod,
    required this.roastDate,
    required this.totalGrams,
    required this.remainingGrams,
    this.tastingNotes = const <String>[],
  });

  /// JSON haritasindan [CoffeeBeanModel] uretir; eksik alanlarda guvenli varsayilan kullanir.
  factory CoffeeBeanModel.fromJson(Map<String, dynamic> json) {
    final rawDate = json['roastDate'];
    final parsedDate = rawDate is String
        ? (DateTime.tryParse(rawDate) ?? DateTime.now())
        : DateTime.now();

    final total = ((json['totalGrams'] as num?)?.toDouble() ?? 250.0).clamp(
      0.0,
      100000.0,
    );
    final remaining = ((json['remainingGrams'] as num?)?.toDouble() ?? total)
        .clamp(0.0, total > 0 ? total : 100000.0);

    final rawNotes = json['tastingNotes'];
    final notes = rawNotes is List
        ? List<String>.unmodifiable(rawNotes.whereType<String>())
        : const <String>[];

    return CoffeeBeanModel(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      roaster: (json['roaster'] as String?) ?? '',
      origin: (json['origin'] as String?) ?? '',
      roastLevel: _parseRoastLevel(json['roastLevel']),
      processMethod: _parseProcessMethod(json['processMethod']),
      roastDate: parsedDate,
      totalGrams: total,
      remainingGrams: remaining,
      tastingNotes: notes,
    );
  }

  final String id;
  final String name;
  final String roaster;
  final String origin;
  final RoastLevel roastLevel;
  final ProcessMethod processMethod;
  final DateTime roastDate;
  final double totalGrams;
  final double remainingGrams;
  final List<String> tastingNotes;

  /// Kavrum tarihinden bugune gecen gun sayisi (negatif degerler 0'a sabitlenir).
  int get daysSinceRoast {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final roastDay = DateTime(roastDate.year, roastDate.month, roastDate.day);
    final diff = today.difference(roastDay).inDays;
    return diff < 0 ? 0 : diff;
  }

  /// Kavrum gunune gore cekirdegin tazelik durumu.
  FreshnessStatus get freshnessStatus {
    final days = daysSinceRoast;
    if (days <= 4) {
      return FreshnessStatus.resting;
    }
    if (days <= 35) {
      return FreshnessStatus.peak;
    }
    if (days <= 60) {
      return FreshnessStatus.mature;
    }
    return FreshnessStatus.stale;
  }

  /// Pakette kalan kahve orani (0.0 - 1.0).
  double get remainingFraction {
    if (totalGrams <= 0) {
      return 0.0;
    }
    return (remainingGrams / totalGrams).clamp(0.0, 1.0);
  }

  /// Paketin dusuk stok esiginde (%20 ve alti, ancak tukenmemis) olup olmadigi.
  bool get isLowStock => remainingFraction <= 0.2 && remainingGrams > 0;

  /// Paketin tamamen tukenip tukenmedigi.
  bool get isDepleted => remainingGrams <= 0;

  static RoastLevel _parseRoastLevel(Object? value) {
    if (value is String) {
      for (final level in RoastLevel.values) {
        if (level.name == value) {
          return level;
        }
      }
    }
    return RoastLevel.medium;
  }

  static ProcessMethod _parseProcessMethod(Object? value) {
    if (value is String) {
      for (final method in ProcessMethod.values) {
        if (method.name == value) {
          return method;
        }
      }
    }
    return ProcessMethod.washed;
  }

  /// Kalici depolama icin JSON haritasina donusturur.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'roaster': roaster,
    'origin': origin,
    'roastLevel': roastLevel.name,
    'processMethod': processMethod.name,
    'roastDate': roastDate.toIso8601String(),
    'totalGrams': totalGrams,
    'remainingGrams': remainingGrams,
    'tastingNotes': tastingNotes,
  };

  CoffeeBeanModel copyWith({
    String? id,
    String? name,
    String? roaster,
    String? origin,
    RoastLevel? roastLevel,
    ProcessMethod? processMethod,
    DateTime? roastDate,
    double? totalGrams,
    double? remainingGrams,
    List<String>? tastingNotes,
  }) {
    return CoffeeBeanModel(
      id: id ?? this.id,
      name: name ?? this.name,
      roaster: roaster ?? this.roaster,
      origin: origin ?? this.origin,
      roastLevel: roastLevel ?? this.roastLevel,
      processMethod: processMethod ?? this.processMethod,
      roastDate: roastDate ?? this.roastDate,
      totalGrams: totalGrams ?? this.totalGrams,
      remainingGrams: remainingGrams ?? this.remainingGrams,
      tastingNotes: tastingNotes ?? this.tastingNotes,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    roaster,
    origin,
    roastLevel,
    processMethod,
    roastDate,
    totalGrams,
    remainingGrams,
    tastingNotes,
  ];
}
