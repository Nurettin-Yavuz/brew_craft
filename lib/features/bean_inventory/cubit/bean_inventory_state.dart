import 'package:equatable/equatable.dart';

import '../models/coffee_bean_model.dart';

/// Cekirdek kileri verisinin yuklenme durumlari.
enum BeanInventoryStatus { initial, loading, loaded, error }

/// Cekirdek kileri listesini ve stok filtre durumunu tutan durum sinifi.
final class BeanInventoryState extends Equatable {
  const BeanInventoryState({
    this.status = BeanInventoryStatus.initial,
    this.beans = const <CoffeeBeanModel>[],
    this.showOnlyInStock = false,
    this.errorMessage,
  });

  final BeanInventoryStatus status;
  final List<CoffeeBeanModel> beans;
  final bool showOnlyInStock;
  final String? errorMessage;

  /// Aktif stok filtresine gore goruntulenecek cekirdek paketleri.
  List<CoffeeBeanModel> get visibleBeans {
    if (!showOnlyInStock) {
      return beans;
    }
    return beans.where((bean) => !bean.isDepleted).toList(growable: false);
  }

  /// Kilerdeki tum paketlerde kalan toplam kahve gramaji.
  double get totalRemainingGrams =>
      beans.fold<double>(0.0, (sum, bean) => sum + bean.remainingGrams);

  /// Dusuk stok seviyesindeki paket sayisi.
  int get lowStockCount => beans.where((bean) => bean.isLowStock).length;

  BeanInventoryState copyWith({
    BeanInventoryStatus? status,
    List<CoffeeBeanModel>? beans,
    bool? showOnlyInStock,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BeanInventoryState(
      status: status ?? this.status,
      beans: beans ?? this.beans,
      showOnlyInStock: showOnlyInStock ?? this.showOnlyInStock,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, beans, showOnlyInStock, errorMessage];
}
