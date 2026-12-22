import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/formatters.dart';
import '../../tasting_journal/cubit/tasting_journal_cubit.dart';
import '../../tasting_journal/cubit/tasting_journal_state.dart';
import '../../tasting_journal/models/tasting_note_model.dart';
import '../models/analytics_summary_model.dart';
import 'analytics_state.dart';

/// [TastingJournalCubit] degisikliklerini dinleyerek canli demleme istatistikleri uretir.
final class AnalyticsCubit extends Cubit<AnalyticsState> {
  AnalyticsCubit({required TastingJournalCubit journalCubit})
    : super(AnalyticsState(summary: _computeSummary(journalCubit.state.notes))) {
    _journalSubscription = journalCubit.stream.listen((journalState) {
      emit(AnalyticsState(summary: _computeSummary(journalState.notes)));
    });
  }

  late final StreamSubscription<TastingJournalState> _journalSubscription;

  /// Verilen tadim kayitlarindan haftalik aktivite, ortalama puan ve lezzet profili hesaplar.
  static AnalyticsSummaryModel _computeSummary(
    List<TastingNoteModel> notes, {
    DateTime? referenceDate,
  }) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final weeklyActivity = _buildWeeklyActivity(notes, today);

    if (notes.isEmpty) {
      return AnalyticsSummaryModel(
        totalBrews: 0,
        averageRating: 0.0,
        favoriteMethodName: 'Henüz yok',
        originCounts: const <String, int>{},
        weeklyActivity: weeklyActivity,
        averageFlavorProfile: const FlavorProfile.balanced(),
      );
    }

    var ratingSum = 0.0;
    var aciditySum = 0.0;
    var bodySum = 0.0;
    var sweetnessSum = 0.0;
    var aromaSum = 0.0;
    var aftertasteSum = 0.0;
    var totalCoffeeGrams = 0.0;
    var totalWaterMlSum = 0.0;
    var favoriteCount = 0;

    final methodCounts = <String, int>{};
    final rawOriginCounts = <String, int>{};

    for (final note in notes) {
      ratingSum += note.rating;
      aciditySum += note.flavorProfile.acidity;
      bodySum += note.flavorProfile.body;
      sweetnessSum += note.flavorProfile.sweetness;
      aromaSum += note.flavorProfile.aroma;
      aftertasteSum += note.flavorProfile.aftertaste;
      totalCoffeeGrams += note.coffeeGrams;
      totalWaterMlSum += note.waterMl;
      if (note.isFavorite) {
        favoriteCount++;
      }

      final methodName = note.methodName.trim();
      if (methodName.isNotEmpty) {
        methodCounts[methodName] = (methodCounts[methodName] ?? 0) + 1;
      }

      final origin = note.origin.trim();
      if (origin.isNotEmpty) {
        rawOriginCounts[origin] = (rawOriginCounts[origin] ?? 0) + 1;
      }
    }

    final count = notes.length;
    final favoriteMethodName = _findFavoriteMethod(methodCounts);
    final sortedOrigins = _sortCountsDescending(rawOriginCounts);

    return AnalyticsSummaryModel(
      totalBrews: count,
      averageRating: ratingSum / count,
      favoriteMethodName: favoriteMethodName,
      originCounts: sortedOrigins,
      weeklyActivity: weeklyActivity,
      averageFlavorProfile: FlavorProfile(
        acidity: aciditySum / count,
        body: bodySum / count,
        sweetness: sweetnessSum / count,
        aroma: aromaSum / count,
        aftertaste: aftertasteSum / count,
      ),
      totalCoffeeGrams: totalCoffeeGrams,
      totalWaterMl: totalWaterMlSum.round(),
      estimatedCaffeineMg: (totalCoffeeGrams * 12).round(),
      favoriteCount: favoriteCount,
    );
  }

  static List<DailyActivity> _buildWeeklyActivity(
    List<TastingNoteModel> notes,
    DateTime today,
  ) {
    final countsByDay = <DateTime, int>{};
    for (final note in notes) {
      final day = DateTime(
        note.brewDate.year,
        note.brewDate.month,
        note.brewDate.day,
      );
      countsByDay[day] = (countsByDay[day] ?? 0) + 1;
    }

    final result = <DailyActivity>[];
    for (var offset = 6; offset >= 0; offset--) {
      final day = today.subtract(Duration(days: offset));
      result.add(
        DailyActivity(
          date: day,
          label: formatWeekdayShort(day),
          count: countsByDay[day] ?? 0,
        ),
      );
    }
    return List<DailyActivity>.unmodifiable(result);
  }

  static String _findFavoriteMethod(Map<String, int> methodCounts) {
    if (methodCounts.isEmpty) {
      return 'Henüz yok';
    }
    var bestName = 'Henüz yok';
    var bestCount = -1;
    for (final entry in methodCounts.entries) {
      if (entry.value > bestCount) {
        bestName = entry.key;
        bestCount = entry.value;
      }
    }
    return bestName;
  }

  static Map<String, int> _sortCountsDescending(Map<String, int> counts) {
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map<String, int>.unmodifiable(
      <String, int>{for (final entry in entries) entry.key: entry.value},
    );
  }

  @override
  Future<void> close() async {
    await _journalSubscription.cancel();
    return super.close();
  }
}
