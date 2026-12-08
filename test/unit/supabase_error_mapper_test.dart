import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import 'package:vibora/core/errors/app_exception.dart';
import 'package:vibora/core/network/supabase_error_mapper.dart';

void main() {
  group('SupabaseErrorMapper', () {
    test('returns existing AppException unchanged', () {
      const original = ConfigException('Missing config', code: 'env_missing');

      final mapped = SupabaseErrorMapper.map(original);

      expect(identical(mapped, original), isTrue);
    });

    test('maps PostgrestException codes safely without leaking schema', () {
      const notFound = supabase.PostgrestException(
        message: 'JSON object requested, multiple (or no) rows returned',
        code: 'PGRST116',
        details: 'public.stations query failed',
      );
      final mappedNotFound = SupabaseErrorMapper.map(notFound);
      expect(mappedNotFound, isA<NetworkException>());
      expect((mappedNotFound as NetworkException).statusCode, 404);
      expect(mappedNotFound.isRetryable, isFalse);
      expect(mappedNotFound.message.contains('public.stations'), isFalse);

      const tablePrivilegeErr = supabase.PostgrestException(
        message: 'permission denied for table stations',
        code: '42501',
      );
      final mappedTablePriv = SupabaseErrorMapper.map(tablePrivilegeErr);
      expect(mappedTablePriv, isA<NetworkException>());
      expect(mappedTablePriv.isRetryable, isTrue);
      expect(mappedTablePriv.message.contains('stations'), isFalse);

      const rlsPermissionErr = supabase.PostgrestException(
        message: 'new row violates row-level security policy for saved_cafes',
        code: '42501',
      );
      final mappedRls = SupabaseErrorMapper.map(rlsPermissionErr);
      expect(mappedRls, isA<AuthException>());
      expect(mappedRls.message.contains('saved_cafes'), isFalse);

      const jwt = supabase.PostgrestException(
        message: 'JWT expired for bearer token eyJhbGciOi',
        code: 'PGRST301',
      );
      final mappedJwt = SupabaseErrorMapper.map(jwt);
      expect(mappedJwt, isA<AuthException>());
      expect(mappedJwt.message.contains('eyJhbGciOi'), isFalse);
    });

    test('maps Supabase AuthException without exposing raw token data', () {
      const rateLimited = supabase.AuthException(
        'Email rate limit exceeded for token abc',
        statusCode: '429',
      );
      final mapped = SupabaseErrorMapper.map(rateLimited);

      expect(mapped, isA<AuthException>());
      expect(mapped.isRetryable, isTrue);
      expect(mapped.message.contains('token abc'), isFalse);
    });

    test(
      'maps SocketException and TimeoutException as retryable network errors',
      () {
        const socketErr = SocketException(
          'Failed host lookup: vpsozhwqybjrmcqmwrah.supabase.co',
        );
        final mappedSocket = SupabaseErrorMapper.map(socketErr);
        expect(mappedSocket, isA<NetworkException>());
        expect(mappedSocket.code, 'network_unreachable');
        expect(mappedSocket.isRetryable, isTrue);
        expect(mappedSocket.message.contains('supabase.co'), isFalse);

        final timeoutErr = TimeoutException('Timed out after 10s');
        final mappedTimeout = SupabaseErrorMapper.map(timeoutErr);
        expect(mappedTimeout, isA<NetworkException>());
        expect(mappedTimeout.code, 'timeout');
        expect(mappedTimeout.isRetryable, isTrue);
      },
    );

    test('maps FormatException to DataFormatException', () {
      const formatErr = FormatException('Unexpected character in JSON body');
      final mapped = SupabaseErrorMapper.map(formatErr);

      expect(mapped, isA<DataFormatException>());
      expect(mapped.code, 'invalid_format');
    });

    test('redacts sensitive URLs, keys, and tokens from unknown errors', () {
      final sensitiveError = Exception(
        'Request to https://vpsozhwqybjrmcqmwrah.supabase.co?apikey=sb_secret_xyz failed',
      );
      final mapped = SupabaseErrorMapper.map(sensitiveError);

      expect(mapped, isA<NetworkException>());
      expect(mapped.message.contains('sb_secret_xyz'), isFalse);
      expect(mapped.message.contains('vpsozhwqybjrmcqmwrah'), isFalse);
      expect(mapped.message.contains('https://'), isFalse);
    });
  });
}
