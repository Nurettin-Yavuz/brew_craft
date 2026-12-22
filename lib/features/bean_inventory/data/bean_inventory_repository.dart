import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/error/result.dart';
import '../models/coffee_bean_model.dart';
import 'bean_seed_data.dart';

/// Cekirdek kileri kayitlarini [SharedPreferences] uzerinde JSON olarak saklayan depo.
final class BeanInventoryRepository {
  BeanInventoryRepository({SharedPreferences? sharedPreferences})
    : _sharedPreferences = sharedPreferences;

  static const String beansStorageKey = 'brew_craft_beans_v1';
  static const String seededStorageKey = 'brew_craft_beans_seeded_v1';

  final SharedPreferences? _sharedPreferences;

  Future<SharedPreferences> _getPrefs() async {
    final injected = _sharedPreferences;
    if (injected != null) {
      return injected;
    }
    return SharedPreferences.getInstance();
  }

  /// Tum cekirdek paketlerini okur; ilk calistirmada ornek paketleri tohumlar.
  Future<Result<List<CoffeeBeanModel>>> fetchBeans() async {
    try {
      final prefs = await _getPrefs();
      final isSeeded = prefs.getBool(seededStorageKey) ?? false;
      final rawJson = prefs.getString(beansStorageKey);

      if (!isSeeded && (rawJson == null || rawJson.isEmpty)) {
        final seeded = BeanSeedData.initialBeans();
        final saveResult = await saveAllBeans(seeded);
        switch (saveResult) {
          case Success<List<CoffeeBeanModel>>(:final data):
            await prefs.setBool(seededStorageKey, true);
            return Success<List<CoffeeBeanModel>>(data);
          case Failure<List<CoffeeBeanModel>>(:final failure):
            return Failure<List<CoffeeBeanModel>>(failure);
        }
      }

      if (rawJson == null || rawJson.isEmpty) {
        return const Success<List<CoffeeBeanModel>>(<CoffeeBeanModel>[]);
      }

      final decoded = jsonDecode(rawJson);
      if (decoded is! List) {
        return const Failure<List<CoffeeBeanModel>>(
          AppFailure('Kayıtlı çekirdek kileri verisi beklenen biçimde değil.'),
        );
      }

      final beans = <CoffeeBeanModel>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          beans.add(CoffeeBeanModel.fromJson(item));
        } else if (item is Map) {
          beans.add(CoffeeBeanModel.fromJson(Map<String, dynamic>.from(item)));
        }
      }

      beans.sort((a, b) => b.roastDate.compareTo(a.roastDate));
      return Success<List<CoffeeBeanModel>>(
        List<CoffeeBeanModel>.unmodifiable(beans),
      );
    } on FormatException {
      return const Failure<List<CoffeeBeanModel>>(
        AppFailure('Çekirdek kileri verisi çözümlenirken biçim hatası oluştu.'),
      );
    } catch (error) {
      return Failure<List<CoffeeBeanModel>>(
        AppFailure('Çekirdek kileri yüklenemedi: $error'),
      );
    }
  }

  /// Verilen tum cekirdek paketlerini kavrum tarihine gore sirali olarak JSON formatinda kaydeder.
  Future<Result<List<CoffeeBeanModel>>> saveAllBeans(
    List<CoffeeBeanModel> beans,
  ) async {
    try {
      final prefs = await _getPrefs();
      final sorted = List<CoffeeBeanModel>.from(beans)
        ..sort((a, b) => b.roastDate.compareTo(a.roastDate));
      final encoded = jsonEncode(
        sorted.map((bean) => bean.toJson()).toList(growable: false),
      );
      final saved = await prefs.setString(beansStorageKey, encoded);
      if (!saved) {
        return const Failure<List<CoffeeBeanModel>>(
          AppFailure('Çekirdek kileri yerel depolamaya yazılamadı.'),
        );
      }
      await prefs.setBool(seededStorageKey, true);
      return Success<List<CoffeeBeanModel>>(
        List<CoffeeBeanModel>.unmodifiable(sorted),
      );
    } catch (error) {
      return Failure<List<CoffeeBeanModel>>(
        AppFailure('Çekirdek kileri kaydedilemedi: $error'),
      );
    }
  }
}
