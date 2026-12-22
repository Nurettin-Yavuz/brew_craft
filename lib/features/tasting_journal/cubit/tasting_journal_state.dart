import 'package:equatable/equatable.dart';

import '../models/tasting_note_model.dart';

/// Tadim gunlugunun yuklenme durumlari.
enum JournalStatus { initial, loading, loaded, error }

/// Tadim gunlugu siralama secenekleri.
enum JournalSortOption {
  newest,
  highestRated,
  lowestRated;

  /// Kullanici arayuzunde gosterilecek Turkce siralama etiketi.
  String get label => switch (this) {
    JournalSortOption.newest => 'En Yeni',
    JournalSortOption.highestRated => 'En Yüksek Puan',
    JournalSortOption.lowestRated => 'En Düşük Puan',
  };
}

/// Tadim gunlugu listesini, arama, favori, siralama ve yontem filtrelerini tutan durum sinifi.
final class TastingJournalState extends Equatable {
  const TastingJournalState({
    this.status = JournalStatus.initial,
    this.notes = const <TastingNoteModel>[],
    this.searchQuery = '',
    this.selectedMethodId,
    this.favoritesOnly = false,
    this.sortOption = JournalSortOption.newest,
    this.errorMessage,
  });

  final JournalStatus status;
  final List<TastingNoteModel> notes;
  final String searchQuery;
  final String? selectedMethodId;
  final bool favoritesOnly;
  final JournalSortOption sortOption;
  final String? errorMessage;

  /// Aktif arama sorgusu, favori, demleme yontemi ve siralama secenegine gore suzulmus kayitlar.
  List<TastingNoteModel> get filteredNotes {
    final normalizedQuery = searchQuery.trim().toLowerCase();
    final methodFilter = selectedMethodId;

    final filtered = notes.where((note) {
      if (favoritesOnly && !note.isFavorite) {
        return false;
      }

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
          note.notes.toLowerCase().contains(normalizedQuery) ||
          note.flavorTags.any(
            (tag) => tag.toLowerCase().contains(normalizedQuery),
          );
    }).toList();

    switch (sortOption) {
      case JournalSortOption.newest:
        filtered.sort((a, b) => b.brewDate.compareTo(a.brewDate));
      case JournalSortOption.highestRated:
        filtered.sort((a, b) {
          final ratingCompare = b.rating.compareTo(a.rating);
          if (ratingCompare != 0) {
            return ratingCompare;
          }
          return b.brewDate.compareTo(a.brewDate);
        });
      case JournalSortOption.lowestRated:
        filtered.sort((a, b) {
          final ratingCompare = a.rating.compareTo(b.rating);
          if (ratingCompare != 0) {
            return ratingCompare;
          }
          return b.brewDate.compareTo(a.brewDate);
        });
    }

    return List<TastingNoteModel>.unmodifiable(filtered);
  }

  TastingJournalState copyWith({
    JournalStatus? status,
    List<TastingNoteModel>? notes,
    String? searchQuery,
    String? selectedMethodId,
    bool clearSelectedMethod = false,
    bool? favoritesOnly,
    JournalSortOption? sortOption,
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
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
      sortOption: sortOption ?? this.sortOption,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    notes,
    searchQuery,
    selectedMethodId,
    favoritesOnly,
    sortOption,
    errorMessage,
  ];
}
