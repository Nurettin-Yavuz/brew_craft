import 'package:brew_craft/features/analytics/cubit/analytics_cubit.dart';
import 'package:brew_craft/features/tasting_journal/cubit/tasting_journal_cubit.dart';
import 'package:brew_craft/features/tasting_journal/data/tasting_journal_repository.dart';
import 'package:brew_craft/features/tasting_journal/models/tasting_note_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AnalyticsCubit', () {
    late TastingJournalCubit journalCubit;
    late AnalyticsCubit analyticsCubit;

    Future<void> initCubits({bool seeded = false}) async {
      SharedPreferences.setMockInitialValues(
        seeded
            ? const <String, Object>{}
            : <String, Object>{
                TastingJournalRepository.seededStorageKey: true,
                TastingJournalRepository.notesStorageKey: '',
              },
      );
      final prefs = await SharedPreferences.getInstance();
      final repository = TastingJournalRepository(sharedPreferences: prefs);
      journalCubit = TastingJournalCubit(repository: repository);
      analyticsCubit = AnalyticsCubit(journalCubit: journalCubit);
    }

    tearDown(() async {
      await analyticsCubit.close();
      await journalCubit.close();
    });

    test('kayıt yokken boş özet ve 7 günlük sıfır aktivite üretir', () async {
      await initCubits(seeded: false);

      expect(analyticsCubit.state.summary.totalBrews, 0);
      expect(analyticsCubit.state.summary.averageRating, 0.0);
      expect(analyticsCubit.state.summary.favoriteMethodName, 'Henüz yok');
      expect(analyticsCubit.state.summary.originCounts, isEmpty);
      expect(analyticsCubit.state.summary.weeklyActivity.length, 7);
      expect(
        analyticsCubit.state.summary.weeklyActivity.every((d) => d.count == 0),
        isTrue,
      );
    });

    test('tohum veriler yüklendiğinde özet metrikleri doğru hesaplar', () async {
      await initCubits(seeded: true);

      await journalCubit.loadNotes();
      // Stream dinleyicisinin emit işlemini tamamlaması için microtask beklenir.
      await Future<void>.delayed(Duration.zero);

      final summary = analyticsCubit.state.summary;
      expect(summary.totalBrews, 4);
      // (4.8 + 4.5 + 4.6 + 4.3) / 4 = 4.55
      expect(summary.averageRating, closeTo(4.55, 0.001));
      expect(summary.originCounts, <String, int>{
        'Etiyopya': 1,
        'Kolombiya': 1,
        'Kenya': 1,
        'Brezilya': 1,
      });
      expect(summary.weeklyActivity.length, 7);
      final weeklySum = summary.weeklyActivity.fold<int>(
        0,
        (sum, day) => sum + day.count,
      );
      expect(weeklySum, 4);
    });

    test('addNote, updateNote ve deleteNote değişikliklerine canlı tepki verir', () async {
      await initCubits(seeded: false);
      await journalCubit.loadNotes();
      await Future<void>.delayed(Duration.zero);

      final today = DateTime.now();

      await journalCubit.addNote(
        TastingNoteModel(
          id: 'n1',
          beanName: 'Etiyopya Guji',
          roaster: 'Roaster A',
          origin: 'Etiyopya',
          methodId: 'v60',
          methodName: 'Hario V60',
          rating: 4.0,
          coffeeGrams: 15,
          waterMl: 240,
          brewDate: today,
          notes: 'Çiçeksi',
          flavorProfile: const FlavorProfile(
            acidity: 4.0,
            body: 3.0,
            sweetness: 4.0,
            aroma: 5.0,
            aftertaste: 4.0,
          ),
        ),
      );
      await journalCubit.addNote(
        TastingNoteModel(
          id: 'n2',
          beanName: 'Etiyopya Sidamo',
          roaster: 'Roaster B',
          origin: 'Etiyopya',
          methodId: 'v60',
          methodName: 'Hario V60',
          rating: 5.0,
          coffeeGrams: 15,
          waterMl: 240,
          brewDate: today.subtract(const Duration(days: 1)),
          notes: 'Tatlı',
          flavorProfile: const FlavorProfile(
            acidity: 5.0,
            body: 4.0,
            sweetness: 5.0,
            aroma: 4.0,
            aftertaste: 5.0,
          ),
        ),
      );
      await journalCubit.addNote(
        TastingNoteModel(
          id: 'n3',
          beanName: 'Kolombiya Supremo',
          roaster: 'Roaster C',
          origin: 'Kolombiya',
          methodId: 'chemex',
          methodName: 'Chemex',
          rating: 3.0,
          coffeeGrams: 30,
          waterMl: 495,
          brewDate: today,
          notes: 'Dengeli',
          flavorProfile: const FlavorProfile(
            acidity: 3.0,
            body: 3.0,
            sweetness: 3.0,
            aroma: 3.0,
            aftertaste: 3.0,
          ),
        ),
      );

      await Future<void>.delayed(Duration.zero);

      var summary = analyticsCubit.state.summary;
      expect(summary.totalBrews, 3);
      expect(summary.averageRating, closeTo(4.0, 0.001));
      expect(summary.favoriteMethodName, 'Hario V60');
      expect(summary.originCounts.keys.toList(), ['Etiyopya', 'Kolombiya']);
      expect(summary.originCounts['Etiyopya'], 2);
      expect(summary.originCounts['Kolombiya'], 1);
      expect(summary.weeklyActivity.last.count, 2);
      expect(summary.weeklyActivity[5].count, 1);

      // Bir kaydı silince metrikler güncellenir.
      await journalCubit.deleteNote('n3');
      await Future<void>.delayed(Duration.zero);

      summary = analyticsCubit.state.summary;
      expect(summary.totalBrews, 2);
      expect(summary.averageRating, closeTo(4.5, 0.001));
      expect(summary.originCounts, <String, int>{'Etiyopya': 2});
    });
  });
}
