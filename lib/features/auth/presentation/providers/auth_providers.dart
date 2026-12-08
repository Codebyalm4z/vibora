import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vibora/core/network/supabase_bootstrap.dart';
import 'package:vibora/core/network/supabase_error_mapper.dart';
import 'package:vibora/features/auth/data/repositories/demo_auth_repository.dart';
import 'package:vibora/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:vibora/features/auth/domain/entities/auth_models.dart';
import 'package:vibora/features/auth/domain/repositories/auth_repository.dart';
import 'package:vibora/features/explore/presentation/providers/discovery_providers.dart';

/// Auth repository switched strictly by [discoveryDataSourceModeProvider].
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final mode = ref.watch(discoveryDataSourceModeProvider);
  if (mode == DiscoveryDataSourceMode.liveSupabase) {
    final client = ref.watch(supabaseClientProvider);
    return SupabaseAuthRepository(client: client);
  }
  return const DemoAuthRepository();
});

/// Live stream of Supabase Auth session transitions (restoration, login,
/// logout, token expiration, and password recovery).
final authStateStreamProvider = StreamProvider<AuthStateChange>((ref) {
  return ref.watch(authRepositoryProvider).watchAuthChanges();
});

/// Latest resolved auth status across live stream updates and initial state.
final authStatusProvider = Provider<AppAuthStatus>((ref) {
  final streamed = ref.watch(authStateStreamProvider).asData?.value;
  if (streamed != null) {
    return streamed.status;
  }
  final mode = ref.watch(discoveryDataSourceModeProvider);
  if (mode == DiscoveryDataSourceMode.demoFixtures) {
    return AppAuthStatus.unauthenticated;
  }
  try {
    final user = ref.watch(authRepositoryProvider).currentUser;
    return user != null
        ? AppAuthStatus.authenticated
        : AppAuthStatus.unauthenticated;
  } catch (_) {
    return AppAuthStatus.unauthenticated;
  }
});

/// Currently signed-in user summary (`null` when signed out / guest).
final currentAuthUserProvider = Provider<AuthUserSummary?>((ref) {
  final streamed = ref.watch(authStateStreamProvider).asData?.value;
  if (streamed != null) {
    return streamed.user;
  }
  final mode = ref.watch(discoveryDataSourceModeProvider);
  if (mode == DiscoveryDataSourceMode.demoFixtures) {
    return null;
  }
  try {
    return ref.watch(authRepositoryProvider).currentUser;
  } catch (_) {
    return null;
  }
});

/// Convenience boolean indicating whether an authenticated user session exists.
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(currentAuthUserProvider) != null;
});

/// Authenticated user's own `public.profiles` record (`null` when signed out).
final userProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final user = ref.watch(currentAuthUserProvider);
  if (user == null) {
    return null;
  }
  return ref.watch(authRepositoryProvider).fetchOwnProfile();
}, retry: (retryCount, error) => null);

/// Async mutation state controller for authentication & profile actions.
class AuthController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData<void>(null);

  Future<SignUpResult?> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    state = const AsyncLoading<void>();
    try {
      final result = await ref
          .read(authRepositoryProvider)
          .signUpWithEmail(
            email: email,
            password: password,
            fullName: fullName,
          );
      state = const AsyncData<void>(null);
      if (!result.requiresEmailConfirmation) {
        ref.invalidate(userProfileProvider);
      }
      return result;
    } catch (error, stackTrace) {
      state = AsyncError<void>(
        SupabaseErrorMapper.map(error, stackTrace),
        stackTrace,
      );
      return null;
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    state = const AsyncLoading<void>();
    try {
      await ref
          .read(authRepositoryProvider)
          .signInWithEmail(email: email, password: password);
      state = const AsyncData<void>(null);
      ref.invalidate(userProfileProvider);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError<void>(
        SupabaseErrorMapper.map(error, stackTrace),
        stackTrace,
      );
      return false;
    }
  }

  Future<bool> signOut() async {
    state = const AsyncLoading<void>();
    try {
      await ref.read(authRepositoryProvider).signOut();
      state = const AsyncData<void>(null);
      ref.invalidate(userProfileProvider);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError<void>(
        SupabaseErrorMapper.map(error, stackTrace),
        stackTrace,
      );
      return false;
    }
  }

  Future<bool> sendPasswordReset({
    required String email,
    String? redirectTo,
  }) async {
    state = const AsyncLoading<void>();
    try {
      await ref
          .read(authRepositoryProvider)
          .sendPasswordResetEmail(email: email, redirectTo: redirectTo);
      state = const AsyncData<void>(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError<void>(
        SupabaseErrorMapper.map(error, stackTrace),
        stackTrace,
      );
      return false;
    }
  }

  Future<bool> updatePassword({required String newPassword}) async {
    state = const AsyncLoading<void>();
    try {
      await ref
          .read(authRepositoryProvider)
          .updatePassword(newPassword: newPassword);
      state = const AsyncData<void>(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError<void>(
        SupabaseErrorMapper.map(error, stackTrace),
        stackTrace,
      );
      return false;
    }
  }

  Future<UserProfile?> updateProfile({
    String? displayName,
    String? username,
    String? avatarUrl,
    String? bio,
    bool? isPublic,
  }) async {
    state = const AsyncLoading<void>();
    try {
      final updated = await ref
          .read(authRepositoryProvider)
          .updateOwnProfile(
            displayName: displayName,
            username: username,
            avatarUrl: avatarUrl,
            bio: bio,
            isPublic: isPublic,
          );
      state = const AsyncData<void>(null);
      ref.invalidate(userProfileProvider);
      return updated;
    } catch (error, stackTrace) {
      state = AsyncError<void>(
        SupabaseErrorMapper.map(error, stackTrace),
        stackTrace,
      );
      return null;
    }
  }

  void clearError() {
    if (state.hasError) {
      state = const AsyncData<void>(null);
    }
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AsyncValue<void>>(AuthController.new);
