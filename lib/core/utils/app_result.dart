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

  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(String message) onFailure,
  }) {
    return switch (this) {
      ResultSuccess(:final data) => onSuccess(data),
      ResultFailure(:final message) => onFailure(message),
    };
  }

  AppResult<R> map<R>(R Function(T data) transform) {
    return switch (this) {
      ResultSuccess(:final data) => AppResult<R>.success(transform(data)),
      ResultFailure(:final message) => AppResult<R>.failure(message),
    };
  }

  AppResult<T> onFailure(void Function(String message) callback) {
    if (this case ResultFailure(:final message)) {
      callback(message);
    }
    return this;
  }
}
