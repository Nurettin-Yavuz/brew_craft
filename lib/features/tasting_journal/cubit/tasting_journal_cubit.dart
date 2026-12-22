import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/result.dart';
import '../data/tasting_journal_repository.dart';
import '../models/tasting_note_model.dart';
import 'tasting_journal_state.dart';

/// Tadim gunlugu CRUD islemlerini ve filtreleme durumunu yonetir.
final class TastingJournalCubit extends Cubit<TastingJournalState> {
  TastingJournalCubit({required TastingJournalRepository repository})
    : _repository = repository,
      super(const TastingJournalState());

  final TastingJournalRepository _repository;

  /// Yerel depolamadan tum tadim kayitlarini yukler.
  Future<void> loadNotes() async {
    emit(state.copyWith(status: JournalStatus.loading, clearError: true));
    final result = await _repository.fetchNotes();
    if (isClosed) return;
    switch (result) {
      case Success<List<TastingNoteModel>>(:final data):
        emit(
          state.copyWith(
            status: JournalStatus.loaded,
            notes: data,
            clearError: true,
          ),
        );
      case Failure<List<TastingNoteModel>>(:final failure):
        emit(
          state.copyWith(
            status: JournalStatus.error,
            errorMessage: failure.message,
          ),
        );
    }
  }

  /// Yeni bir tadim kaydi ekler ve kalici depolamaya yazar.
  Future<void> addNote(TastingNoteModel note) async {
    final normalizedNote = note.id.trim().isEmpty
        ? note.copyWith(
            id: 'note_${DateTime.now().microsecondsSinceEpoch}',
          )
        : note;

    final updatedList = <TastingNoteModel>[normalizedNote, ...state.notes];
    await _persistNotes(updatedList);
  }

  /// Mevcut bir tadim kaydini gunceller ve kalici depolamaya yazar.
  Future<void> updateNote(TastingNoteModel updatedNote) async {
    final updatedList = state.notes
        .map((note) => note.id == updatedNote.id ? updatedNote : note)
        .toList(growable: false);
    await _persistNotes(updatedList);
  }

  /// Verilen [id] degerine sahip tadim kaydini siler ve kalici depolamayi gunceller.
  Future<void> deleteNote(String id) async {
    final updatedList = state.notes
        .where((note) => note.id != id)
        .toList(growable: false);
    await _persistNotes(updatedList);
  }

  /// Verilen [id] degerine sahip tadim kaydinin favori durumunu degistirir.
  Future<void> toggleFavorite(String id) async {
    var found = false;
    final updatedList = state.notes
        .map((note) {
          if (note.id != id) {
            return note;
          }
          found = true;
          return note.copyWith(isFavorite: !note.isFavorite);
        })
        .toList(growable: false);
    if (!found) {
      return;
    }
    await _persistNotes(updatedList);
  }

  /// Sadece favori tadim kayitlarini gosterme filtresini acip kapatir.
  void toggleFavoritesOnly() {
    emit(state.copyWith(favoritesOnly: !state.favoritesOnly));
  }

  /// Tadim gunlugu siralama secenegini gunceller.
  void setSortOption(JournalSortOption option) {
    emit(state.copyWith(sortOption: option));
  }

  /// Metin arama sorgusunu gunceller.
  void updateSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  /// Demleme yontemi filtresini ayarlar; `null` gonderilirse filtreyi temizler.
  void selectMethodFilter(String? methodId) {
    if (methodId == null || methodId.isEmpty) {
      emit(state.copyWith(clearSelectedMethod: true));
      return;
    }
    emit(state.copyWith(selectedMethodId: methodId));
  }

  Future<void> _persistNotes(List<TastingNoteModel> notes) async {
    final result = await _repository.saveAllNotes(notes);
    if (isClosed) return;
    switch (result) {
      case Success<List<TastingNoteModel>>(:final data):
        emit(
          state.copyWith(
            status: JournalStatus.loaded,
            notes: data,
            clearError: true,
          ),
        );
      case Failure<List<TastingNoteModel>>(:final failure):
        emit(
          state.copyWith(
            status: JournalStatus.error,
            errorMessage: failure.message,
          ),
        );
    }
  }
}
