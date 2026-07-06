/// Lightweight Result type for graceful error handling across layers.
sealed class Result<T> {
  const Result();

  R when<R>({
    required R Function(T value) success,
    required R Function(String message, [Object? error]) failure,
  }) {
    final self = this;
    return switch (self) {
      Success<T>(:final value) => success(value),
      Failure<T>(:final message, :final error) => failure(message, error),
    };
  }

  bool get isSuccess => this is Success<T>;

  T? get valueOrNull =>
      switch (this) { Success<T>(:final value) => value, _ => null };

  String? get errorOrNull =>
      switch (this) { Failure<T>(:final message) => message, _ => null };
}

final class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;
}

final class Failure<T> extends Result<T> {
  const Failure(this.message, [this.error]);
  final String message;
  final Object? error;
}

/// Runs [body] and wraps thrown exceptions into a [Failure].
Future<Result<T>> guard<T>(
  Future<T> Function() body, {
  String? errorMessage,
}) async {
  try {
    return Success(await body());
  } catch (e) {
    return Failure(errorMessage ?? e.toString(), e);
  }
}
