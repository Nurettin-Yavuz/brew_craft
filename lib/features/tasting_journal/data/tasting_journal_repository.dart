import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/error/result.dart';
import '../models/tasting_note_model.dart';
import 'tasting_seed_data.dart';

/// Tadim kayitlarini [SharedPreferences] uzerinde JSON olarak kalici kilan depo.
final class TastingJournalRepository {
  TastingJournalRepository({SharedPreferences? sharedPreferences})
    : _sharedPreferences = sharedPreferences;

  static const String notesStorageKey = 'brew_craft_tasting_notes_v1';
  static const String seededStorageKey = 'brew_craft_seeded_v1';

  final SharedPreferences? _sharedPreferences;

  Future<SharedPreferences> _getPrefs() async {
    final injected = _sharedPreferences;
    if (injected != null) {
      return injected;
    }
    return SharedPreferences.getInstance();
  }

  /// Tum tadim kayitlarini okur; ilk calistirmada ornek verileri tohumlar.
  Future<Result<List<TastingNoteModel>>> fetchNotes() async {
    try {
      final prefs = await _getPrefs();
      final isSeeded = prefs.getBool(seededStorageKey) ?? false;
      final rawJson = prefs.getString(notesStorageKey);

      if (!isSeeded && (rawJson == null || rawJson.isEmpty)) {
        final seeded = TastingSeedData.initialNotes();
        final saveResult = await saveAllNotes(seeded);
        switch (saveResult) {
          case Success<List<TastingNoteModel>>(:final data):
            await prefs.setBool(seededStorageKey, true);
            return Success<List<TastingNoteModel>>(data);
          case Failure<List<TastingNoteModel>>(:final failure):
            return Failure<List<TastingNoteModel>>(failure);
        }
      }

      if (rawJson == null || rawJson.isEmpty) {
        return const Success<List<TastingNoteModel>>(<TastingNoteModel>[]);
      }

      final decoded = jsonDecode(rawJson);
      if (decoded is! List) {
        return const Failure<List<TastingNoteModel>>(
          AppFailure('Kayıtlı tadım verisi beklenen biçimde değil.'),
        );
      }

      final notes = <TastingNoteModel>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          notes.add(TastingNoteModel.fromJson(item));
        } else if (item is Map) {
          notes.add(TastingNoteModel.fromJson(Map<String, dynamic>.from(item)));
        }
      }

      notes.sort((a, b) => b.brewDate.compareTo(a.brewDate));
      return Success<List<TastingNoteModel>>(
        List<TastingNoteModel>.unmodifiable(notes),
      );
    } on FormatException {
      return const Failure<List<TastingNoteModel>>(
        AppFailure('Tadım kayıtları çözümlenirken biçim hatası oluştu.'),
      );
    } catch (error) {
      return Failure<List<TastingNoteModel>>(
        AppFailure('Tadım kayıtları yüklenemedi: $error'),
      );
    }
  }

  /// Verilen tum tadim kayitlarini tarih sirali olarak JSON formatinda kaydeder.
  Future<Result<List<TastingNoteModel>>> saveAllNotes(
    List<TastingNoteModel> notes,
  ) async {
    try {
      final prefs = await _getPrefs();
      final sorted = List<TastingNoteModel>.from(notes)
        ..sort((a, b) => b.brewDate.compareTo(a.brewDate));
      final encoded = jsonEncode(
        sorted.map((note) => note.toJson()).toList(growable: false),
      );
      final saved = await prefs.setString(notesStorageKey, encoded);
      if (!saved) {
        return const Failure<List<TastingNoteModel>>(
          AppFailure('Tadım kayıtları yerel depolamaya yazılamadı.'),
        );
      }
      await prefs.setBool(seededStorageKey, true);
      return Success<List<TastingNoteModel>>(
        List<TastingNoteModel>.unmodifiable(sorted),
      );
    } catch (error) {
      return Failure<List<TastingNoteModel>>(
        AppFailure('Tadım kayıtları kaydedilemedi: $error'),
      );
    }
  }
}
