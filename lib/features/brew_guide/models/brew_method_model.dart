import 'package:equatable/equatable.dart';

import 'brew_step_model.dart';

/// Desteklenen bir nitelikli kahve demleme yonteminin tam tarif tanimi.
final class BrewMethodModel extends Equatable {
  const BrewMethodModel({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.grindSize,
    required this.waterTempC,
    required this.difficulty,
    required this.defaultCoffeeGrams,
    required this.minCoffeeGrams,
    required this.maxCoffeeGrams,
    required this.defaultRatio,
    required this.minRatio,
    required this.maxRatio,
    required this.steps,
  });

  /// Yontemin benzersiz kimligi (orn. `v60`, `chemex`).
  final String id;

  /// Gorunen ad (orn. "Hario V60").
  final String name;

  /// Kisa karakteristik slogan.
  final String tagline;

  /// Yontem hakkinda aciklayici ozet.
  final String description;

  /// Onerilen ogutum derecesi.
  final String grindSize;

  /// Onerilen su sicakligi (Santigrat).
  final int waterTempC;

  /// Zorluk seviyesi: `Kolay`, `Orta` veya `İleri`.
  final String difficulty;

  /// Varsayilan kahve miktari (gram).
  final double defaultCoffeeGrams;

  /// Izin verilen en dusuk kahve miktari (gram).
  final double minCoffeeGrams;

  /// Izin verilen en yuksek kahve miktari (gram).
  final double maxCoffeeGrams;

  /// Varsayilan kahve/su orani (orn. 16.0 -> 1:16).
  final double defaultRatio;

  /// Izin verilen en dusuk oran.
  final double minRatio;

  /// Izin verilen en yuksek oran.
  final double maxRatio;

  /// Sirali demleme adimlari.
  final List<BrewStepModel> steps;

  /// Tum adimlarin toplam demleme suresi (saniye).
  int get totalDurationSeconds =>
      steps.fold<int>(0, (sum, step) => sum + step.durationSeconds);

  @override
  List<Object?> get props => [
    id,
    name,
    tagline,
    description,
    grindSize,
    waterTempC,
    difficulty,
    defaultCoffeeGrams,
    minCoffeeGrams,
    maxCoffeeGrams,
    defaultRatio,
    minRatio,
    maxRatio,
    steps,
  ];
}
