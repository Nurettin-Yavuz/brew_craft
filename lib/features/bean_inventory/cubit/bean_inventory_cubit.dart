import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/result.dart';
import '../data/bean_inventory_repository.dart';
import '../models/coffee_bean_model.dart';
import 'bean_inventory_state.dart';

/// Cekirdek kileri CRUD islemlerini, gramaj tuketimini ve stok filtresini yonetir.
final class BeanInventoryCubit extends Cubit<BeanInventoryState> {
  BeanInventoryCubit({required BeanInventoryRepository repository})
    : _repository = repository,
      super(const BeanInventoryState());

  final BeanInventoryRepository _repository;

  /// Yerel depolamadan tum cekirdek paketlerini yukler.
  Future<void> loadBeans() async {
    emit(
      state.copyWith(status: BeanInventoryStatus.loading, clearError: true),
    );
    final result = await _repository.fetchBeans();
    if (isClosed) return;
    switch (result) {
      case Success<List<CoffeeBeanModel>>(:final data):
        emit(
          state.copyWith(
            status: BeanInventoryStatus.loaded,
            beans: data,
            clearError: true,
          ),
        );
      case Failure<List<CoffeeBeanModel>>(:final failure):
        emit(
          state.copyWith(
            status: BeanInventoryStatus.error,
            errorMessage: failure.message,
          ),
        );
    }
  }

  /// Kiler listesine yeni bir cekirdek paketi ekler ve kalici depolamaya yazar.
  Future<void> addBean(CoffeeBeanModel bean) async {
    final normalizedBean = bean.id.trim().isEmpty
        ? bean.copyWith(id: 'bean_${DateTime.now().microsecondsSinceEpoch}')
        : bean;

    final updatedList = <CoffeeBeanModel>[normalizedBean, ...state.beans];
    await _persistBeans(updatedList);
  }

  /// Mevcut bir cekirdek paketini gunceller ve kalici depolamaya yazar.
  Future<void> updateBean(CoffeeBeanModel updatedBean) async {
    final updatedList = state.beans
        .map((bean) => bean.id == updatedBean.id ? updatedBean : bean)
        .toList(growable: false);
    await _persistBeans(updatedList);
  }

  /// Verilen [id] degerine sahip cekirdek paketini siler ve kalici depolamayi gunceller.
  Future<void> deleteBean(String id) async {
    final updatedList = state.beans
        .where((bean) => bean.id != id)
        .toList(growable: false);
    await _persistBeans(updatedList);
  }

  /// Verilen [beanId] paketinin kalan gramajindan [grams] kadar duser (0 altina inmez).
  Future<void> consumeGrams(String beanId, double grams) async {
    if (grams <= 0) {
      return;
    }

    var changed = false;
    final updatedList = state.beans
        .map((bean) {
          if (bean.id != beanId) {
            return bean;
          }
          final nextRemaining = (bean.remainingGrams - grams).clamp(
            0.0,
            bean.totalGrams > 0 ? bean.totalGrams : bean.remainingGrams,
          );
          if (nextRemaining == bean.remainingGrams) {
            return bean;
          }
          changed = true;
          return bean.copyWith(remainingGrams: nextRemaining);
        })
        .toList(growable: false);

    if (!changed) {
      return;
    }
    await _persistBeans(updatedList);
  }

  /// Sadece stokta olan cekirdekleri gosterme filtresini acip kapatir.
  void toggleInStockFilter() {
    emit(state.copyWith(showOnlyInStock: !state.showOnlyInStock));
  }

  Future<void> _persistBeans(List<CoffeeBeanModel> beans) async {
    final result = await _repository.saveAllBeans(beans);
    if (isClosed) return;
    switch (result) {
      case Success<List<CoffeeBeanModel>>(:final data):
        emit(
          state.copyWith(
            status: BeanInventoryStatus.loaded,
            beans: data,
            clearError: true,
          ),
        );
      case Failure<List<CoffeeBeanModel>>(:final failure):
        emit(
          state.copyWith(
            status: BeanInventoryStatus.error,
            errorMessage: failure.message,
          ),
        );
    }
  }
}
