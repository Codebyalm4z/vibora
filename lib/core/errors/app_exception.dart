/// Base exception type for structured domain and infrastructure failures.
sealed class AppException implements Exception {
  const AppException(
    this.message, {
    this.code,
    this.isRetryable = true,
    this.cause,
  });

  final String message;
  final String? code;
  final bool isRetryable;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

/// Raised when required environment configuration is missing or invalid.
final class ConfigException extends AppException {
  const ConfigException(
    super.message, {
    super.code,
    super.isRetryable = false,
    super.cause,
  });
}

/// Raised when network or backend communication fails.
final class NetworkException extends AppException {
  const NetworkException(
    super.message, {
    super.code,
    super.isRetryable = true,
    this.statusCode,
    super.cause,
  });

  final int? statusCode;
}

/// Raised when backend or JSON payloads fail validation or parsing.
final class DataFormatException extends AppException {
  const DataFormatException(
    super.message, {
    super.code,
    super.isRetryable = false,
    super.cause,
  });
}

/// Raised when device location services or permissions are unavailable.
final class LocationException extends AppException {
  const LocationException(
    super.message, {
    super.code,
    super.isRetryable = true,
    super.cause,
  });
}

/// Raised when authentication or session operations fail.
final class AuthException extends AppException {
  const AuthException(
    super.message, {
    super.code,
    super.isRetryable = false,
    super.cause,
  });
}
