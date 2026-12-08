import 'package:vibora/features/auth/domain/entities/auth_models.dart';

/// Repository contract for Supabase Auth sessions and `public.profiles`.
abstract interface class AuthRepository {
  /// Currently authenticated user (if a persistent session exists).
  AuthUserSummary? get currentUser;

  /// Stream of authentication state changes including login, logout, session
  /// restoration, token refresh, and password recovery events.
  Stream<AuthStateChange> watchAuthChanges();

  /// Registers a new account with [email] and [password].
  Future<SignUpResult> signUpWithEmail({
    required String email,
    required String password,
    String? fullName,
  });

  /// Signs into an existing account with [email] and [password].
  Future<AuthUserSummary> signInWithEmail({
    required String email,
    required String password,
  });

  /// Signs out the current authenticated user and clears local session state.
  Future<void> signOut();

  /// Sends a password reset link to [email].
  Future<void> sendPasswordResetEmail({
    required String email,
    String? redirectTo,
  });

  /// Completes a password reset / change for the active user session.
  Future<AuthUserSummary> updatePassword({required String newPassword});

  /// Fetches the currently signed-in user's own `public.profiles` record.
  Future<UserProfile?> fetchOwnProfile();

  /// Updates safe self-service fields on the user's own `public.profiles` row
  /// (never modifying privileged columns such as `role`).
  Future<UserProfile> updateOwnProfile({
    String? displayName,
    String? username,
    String? avatarUrl,
    String? bio,
    bool? isPublic,
  });
}
