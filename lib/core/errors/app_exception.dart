/// Base exception type for structured domain and infrastructure failures.
sealed class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

/// Raised when required environment configuration is missing or invalid.
final class ConfigException extends AppException {
  const ConfigException(super.message, {super.cause});
}

/// Raised when network or backend communication fails.
final class NetworkException extends AppException {
  const NetworkException(super.message, {super.cause});
}

/// Raised when device location services or permissions are unavailable.
final class LocationException extends AppException {
  const LocationException(super.message, {super.cause});
}

/// Raised when authentication or session operations fail.
final class AuthException extends AppException {
  const AuthException(super.message, {super.cause});
}
