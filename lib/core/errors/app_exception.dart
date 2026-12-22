/// Base typed exception for all data-layer errors in Tutor Finder.
sealed class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

/// Errors from the REST web service (timeouts, socket failures, non-200, bad JSON).
final class NetworkException extends AppException {
  const NetworkException(super.message, {super.cause, this.statusCode});

  final int? statusCode;
}

/// Errors from Firebase Authentication (wrong password, email in use, etc.).
final class AuthFailure extends AppException {
  const AuthFailure(super.message, {super.cause, this.code});

  final String? code;
}

/// Errors from Cloud Firestore, Drift SQLite, or SharedPreferences.
final class StorageException extends AppException {
  const StorageException(super.message, {super.cause});
}
