import 'package:equatable/equatable.dart';

import '../models/tasting_note_model.dart';

/// Tadim gunlugunun yuklenme durumlari.
enum JournalStatus { initial, loading, loaded, error }

/// Tadim gunlugu listesini, arama ve yontem filtrelerini tutan durum sinifi.
final class TastingJournalState extends Equatable {
  const TastingJournalState({
    this.status = JournalStatus.initial,
    this.notes = const <TastingNoteModel>[],
    this.searchQuery = '',
    this.selectedMethodId,
    this.errorMessage,
  });

  final JournalStatus status;
  final List<TastingNoteModel> notes;
  final String searchQuery;
  final String? selectedMethodId;
  final String? errorMessage;

  /// Aktif arama sorgusu ve demleme yontemi filtresine gore suzulmus kayitlar.
  List<TastingNoteModel> get filteredNotes {
    final normalizedQuery = searchQuery.trim().toLowerCase();
    final methodFilter = selectedMethodId;

    return notes
        .where((note) {
          final matchesMethod =
              methodFilter == null ||
              methodFilter.isEmpty ||
              note.methodId == methodFilter;
          if (!matchesMethod) {
            return false;
          }

          if (normalizedQuery.isEmpty) {
            return true;
          }

          return note.beanName.toLowerCase().contains(normalizedQuery) ||
              note.roaster.toLowerCase().contains(normalizedQuery) ||
              note.origin.toLowerCase().contains(normalizedQuery) ||
              note.methodName.toLowerCase().contains(normalizedQuery) ||
              note.notes.toLowerCase().contains(normalizedQuery);
        })
        .toList(growable: false);
  }

  TastingJournalState copyWith({
    JournalStatus? status,
    List<TastingNoteModel>? notes,
    String? searchQuery,
    String? selectedMethodId,
    bool clearSelectedMethod = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TastingJournalState(
      status: status ?? this.status,
      notes: notes ?? this.notes,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedMethodId: clearSelectedMethod
          ? null
          : (selectedMethodId ?? this.selectedMethodId),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    notes,
    searchQuery,
    selectedMethodId,
    errorMessage,
  ];
}
