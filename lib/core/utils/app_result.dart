sealed class AppResult<T> {
  const AppResult();

  const factory AppResult.success(T data) = ResultSuccess<T>;
  const factory AppResult.failure(String message) = ResultFailure<T>;
}

class ResultSuccess<T> extends AppResult<T> {
  const ResultSuccess(this.data);

  final T data;
}

class ResultFailure<T> extends AppResult<T> {
  const ResultFailure(this.message);

  final String message;
}

extension AppResultX<T> on AppResult<T> {
  bool get isSuccess => this is ResultSuccess<T>;
  bool get isFailure => this is ResultFailure<T>;
  T? get dataOrNull => switch (this) {
    ResultSuccess(:final data) => data,
    ResultFailure() => null,
  };
  String? get errorOrNull => switch (this) {
    ResultSuccess() => null,
    ResultFailure(:final message) => message,
  };
}
