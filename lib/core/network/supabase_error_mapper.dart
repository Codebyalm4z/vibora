import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import 'package:vibora/core/errors/app_exception.dart';
import 'package:vibora/core/network/network_error_classifier_stub.dart'
    if (dart.library.io) 'package:vibora/core/network/network_error_classifier_io.dart';

/// Maps raw Supabase, transport, timeout, and parsing errors into typed
/// [AppException]s with safe user-facing messages.
///
/// Raw credentials, keys, JWTs, URLs, and internal PostgreSQL details are
/// intentionally withheld from [AppException.message].
abstract final class SupabaseErrorMapper {
  static AppException map(Object error, [StackTrace? _]) {
    if (error is AppException) {
      return error;
    }

    if (error is TimeoutException) {
      return NetworkException(
        'The request took too long to respond. Please check your connection and try again.',
        code: 'timeout',
        isRetryable: true,
        cause: error,
      );
    }

    if (error is supabase.PostgrestException) {
      return _mapPostgrest(error);
    }

    if (error is supabase.AuthException) {
      return _mapAuth(error);
    }

    if (error is supabase.StorageException) {
      return _mapStorage(error);
    }

    if (isNetworkIoException(error)) {
      return NetworkException(
        'Unable to connect to VIBORA right now. Please check your internet connection and try again.',
        code: 'network_unreachable',
        isRetryable: true,
        cause: error,
      );
    }

    if (error is FormatException) {
      return DataFormatException(
        'We received an unexpected response format. Please try again.',
        code: 'invalid_format',
        isRetryable: true,
        cause: error,
      );
    }

    final rawLower = error.toString().toLowerCase();
    if (_looksLikeTimeout(rawLower)) {
      return NetworkException(
        'The request timed out. Please try again in a moment.',
        code: 'timeout',
        isRetryable: true,
        cause: error,
      );
    }

    if (_looksLikeConnectivityFailure(rawLower)) {
      return NetworkException(
        'Unable to reach VIBORA right now. Please check your internet connection.',
        code: 'network_unreachable',
        isRetryable: true,
        cause: error,
      );
    }

    return NetworkException(
      'Something went wrong while loading VIBORA data. Please try again.',
      code: 'unknown',
      isRetryable: true,
      cause: error,
    );
  }

  /// Convenience helper returning a safe user-facing error message.
  static String toUserMessage(Object error) => map(error).message;

  static AppException _mapPostgrest(supabase.PostgrestException error) {
    final code = error.code?.trim();
    final lowerMessage = error.message.toLowerCase();

    if (code == 'PGRST116') {
      return NetworkException(
        'The requested cafe or neighbourhood entry could not be found.',
        code: code,
        statusCode: 404,
        isRetryable: false,
        cause: error,
      );
    }

    if (code == 'PGRST301' ||
        code == 'PGRST302' ||
        lowerMessage.contains('jwt') ||
        lowerMessage.contains('unauthorized')) {
      return AuthException(
        'Your session could not be verified. Please sign in again.',
        code: code,
        isRetryable: false,
        cause: error,
      );
    }

    if (code == '42501' || lowerMessage.contains('permission denied')) {
      final isSchemaOrTablePrivilegeError =
          lowerMessage.contains('permission denied for table') ||
          lowerMessage.contains('permission denied for relation') ||
          lowerMessage.contains('permission denied for view') ||
          lowerMessage.contains('permission denied for schema') ||
          lowerMessage.contains('permission denied for function');

      if (isSchemaOrTablePrivilegeError) {
        return NetworkException(
          'VIBORA could not read public data due to a server permission configuration. Please try again shortly.',
          code: code,
          statusCode: 503,
          isRetryable: true,
          cause: error,
        );
      }

      return AuthException(
        'You do not have permission to access this action.',
        code: code,
        isRetryable: false,
        cause: error,
      );
    }

    if (code == '57014' || code == 'PGRST003') {
      return NetworkException(
        'The server took too long to answer. Please try again.',
        code: code,
        statusCode: 504,
        isRetryable: true,
        cause: error,
      );
    }

    if (code == '23505') {
      return NetworkException(
        'This item has already been saved or submitted.',
        code: code,
        statusCode: 409,
        isRetryable: false,
        cause: error,
      );
    }

    if (code == '23503' || code == '23514' || code == '22P02') {
      return NetworkException(
        'Some submitted details could not be validated. Please review and try again.',
        code: code,
        statusCode: 400,
        isRetryable: false,
        cause: error,
      );
    }

    return NetworkException(
      'Unable to load data from VIBORA right now. Please try again.',
      code: code,
      isRetryable: true,
      cause: error,
    );
  }

  static AuthException _mapAuth(supabase.AuthException error) {
    final status = int.tryParse(error.statusCode ?? '');
    final lower = error.message.toLowerCase();

    if (status == 429 || lower.contains('rate limit')) {
      return AuthException(
        'Too many attempts. Please wait a moment before trying again.',
        code: error.code ?? error.statusCode,
        isRetryable: true,
        cause: error,
      );
    }

    if (status == 401 || lower.contains('expired') || lower.contains('token')) {
      return AuthException(
        'Your session has expired. Please sign in again.',
        code: error.code ?? error.statusCode,
        isRetryable: false,
        cause: error,
      );
    }

    if (status == 400 || lower.contains('invalid login')) {
      return AuthException(
        'Please check your sign-in details and try again.',
        code: error.code ?? error.statusCode,
        isRetryable: false,
        cause: error,
      );
    }

    return AuthException(
      'Authentication could not be completed right now. Please try again.',
      code: error.code ?? error.statusCode,
      isRetryable: true,
      cause: error,
    );
  }

  static NetworkException _mapStorage(supabase.StorageException error) {
    final status = int.tryParse(error.statusCode ?? '');
    if (status == 404) {
      return NetworkException(
        'This cafe image is currently unavailable.',
        code: 'storage_not_found',
        statusCode: 404,
        isRetryable: false,
        cause: error,
      );
    }
    return NetworkException(
      'Unable to load media right now. Please try again.',
      code: 'storage_error',
      statusCode: status,
      isRetryable: true,
      cause: error,
    );
  }

  static bool _looksLikeTimeout(String lower) {
    return lower.contains('timeoutexception') ||
        lower.contains('timed out') ||
        lower.contains('deadline exceeded');
  }

  static bool _looksLikeConnectivityFailure(String lower) {
    return lower.contains('socketexception') ||
        lower.contains('clientexception') ||
        lower.contains('failed host lookup') ||
        lower.contains('connection refused') ||
        lower.contains('connection reset') ||
        lower.contains('connection closed') ||
        lower.contains('network is unreachable') ||
        lower.contains('xmlhttprequest error');
  }
}
