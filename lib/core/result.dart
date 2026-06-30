enum SheetsError {
  offline,
  authFailed,
  quotaExceeded,
  notFound,
  unknown;

  String get userMessage => switch (this) {
    offline => 'No internet connection. Check your network and try again.',
    authFailed => 'Authentication failed. Please try again.',
    quotaExceeded => 'Too many requests. Wait a moment and try again.',
    notFound => 'Spreadsheet not found. Check your configuration.',
    unknown => 'Something went wrong. Please try again.',
  };
}

sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

final class Failure<T> extends Result<T> {
  final SheetsError error;
  const Failure(this.error);
}
