import '../error/failures.dart';

/// نوع نتيجة موحد (Pure Dart بدون الحاجة لحزم خارجية مثل dartz).
/// يمكن للـ Repositories و UseCases إرجاع [Result<T>] بنمط آمن تماماً مع Dart 3 sealed classes.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is ErrorResult<T>;

  R fold<R>({
    required R Function(Failure failure) onFailure,
    required R Function(T data) onSuccess,
  }) {
    return switch (this) {
      Success<T>(:final T data) => onSuccess(data),
      ErrorResult<T>(:final Failure failure) => onFailure(failure),
    };
  }
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class ErrorResult<T> extends Result<T> {
  const ErrorResult(this.failure);
  final Failure failure;
}

/// عقد موحد لجميع حالات الاستخدام (UseCases) في طبقة Domain.
abstract interface class UseCase<T, Params> {
  Future<Result<T>> call(Params params);
}

/// عقد موحد للـ UseCases التي تُرجع Stream لحظي (مثل Live Queue و Chat).
abstract interface class StreamUseCase<T, Params> {
  Stream<Result<T>> call(Params params);
}

final class NoParams {
  const NoParams();
}
