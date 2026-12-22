import 'package:equatable/equatable.dart';

/// Uygulama genelinde hata bilgisini temsil eden degismez sinif.
final class AppFailure extends Equatable {
  const AppFailure(this.message);

  /// Kullaniciya veya ust katmana iletilecek aciklayici hata mesaji.
  final String message;

  @override
  List<Object?> get props => [message];

  @override
  String toString() => 'AppFailure($message)';
}

/// Asenkron ve hata uretebilen islemlerin sonucunu tip guvenli olarak sarar.
sealed class Result<T> {
  const Result();
}

/// Islemin basariyla tamamlandigini ve [data] tasidigini belirtir.
final class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;
}

/// Islemin [failure] ile sonuclandigini belirtir.
final class Failure<T> extends Result<T> {
  const Failure(this.failure);

  final AppFailure failure;
}
