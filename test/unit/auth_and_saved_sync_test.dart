import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import 'package:vibora/app/config/app_env.dart';
import 'package:vibora/core/errors/app_exception.dart' as app_err;
import 'package:vibora/features/auth/data/repositories/demo_auth_repository.dart';
import 'package:vibora/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:vibora/features/auth/domain/entities/auth_models.dart';
import 'package:vibora/features/auth/presentation/providers/auth_providers.dart';
import 'package:vibora/features/explore/presentation/providers/discovery_providers.dart';
import 'package:vibora/features/saved/data/repositories/supabase_saved_cafes_repository.dart';
import 'package:vibora/features/saved/presentation/providers/saved_cafes_provider.dart';

class FakeAuthRemoteDataSource implements AuthRemoteDataSource {
  FakeAuthRemoteDataSource({AuthUserSummary? initialUser})
    : _user = initialUser;

  final StreamController<AuthStateChange> _controller =
      StreamController<AuthStateChange>.broadcast();

  AuthUserSummary? _user;
  final Map<String, Map<String, dynamic>> profiles =
      <String, Map<String, dynamic>>{};

  bool requireEmailConfirmationOnSignUp = false;
  Object? errorToThrow;
  String? lastPasswordResetEmail;
  String? lastUpdatedPassword;

  @override
  AuthUserSummary? get currentUser => _user;

  @override
  Stream<AuthStateChange> onAuthStateChange() => _controller.stream;

  void emitAuthEvent(AppAuthStatus status, AuthUserSummary? user) {
    _user = user;
    _controller.add(AuthStateChange(status: status, user: user));
  }

  @override
  Future<SignUpResult> signUpWithEmail({
    required String email,
    required String password,
    String? fullName,
  }) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    final newUser = AuthUserSummary(
      id: 'user-new-1',
      email: email,
      displayName: fullName,
      createdAtIso: '2026-12-08',
    );
    profiles[newUser.id] = <String, dynamic>{
      'id': newUser.id,
      'display_name': fullName,
      'username': null,
      'avatar_storage_path': null,
      'bio': null,
      'is_public': false,
      'created_at': '2026-12-08T10:00:00Z',
      'updated_at': '2026-12-08T10:00:00Z',
    };
    if (requireEmailConfirmationOnSignUp) {
      return SignUpResult(user: newUser, requiresEmailConfirmation: true);
    }
    emitAuthEvent(AppAuthStatus.authenticated, newUser);
    return SignUpResult(user: newUser, requiresEmailConfirmation: false);
  }

  @override
  Future<AuthUserSummary> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    final user = AuthUserSummary(
      id: 'user-1',
      email: email,
      displayName: 'Aarav Kulkarni',
      createdAtIso: '2026-12-01',
    );
    profiles.putIfAbsent(
      user.id,
      () => <String, dynamic>{
        'id': user.id,
        'display_name': 'Aarav Kulkarni',
        'username': 'aarav_k',
        'avatar_storage_path': 'avatars/aarav.png',
        'bio': 'Filter coffee in Fort',
        'is_public': true,
        'created_at': '2026-12-01T08:00:00Z',
        'updated_at': '2026-12-01T08:00:00Z',
      },
    );
    emitAuthEvent(AppAuthStatus.authenticated, user);
    return user;
  }

  @override
  Future<void> signOut() async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    emitAuthEvent(AppAuthStatus.unauthenticated, null);
  }

  @override
  Future<void> resetPasswordForEmail({
    required String email,
    String? redirectTo,
  }) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    lastPasswordResetEmail = email;
  }

  @override
  Future<AuthUserSummary> updateUserPassword({
    required String newPassword,
  }) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    lastUpdatedPassword = newPassword;
    return _user!;
  }

  @override
  Future<Map<String, dynamic>?> selectOwnProfile(String userId) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return profiles[userId];
  }

  @override
  Future<Map<String, dynamic>> upsertOwnProfile({
    required String userId,
    required Map<String, dynamic> fields,
  }) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    final existing =
        profiles[userId] ??
        <String, dynamic>{'id': userId, 'created_at': '2026-12-08T00:00:00Z'};
    final updated = <String, dynamic>{
      ...existing,
      ...fields,
      'updated_at': '2026-12-08T12:00:00Z',
    };
    profiles[userId] = updated;
    return updated;
  }

  @override
  String? resolveAvatarUrl(String? avatarPath) {
    if (avatarPath == null || avatarPath.isEmpty) {
      return null;
    }
    if (avatarPath.startsWith('http://') || avatarPath.startsWith('https://')) {
      return avatarPath;
    }
    return 'https://example.supabase.co/storage/v1/object/public/$avatarPath';
  }

  void dispose() {
    unawaited(_controller.close());
  }
}

class FakeSyncedSavedDataSource implements SavedCafesRemoteDataSource {
  FakeSyncedSavedDataSource(
    this._authDataSource, {
    Map<String, Set<String>>? byUser,
  }) : _byUser = byUser ?? <String, Set<String>>{};

  final FakeAuthRemoteDataSource _authDataSource;
  final Map<String, Set<String>> _byUser;

  @override
  String? get currentUserId => _authDataSource.currentUser?.id;

  @override
  Future<Set<String>> selectSavedCafeIds(String userId) async {
    return Set<String>.from(_byUser[userId] ?? const <String>{});
  }

  @override
  Future<void> upsertSavedCafe({
    required String userId,
    required String cafeId,
  }) async {
    _byUser.putIfAbsent(userId, () => <String>{}).add(cafeId);
  }

  @override
  Future<void> deleteSavedCafe({
    required String userId,
    required String cafeId,
  }) async {
    _byUser[userId]?.remove(cafeId);
  }
}

void main() {
  const configuredEnv = AppEnv(
    environment: AppEnvironment.development,
    supabaseUrl: 'https://vpsozhwqybjrmcqmwrah.supabase.co',
    supabaseAnonKey: 'public-anon-key-placeholder-for-test',
  );

  group('SupabaseAuthRepository', () {
    test('validates inputs, supports signup with confirmation, login, reset, and profile updates', () async {
      final ds = FakeAuthRemoteDataSource();
      addTearDown(ds.dispose);
      final repo = SupabaseAuthRepository(remoteDataSource: ds);

      // Validation errors never hit remote backend.
      await expectLater(
        repo.signUpWithEmail(email: 'bad-email', password: 'secret'),
        throwsA(isA<app_err.AuthException>()),
      );
      await expectLater(
        repo.signUpWithEmail(email: 'a@b.com', password: '123'),
        throwsA(isA<app_err.AuthException>()),
      );

      // Signup with confirmation required preserves pending confirmation status.
      ds.requireEmailConfirmationOnSignUp = true;
      final confirmRes = await repo.signUpWithEmail(
        email: 'Aarav@Example.com',
        password: 'password123',
        fullName: 'Aarav Kulkarni',
      );
      expect(confirmRes.requiresEmailConfirmation, isTrue);
      expect(repo.currentUser, isNull);

      // Login activates user & loads `public.profiles`.
      final user = await repo.signInWithEmail(
        email: 'aarav@example.com',
        password: 'password123',
      );
      expect(user.id, 'user-1');

      final profile = await repo.fetchOwnProfile();
      expect(profile?.displayName, 'Aarav Kulkarni');
      expect(profile?.username, 'aarav_k');
      expect(
        profile?.avatarUrl,
        'https://example.supabase.co/storage/v1/object/public/avatars/aarav.png',
      );
      expect(profile?.createdAtIso, '2026-12-01');

      // Username constraint check rejects invalid characters.
      await expectLater(
        repo.updateOwnProfile(username: 'Bad Name!'),
        throwsA(isA<app_err.AuthException>()),
      );

      final updated = await repo.updateOwnProfile(
        displayName: 'Aarav K.',
        username: 'aarav_mumbai',
        avatarUrl: 'https://cdn.example.com/photo.jpg',
        isPublic: true,
      );
      expect(updated.displayName, 'Aarav K.');
      expect(updated.username, 'aarav_mumbai');
      expect(updated.avatarUrl, 'https://cdn.example.com/photo.jpg');

      // Forgot & reset password.
      await repo.sendPasswordResetEmail(email: 'aarav@example.com');
      expect(ds.lastPasswordResetEmail, 'aarav@example.com');
      await repo.updatePassword(newPassword: 'newpassword456');
      expect(ds.lastUpdatedPassword, 'newpassword456');

      // Logout clears user.
      await repo.signOut();
      expect(repo.currentUser, isNull);
    });

    test('maps Supabase AuthException and SocketException safely', () async {
      final ds = FakeAuthRemoteDataSource()
        ..errorToThrow = const supabase.AuthException(
          'Invalid login credentials',
          statusCode: '400',
        );
      addTearDown(ds.dispose);
      final repo = SupabaseAuthRepository(remoteDataSource: ds);

      await expectLater(
        repo.signInWithEmail(email: 'a@b.com', password: 'wrong'),
        throwsA(isA<app_err.AuthException>()),
      );

      ds.errorToThrow = const SocketException('Offline');
      await expectLater(
        repo.signInWithEmail(email: 'a@b.com', password: 'password123'),
        throwsA(isA<app_err.NetworkException>()),
      );
    });

    test('unconfigured mode selects DemoAuthRepository', () {
      final container = ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(
            const AppEnv(
              environment: AppEnvironment.development,
              supabaseUrl: 'https://your-project-ref.supabase.co',
              supabaseAnonKey: 'your-supabase-anon-public-key',
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(authRepositoryProvider), isA<DemoAuthRepository>());
      expect(container.read(currentAuthUserProvider), isNull);
    });
  });

  group('Session Restoration & Guest-to-User Saved Cafes Migration', () {
    const cafeUuid1 = '00000000-0000-0000-0000-000000000101';
    const cafeUuid2 = '00000000-0000-0000-0000-000000000102';
    const cafeUuidExistingCloud = '00000000-0000-0000-0000-000000000199';

    test(
      'restores persistent session on startup and loads cloud saved cafes',
      () async {
        const existingSessionUser = AuthUserSummary(
          id: 'user-1',
          email: 'aarav@example.com',
          displayName: 'Aarav Kulkarni',
        );
        final authDs = FakeAuthRemoteDataSource(
          initialUser: existingSessionUser,
        );
        addTearDown(authDs.dispose);
        final savedDs = FakeSyncedSavedDataSource(
          authDs,
          byUser: <String, Set<String>>{
            'user-1': <String>{cafeUuidExistingCloud},
          },
        );

        final container = ProviderContainer(
          overrides: [
            appEnvProvider.overrideWithValue(configuredEnv),
            authRepositoryProvider.overrideWithValue(
              SupabaseAuthRepository(remoteDataSource: authDs),
            ),
            savedCafesRepositoryProvider.overrideWithValue(
              SupabaseSavedCafesRepository(remoteDataSource: savedDs),
            ),
          ],
        );
        addTearDown(container.dispose);

        final authSub = container.listen(authStateStreamProvider, (_, _) {});
        final savedSub = container.listen(savedCafeIdsProvider, (_, _) {});
        addTearDown(() {
          authSub.close();
          savedSub.close();
        });

        final initialAuth = await container.read(
          authStateStreamProvider.future,
        );
        expect(initialAuth.status, AppAuthStatus.authenticated);
        expect(container.read(currentAuthUserProvider)?.id, 'user-1');

        container.read(savedCafeIdsProvider);
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);

        expect(container.read(savedCafeIdsProvider), <String>{
          cafeUuidExistingCloud,
        });
      },
    );

    test(
      'migrates guest bookmarks into Supabase on login and wipes on logout',
      () async {
        final authDs = FakeAuthRemoteDataSource();
        addTearDown(authDs.dispose);
        final savedDs = FakeSyncedSavedDataSource(
          authDs,
          byUser: <String, Set<String>>{
            'user-1': <String>{cafeUuidExistingCloud},
          },
        );
        final authRepo = SupabaseAuthRepository(remoteDataSource: authDs);
        final savedRepo = SupabaseSavedCafesRepository(
          remoteDataSource: savedDs,
        );

        final container = ProviderContainer(
          overrides: [
            appEnvProvider.overrideWithValue(configuredEnv),
            authRepositoryProvider.overrideWithValue(authRepo),
            savedCafesRepositoryProvider.overrideWithValue(savedRepo),
          ],
        );
        addTearDown(container.dispose);

        // Keep providers mounted cleanly across async auth transitions.
        container.listen(authStateStreamProvider, (_, _) {});
        container.listen(savedCafeIdsProvider, (_, _) {});

        await Future<void>.delayed(Duration.zero);
        expect(container.read(currentAuthUserProvider), isNull);

        // Guest saves two cafes in session before logging in.
        container.read(savedCafeIdsProvider.notifier).add(cafeUuid1);
        container.read(savedCafeIdsProvider.notifier).add(cafeUuid2);
        expect(container.read(savedCafeIdsProvider), <String>{
          cafeUuid1,
          cafeUuid2,
        });

        // Sign in -> guest bookmarks must merge into cloud saved_cafes!
        await authRepo.signInWithEmail(
          email: 'aarav@example.com',
          password: 'password123',
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(container.read(currentAuthUserProvider)?.id, 'user-1');
        expect(container.read(savedCafeIdsProvider), <String>{
          cafeUuid1,
          cafeUuid2,
          cafeUuidExistingCloud,
        });

        // Authenticated save & remove sync directly.
        container.read(savedCafeIdsProvider.notifier).remove(cafeUuid2);
        await Future<void>.delayed(Duration.zero);
        expect(await savedDs.selectSavedCafeIds('user-1'), <String>{
          cafeUuid1,
          cafeUuidExistingCloud,
        });

        // Logout -> signed-out session must NOT retain user-1's private bookmarks!
        await authRepo.signOut();
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(container.read(currentAuthUserProvider), isNull);
        expect(container.read(savedCafeIdsProvider), isEmpty);
      },
    );
  });
}
