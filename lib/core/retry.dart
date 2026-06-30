import 'result.dart';

Future<Result<T>> withRetry<T>(
  Future<Result<T>> Function() operation, {
  int maxRetries = 3,
}) async {
  for (int attempt = 0; attempt <= maxRetries; attempt++) {
    final result = await operation();
    if (result is Success) return result;

    final error = (result as Failure).error;

    if (error == SheetsError.authFailed || error == SheetsError.notFound) {
      return result;
    }

    if (attempt == maxRetries) return result;

    await Future.delayed(Duration(seconds: 1 << attempt));
  }
  return const Failure(SheetsError.unknown);
}
