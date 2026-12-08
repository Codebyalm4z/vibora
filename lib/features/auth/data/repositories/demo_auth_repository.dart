import 'package:vibora/core/errors/app_exception.dart';
import 'package:vibora/features/auth/domain/entities/auth_models.dart';
import 'package:vibora/features/auth/domain/repositories/auth_repository.dart';

/// Fallback [AuthRepository] used strictly when Supabase is not configured.
///
/// Never invents fake user accounts or simulated sessions.
class DemoAuthRepository implements AuthRepository {
  const DemoAuthRepository();

  static const ConfigException _unconfiguredError = ConfigException(
    'Account sign-in requires Supabase configuration. Add SUPABASE_URL and '
    'SUPABASE_ANON_KEY in config/env.json to enable user accounts.',
    code: 'auth_unconfigured',
  );

  @override
  AuthUserSummary? get currentUser => null;

  @override
  Stream<AuthStateChange> watchAuthChanges() => Stream<AuthStateChange>.value(
    const AuthStateChange(status: AppAuthStatus.unauthenticated),
  );

  @override
  Future<SignUpResult> signUpWithEmail({
    required String email,
    required String password,
    String? fullName,
  }) async {
    throw _unconfiguredError;
  }

  @override
  Future<AuthUserSummary> signInWithEmail({
    required String email,
    required String password,
  }) async {
    throw _unconfiguredError;
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
    String? redirectTo,
  }) async {
    throw _unconfiguredError;
  }

  @override
  Future<AuthUserSummary> updatePassword({required String newPassword}) async {
    throw _unconfiguredError;
  }

  @override
  Future<UserProfile?> fetchOwnProfile() async => null;

  @override
  Future<UserProfile> updateOwnProfile({
    String? displayName,
    String? username,
    String? avatarUrl,
    String? bio,
    bool? isPublic,
  }) async {
    throw _unconfiguredError;
  }
}
