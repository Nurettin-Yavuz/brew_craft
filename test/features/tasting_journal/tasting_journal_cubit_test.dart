import 'package:brew_craft/features/tasting_journal/cubit/tasting_journal_cubit.dart';
import 'package:brew_craft/features/tasting_journal/cubit/tasting_journal_state.dart';
import 'package:brew_craft/features/tasting_journal/data/tasting_journal_repository.dart';
import 'package:brew_craft/features/tasting_journal/models/tasting_note_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('TastingJournalCubit', () {
    late TastingJournalRepository repository;
    late TastingJournalCubit cubit;

    Future<void> initWithMockPrefs([
      Map<String, Object> initialValues = const <String, Object>{},
    ]) async {
      SharedPreferences.setMockInitialValues(initialValues);
      final prefs = await SharedPreferences.getInstance();
      repository = TastingJournalRepository(sharedPreferences: prefs);
      cubit = TastingJournalCubit(repository: repository);
    }

    tearDown(() async {
      await cubit.close();
    });

    TastingNoteModel createSampleNote({
      String id = 'custom_note_1',
      String beanName = 'Guatemala Antigua',
      String roaster = 'Probador Colectiva',
      String origin = 'Guatemala',
      String methodId = 'v60',
      String methodName = 'Hario V60',
      double rating = 4.7,
      DateTime? brewDate,
    }) {
      return TastingNoteModel(
        id: id,
        beanName: beanName,
        roaster: roaster,
        origin: origin,
        methodId: methodId,
        methodName: methodName,
        rating: rating,
        coffeeGrams: 16.0,
        waterMl: 256.0,
        brewDate: brewDate ?? DateTime(2026, 5, 10, 10, 0),
        notes: 'Sütlü çikolata ve kırmızı elma dengesi.',
        flavorProfile: const FlavorProfile(
          acidity: 4.1,
          body: 3.9,
          sweetness: 4.5,
          aroma: 4.4,
          aftertaste: 4.2,
        ),
      );
    }

    test('ilk açılışta 4 tohum kaydı yükler ve kalıcı hale getirir', () async {
      await initWithMockPrefs();

      await cubit.loadNotes();

      expect(cubit.state.status, JournalStatus.loaded);
      expect(cubit.state.notes.length, 4);
      expect(cubit.state.filteredNotes.length, 4);
      expect(cubit.state.errorMessage, isNull);

      // Kalıcılık doğrulaması: yeni cubit aynı prefs ile tekrar okuduğunda 4 kayıt gelmeli.
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(TastingJournalRepository.seededStorageKey), isTrue);
      expect(
        prefs.getString(TastingJournalRepository.notesStorageKey),
        isNotEmpty,
      );

      final secondCubit = TastingJournalCubit(
        repository: TastingJournalRepository(sharedPreferences: prefs),
      );
      await secondCubit.loadNotes();
      expect(secondCubit.state.notes.length, 4);
      await secondCubit.close();
    });

    test('addNote, updateNote ve deleteNote akışları ile kalıcılığı korur', () async {
      await initWithMockPrefs();
      await cubit.loadNotes();

      final newNote = createSampleNote(
        id: '',
        brewDate: DateTime.now().add(const Duration(minutes: 5)),
      );
      await cubit.addNote(newNote);

      expect(cubit.state.notes.length, 5);
      final added = cubit.state.notes.firstWhere(
        (n) => n.beanName == 'Guatemala Antigua',
      );
      expect(added.id, isNotEmpty);

      // Güncelleme
      final updated = added.copyWith(rating: 5.0, beanName: 'Guatemala Huehuetenango');
      await cubit.updateNote(updated);

      expect(cubit.state.notes.length, 5);
      final foundUpdated = cubit.state.notes.firstWhere((n) => n.id == added.id);
      expect(foundUpdated.rating, 5.0);
      expect(foundUpdated.beanName, 'Guatemala Huehuetenango');

      // Kalıcılık kontrolü (yeni cubit ile)
      final prefs = await SharedPreferences.getInstance();
      final reloadedCubit = TastingJournalCubit(
        repository: TastingJournalRepository(sharedPreferences: prefs),
      );
      await reloadedCubit.loadNotes();
      expect(reloadedCubit.state.notes.length, 5);
      expect(
        reloadedCubit.state.notes.any((n) => n.beanName == 'Guatemala Huehuetenango'),
        isTrue,
      );

      // Silme
      await reloadedCubit.deleteNote(added.id);
      expect(reloadedCubit.state.notes.length, 4);
      expect(
        reloadedCubit.state.notes.any((n) => n.id == added.id),
        isFalse,
      );
      await reloadedCubit.close();
    });

    test('updateSearchQuery ve selectMethodFilter kayıtları doğru süzer', () async {
      await initWithMockPrefs();
      await cubit.loadNotes();

      // Metin araması (kavurucu adına göre)
      cubit.updateSearchQuery('Kronotrop');
      expect(cubit.state.filteredNotes.length, 1);
      expect(
        cubit.state.filteredNotes.first.beanName,
        'Etiyopya Yirgacheffe Kochere',
      );

      // Arama temizleme
      cubit.updateSearchQuery('');
      expect(cubit.state.filteredNotes.length, 4);

      // Yöntem filtresi
      cubit.selectMethodFilter('chemex');
      expect(cubit.state.filteredNotes.length, 1);
      expect(cubit.state.filteredNotes.first.methodId, 'chemex');

      // Çakışan arama + yöntem filtresi boş liste döndürür
      cubit.updateSearchQuery('Kenya');
      expect(cubit.state.filteredNotes, isEmpty);

      // Filtreleri temizleme
      cubit.updateSearchQuery('');
      cubit.selectMethodFilter(null);
      expect(cubit.state.selectedMethodId, isNull);
      expect(cubit.state.filteredNotes.length, 4);
    });

    test('toggleFavorite ve toggleFavoritesOnly favori durumunu ve filtresini yönetir', () async {
      await initWithMockPrefs();
      await cubit.loadNotes();

      final targetNote = cubit.state.notes.first;
      final initialFavorite = targetNote.isFavorite;

      await cubit.toggleFavorite(targetNote.id);
      final toggledNote = cubit.state.notes.firstWhere(
        (n) => n.id == targetNote.id,
      );
      expect(toggledNote.isFavorite, !initialFavorite);

      // Kalıcılık kontrolü
      final prefs = await SharedPreferences.getInstance();
      final reloadedCubit = TastingJournalCubit(
        repository: TastingJournalRepository(sharedPreferences: prefs),
      );
      await reloadedCubit.loadNotes();
      final persistedNote = reloadedCubit.state.notes.firstWhere(
        (n) => n.id == targetNote.id,
      );
      expect(persistedNote.isFavorite, !initialFavorite);

      // Tüm favorileri temizle ve yalnızca 1 tanesini favori yap
      for (final note in reloadedCubit.state.notes) {
        if (note.isFavorite) {
          await reloadedCubit.toggleFavorite(note.id);
        }
      }
      await reloadedCubit.toggleFavorite(targetNote.id);

      expect(reloadedCubit.state.favoritesOnly, isFalse);
      reloadedCubit.toggleFavoritesOnly();
      expect(reloadedCubit.state.favoritesOnly, isTrue);
      expect(reloadedCubit.state.filteredNotes.length, 1);
      expect(reloadedCubit.state.filteredNotes.first.id, targetNote.id);

      // Var olmayan id ile toggleFavorite çağrısı listeyi bozmaz
      await reloadedCubit.toggleFavorite('olmayan_id');
      expect(reloadedCubit.state.filteredNotes.length, 1);

      reloadedCubit.toggleFavoritesOnly();
      expect(reloadedCubit.state.favoritesOnly, isFalse);
      expect(reloadedCubit.state.filteredNotes.length, 4);

      await reloadedCubit.close();
    });

    test('setSortOption kayıtları highestRated, lowestRated ve newest olarak sıralar', () async {
      await initWithMockPrefs(<String, Object>{
        TastingJournalRepository.seededStorageKey: true,
        TastingJournalRepository.notesStorageKey: '',
      });
      await cubit.loadNotes();

      await cubit.addNote(
        createSampleNote(
          id: 'n_old_high',
          rating: 4.9,
          brewDate: DateTime(2026, 5, 1, 10, 0),
        ),
      );
      await cubit.addNote(
        createSampleNote(
          id: 'n_mid_low',
          rating: 3.2,
          brewDate: DateTime(2026, 5, 5, 10, 0),
        ),
      );
      await cubit.addNote(
        createSampleNote(
          id: 'n_new_mid',
          rating: 4.1,
          brewDate: DateTime(2026, 5, 10, 10, 0),
        ),
      );

      // Varsayılan: newest
      expect(cubit.state.sortOption, JournalSortOption.newest);
      expect(
        cubit.state.filteredNotes.map((n) => n.id).toList(),
        <String>['n_new_mid', 'n_mid_low', 'n_old_high'],
      );

      // highestRated
      cubit.setSortOption(JournalSortOption.highestRated);
      expect(
        cubit.state.filteredNotes.map((n) => n.id).toList(),
        <String>['n_old_high', 'n_new_mid', 'n_mid_low'],
      );

      // lowestRated
      cubit.setSortOption(JournalSortOption.lowestRated);
      expect(
        cubit.state.filteredNotes.map((n) => n.id).toList(),
        <String>['n_mid_low', 'n_new_mid', 'n_old_high'],
      );

      // Tekrar newest
      cubit.setSortOption(JournalSortOption.newest);
      expect(
        cubit.state.filteredNotes.map((n) => n.id).toList(),
        <String>['n_new_mid', 'n_mid_low', 'n_old_high'],
      );
    });

    test('bozuk JSON depolama verisinde error durumuna geçer', () async {
      await initWithMockPrefs(<String, Object>{
        TastingJournalRepository.seededStorageKey: true,
        TastingJournalRepository.notesStorageKey: 'bozuk-json-verisi',
      });

      await cubit.loadNotes();

      expect(cubit.state.status, JournalStatus.error);
      expect(cubit.state.errorMessage, isNotNull);
    });
  });
}
