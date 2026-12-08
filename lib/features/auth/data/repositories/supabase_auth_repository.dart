import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:vibora/core/errors/app_exception.dart' as app_err;
import 'package:vibora/core/network/supabase_error_mapper.dart';
import 'package:vibora/core/utils/json_parse_utils.dart';
import 'package:vibora/features/auth/domain/entities/auth_models.dart';
import 'package:vibora/features/auth/domain/repositories/auth_repository.dart';

/// Remote data source contract wrapping Supabase Auth and `public.profiles`.
abstract interface class AuthRemoteDataSource {
  AuthUserSummary? get currentUser;

  Stream<AuthStateChange> onAuthStateChange();

  Future<SignUpResult> signUpWithEmail({
    required String email,
    required String password,
    String? fullName,
  });

  Future<AuthUserSummary> signInWithEmail({
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<void> resetPasswordForEmail({
    required String email,
    String? redirectTo,
  });

  Future<AuthUserSummary> updateUserPassword({required String newPassword});

  Future<Map<String, dynamic>?> selectOwnProfile(String userId);

  Future<Map<String, dynamic>> upsertOwnProfile({
    required String userId,
    required Map<String, dynamic> fields,
  });

  String? resolveAvatarUrl(String? avatarPath);
}

class _SupabaseClientAuthDataSource implements AuthRemoteDataSource {
  const _SupabaseClientAuthDataSource(this._client);

  final SupabaseClient _client;

  static const String _profileColumns =
      'id, username, display_name, avatar_storage_path, bio, home_station_id, '
      'is_public, created_at, updated_at';

  AuthUserSummary? _mapUser(User? user) {
    if (user == null) {
      return null;
    }
    final metadata = user.userMetadata;
    final fullName = JsonParseUtils.asNullableString(
      metadata?['display_name'] ?? metadata?['full_name'],
    );
    return AuthUserSummary(
      id: user.id,
      email: user.email ?? '',
      displayName: fullName,
      createdAtIso: JsonParseUtils.asDateLabel(user.createdAt),
    );
  }

  @override
  AuthUserSummary? get currentUser => _mapUser(_client.auth.currentUser);

  @override
  Stream<AuthStateChange> onAuthStateChange() {
    return _client.auth.onAuthStateChange.map((authState) {
      final mappedUser = _mapUser(authState.session?.user);
      final status = switch (authState.event) {
        AuthChangeEvent.passwordRecovery => AppAuthStatus.passwordRecovery,
        AuthChangeEvent.signedOut => AppAuthStatus.unauthenticated,
        _ =>
          mappedUser != null
              ? AppAuthStatus.authenticated
              : AppAuthStatus.unauthenticated,
      };
      return AuthStateChange(status: status, user: mappedUser);
    });
  }

  @override
  Future<SignUpResult> signUpWithEmail({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final trimmedName = JsonParseUtils.asNullableString(fullName);
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: trimmedName != null
          ? <String, dynamic>{'display_name': trimmedName}
          : null,
    );

    final mappedUser = _mapUser(response.user);
    return SignUpResult(
      user: mappedUser,
      requiresEmailConfirmation: response.session == null,
    );
  }

  @override
  Future<AuthUserSummary> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    final mapped = _mapUser(response.user ?? response.session?.user);
    if (mapped == null) {
      throw const app_err.AuthException(
        'Could not restore user details for this session. Please try again.',
        code: 'missing_user',
      );
    }
    return mapped;
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  @override
  Future<void> resetPasswordForEmail({
    required String email,
    String? redirectTo,
  }) async {
    await _client.auth.resetPasswordForEmail(email, redirectTo: redirectTo);
  }

  @override
  Future<AuthUserSummary> updateUserPassword({
    required String newPassword,
  }) async {
    final response = await _client.auth.updateUser(
      UserAttributes(password: newPassword),
    );
    final mapped = _mapUser(response.user) ?? currentUser;
    if (mapped == null) {
      throw const app_err.AuthException(
        'Your session expired while updating your password. Please sign in again.',
        code: 'session_expired',
      );
    }
    return mapped;
  }

  @override
  Future<Map<String, dynamic>?> selectOwnProfile(String userId) async {
    final row = await _client
        .from('profiles')
        .select(_profileColumns)
        .eq('id', userId)
        .maybeSingle();

    return JsonParseUtils.asMap(row);
  }

  @override
  Future<Map<String, dynamic>> upsertOwnProfile({
    required String userId,
    required Map<String, dynamic> fields,
  }) async {
    final payload = <String, dynamic>{'id': userId, ...fields};
    final row = await _client
        .from('profiles')
        .upsert(payload, onConflict: 'id')
        .select(_profileColumns)
        .single();

    final mapped = JsonParseUtils.asMap(row);
    if (mapped == null) {
      throw const app_err.DataFormatException(
        'Profile update succeeded, but the response format was invalid.',
      );
    }
    return mapped;
  }

  @override
  String? resolveAvatarUrl(String? avatarPath) {
    final trimmed = JsonParseUtils.asNullableString(avatarPath);
    if (trimmed == null) {
      return null;
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return _client.storage.from('avatars').getPublicUrl(trimmed);
  }
}

/// Live Supabase implementation of [AuthRepository].
///
/// Validates inputs cleanly, maps all errors through [SupabaseErrorMapper],
/// never writes privileged profile columns (`role`), and leaves all RLS
/// policies intact.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository({
    SupabaseClient? client,
    AuthRemoteDataSource? remoteDataSource,
  }) : assert(
         client != null || remoteDataSource != null,
         'Either client or remoteDataSource must be provided.',
       ),
       _remoteDataSource =
           remoteDataSource ?? _SupabaseClientAuthDataSource(client!);

  final AuthRemoteDataSource _remoteDataSource;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _usernamePattern = RegExp(r'^[a-z0-9_]{3,30}$');

  @override
  AuthUserSummary? get currentUser => _remoteDataSource.currentUser;

  @override
  Stream<AuthStateChange> watchAuthChanges() {
    return Stream<AuthStateChange>.multi((controller) {
      final initialUser = _remoteDataSource.currentUser;
      controller.add(
        AuthStateChange(
          status: initialUser != null
              ? AppAuthStatus.authenticated
              : AppAuthStatus.unauthenticated,
          user: initialUser,
        ),
      );
      final sub = _remoteDataSource.onAuthStateChange().listen(
        controller.add,
        onError: controller.addError,
      );
      controller.onCancel = sub.cancel;
    });
  }

  @override
  Future<SignUpResult> signUpWithEmail({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (!_emailPattern.hasMatch(normalizedEmail)) {
      throw const app_err.AuthException(
        'Please enter a valid email address.',
        code: 'invalid_email',
      );
    }
    if (password.length < 6) {
      throw const app_err.AuthException(
        'Password must be at least 6 characters long.',
        code: 'weak_password',
      );
    }

    try {
      return await _remoteDataSource.signUpWithEmail(
        email: normalizedEmail,
        password: password,
        fullName: fullName,
      );
    } catch (error, stackTrace) {
      throw SupabaseErrorMapper.map(error, stackTrace);
    }
  }

  @override
  Future<AuthUserSummary> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (!_emailPattern.hasMatch(normalizedEmail)) {
      throw const app_err.AuthException(
        'Please enter a valid email address.',
        code: 'invalid_email',
      );
    }
    if (password.isEmpty) {
      throw const app_err.AuthException(
        'Please enter your password.',
        code: 'missing_password',
      );
    }

    try {
      return await _remoteDataSource.signInWithEmail(
        email: normalizedEmail,
        password: password,
      );
    } catch (error, stackTrace) {
      throw SupabaseErrorMapper.map(error, stackTrace);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _remoteDataSource.signOut();
    } catch (error, stackTrace) {
      throw SupabaseErrorMapper.map(error, stackTrace);
    }
  }

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
    String? redirectTo,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (!_emailPattern.hasMatch(normalizedEmail)) {
      throw const app_err.AuthException(
        'Please enter a valid email address.',
        code: 'invalid_email',
      );
    }

    try {
      await _remoteDataSource.resetPasswordForEmail(
        email: normalizedEmail,
        redirectTo: redirectTo,
      );
    } catch (error, stackTrace) {
      throw SupabaseErrorMapper.map(error, stackTrace);
    }
  }

  @override
  Future<AuthUserSummary> updatePassword({required String newPassword}) async {
    if (newPassword.length < 6) {
      throw const app_err.AuthException(
        'New password must be at least 6 characters long.',
        code: 'weak_password',
      );
    }

    try {
      return await _remoteDataSource.updateUserPassword(
        newPassword: newPassword,
      );
    } catch (error, stackTrace) {
      throw SupabaseErrorMapper.map(error, stackTrace);
    }
  }

  @override
  Future<UserProfile?> fetchOwnProfile() async {
    final user = _remoteDataSource.currentUser;
    if (user == null) {
      return null;
    }

    try {
      final row = await _remoteDataSource.selectOwnProfile(user.id);
      if (row == null) {
        return UserProfile(
          id: user.id,
          email: user.email,
          displayName: user.displayName,
          createdAtIso: user.createdAtIso,
        );
      }

      return UserProfile.fromSupabaseJson(
        row,
        email: user.email,
        resolvedAvatarUrl: _remoteDataSource.resolveAvatarUrl(
          JsonParseUtils.asNullableString(row['avatar_storage_path']),
        ),
      );
    } catch (error, stackTrace) {
      throw SupabaseErrorMapper.map(error, stackTrace);
    }
  }

  @override
  Future<UserProfile> updateOwnProfile({
    String? displayName,
    String? username,
    String? avatarUrl,
    String? bio,
    bool? isPublic,
  }) async {
    final user = _remoteDataSource.currentUser;
    if (user == null) {
      throw const app_err.AuthException(
        'Your session has expired. Please sign in to update your profile.',
        code: 'session_expired',
      );
    }

    final normalizedUsername = JsonParseUtils.asNullableString(
      username?.toLowerCase(),
    );
    if (normalizedUsername != null &&
        !_usernamePattern.hasMatch(normalizedUsername)) {
      throw const app_err.AuthException(
        'Username must be 3–30 characters using lowercase letters, numbers, or underscores.',
        code: 'invalid_username',
      );
    }

    final normalizedAvatar = JsonParseUtils.asNullableString(avatarUrl);
    if (normalizedAvatar != null &&
        !normalizedAvatar.startsWith('http://') &&
        !normalizedAvatar.startsWith('https://')) {
      throw const app_err.AuthException(
        'Profile photo URL must start with http:// or https://.',
        code: 'invalid_avatar_url',
      );
    }

    final fields = <String, dynamic>{
      if (displayName != null)
        'display_name': JsonParseUtils.asNullableString(displayName),
      if (username != null) 'username': normalizedUsername,
      if (avatarUrl != null) 'avatar_storage_path': normalizedAvatar,
      if (bio != null) 'bio': JsonParseUtils.asNullableString(bio),
      'is_public': ?isPublic,
    };

    try {
      final row = await _remoteDataSource.upsertOwnProfile(
        userId: user.id,
        fields: fields,
      );

      return UserProfile.fromSupabaseJson(
        row,
        email: user.email,
        resolvedAvatarUrl: _remoteDataSource.resolveAvatarUrl(
          JsonParseUtils.asNullableString(row['avatar_storage_path']),
        ),
      );
    } catch (error, stackTrace) {
      throw SupabaseErrorMapper.map(error, stackTrace);
    }
  }
}
