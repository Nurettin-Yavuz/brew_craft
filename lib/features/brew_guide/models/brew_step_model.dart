import 'package:equatable/equatable.dart';

/// Bir kahve demleme yontemindeki tek bir zamana dayali adimi temsil eder.
final class BrewStepModel extends Equatable {
  const BrewStepModel({
    required this.title,
    required this.instruction,
    required this.durationSeconds,
    required this.waterFraction,
  });

  /// Adim basligi (orn. "Ön Demleme (Bloom)").
  final String title;

  /// Kullaniciya bu adimda yapmasi gerekeni anlatan kisa yonerge.
  final String instruction;

  /// Adimin saniye cinsinden suresi.
  final int durationSeconds;

  /// Bu adimda dokulecek suyun toplam suya orani (0.0 - 1.0).
  /// Suzulme veya bekleme adimlarinda 0.0 olabilir.
  final double waterFraction;

  @override
  List<Object?> get props => [
    title,
    instruction,
    durationSeconds,
    waterFraction,
  ];
}
