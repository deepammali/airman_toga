/// Base application exception
class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, {this.code});

  @override
  String toString() => 'AppException: $message (code: $code)';
}

/// Thrown when a network/API call fails
class NetworkException extends AppException {
  final int? statusCode;

  const NetworkException(super.message, {super.code, this.statusCode});

  factory NetworkException.timeout() =>
      const NetworkException('Request timed out. Please try again.', code: 'TIMEOUT');

  factory NetworkException.noConnection() =>
      const NetworkException('No internet connection.', code: 'NO_CONNECTION');

  factory NetworkException.serverError([String? detail]) =>
      NetworkException(detail ?? 'Server error. Please try again later.', code: 'SERVER_ERROR');

  @override
  String toString() => 'NetworkException[$statusCode]: $message';
}

/// Thrown when auth fails or session expires
class AuthException extends AppException {
  const AuthException(super.message, {super.code});

  factory AuthException.invalidCredentials() =>
      const AuthException('Invalid credentials.', code: 'INVALID_CREDENTIALS');

  factory AuthException.sessionExpired() =>
      const AuthException('Session expired. Please log in again.', code: 'SESSION_EXPIRED');
}

/// Thrown when local storage operations fail
class StorageException extends AppException {
  const StorageException(super.message, {super.code});

  factory StorageException.writeFailed([String? detail]) =>
      StorageException(detail ?? 'Failed to save data locally.', code: 'WRITE_FAILED');

  factory StorageException.readFailed([String? detail]) =>
      StorageException(detail ?? 'Failed to read local data.', code: 'READ_FAILED');
}

/// Thrown when sync fails
class SyncException extends AppException {
  const SyncException(super.message, {super.code});

  factory SyncException.failed([String? detail]) =>
      SyncException(detail ?? 'Sync failed. Data saved locally.', code: 'SYNC_FAILED');
}
