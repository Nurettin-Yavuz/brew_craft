import 'package:equatable/equatable.dart';

import '../../tasting_journal/models/tasting_note_model.dart';

/// Haftalik aktivite grafigindeki tek bir gunluk demleme ozetini temsil eder.
final class DailyActivity extends Equatable {
  const DailyActivity({
    required this.date,
    required this.label,
    required this.count,
  });

  /// Ilgili gunun tarih bilgisi (saat 00:00 normalize edilmis).
  final DateTime date;

  /// Gunun kisa Turkce etiketi (orn. `Pzt`).
  final String label;

  /// O gun yapilan toplam demleme sayisi.
  final int count;

  @override
  List<Object?> get props => [date, label, count];
}

/// Kullanicinin tum tadim kayitlarindan turetilen analitik ozet modeli.
final class AnalyticsSummaryModel extends Equatable {
  const AnalyticsSummaryModel({
    required this.totalBrews,
    required this.averageRating,
    required this.favoriteMethodName,
    required this.originCounts,
    required this.weeklyActivity,
    required this.averageFlavorProfile,
    this.totalCoffeeGrams = 0,
    this.totalWaterMl = 0,
    this.estimatedCaffeineMg = 0,
    this.favoriteCount = 0,
  });

  /// Hic kayit olmadiginda kullanilan bos ozet.
  const AnalyticsSummaryModel.empty()
    : totalBrews = 0,
      averageRating = 0.0,
      favoriteMethodName = 'Henüz yok',
      originCounts = const <String, int>{},
      weeklyActivity = const <DailyActivity>[],
      averageFlavorProfile = const FlavorProfile.balanced(),
      totalCoffeeGrams = 0,
      totalWaterMl = 0,
      estimatedCaffeineMg = 0,
      favoriteCount = 0;

  /// Toplam kaydedilen demleme sayisi.
  final int totalBrews;

  /// Tum kayitlarin ortalama puani (0.0 - 5.0).
  final double averageRating;

  /// En sik tercih edilen demleme yonteminin adi.
  final String favoriteMethodName;

  /// Mensei bazli demleme sayilari (azalan sirada).
  final Map<String, int> originCounts;

  /// Bugun dahil son 7 gunun gunluk demleme aktivitesi.
  final List<DailyActivity> weeklyActivity;

  /// Tum kayitlarin ortalama 5 boyutlu lezzet profili.
  final FlavorProfile averageFlavorProfile;

  /// Tum demlemelerde kullanilan toplam kahve miktari (gram).
  final double totalCoffeeGrams;

  /// Tum demlemelerde kullanilan toplam su miktari (ml).
  final int totalWaterMl;

  /// Kullanilan kahve gramajina gore tahmini toplam kafein miktari (mg).
  final int estimatedCaffeineMg;

  /// Favori olarak isaretlenen toplam tadim kaydi sayisi.
  final int favoriteCount;

  @override
  List<Object?> get props => [
    totalBrews,
    averageRating,
    favoriteMethodName,
    originCounts,
    weeklyActivity,
    averageFlavorProfile,
    totalCoffeeGrams,
    totalWaterMl,
    estimatedCaffeineMg,
    favoriteCount,
  ];
}
