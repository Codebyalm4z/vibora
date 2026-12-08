import 'package:vibora/core/utils/json_parse_utils.dart';

/// Authentication session status observed across the app.
enum AppAuthStatus { unauthenticated, authenticated, passwordRecovery }

/// Lightweight authenticated user summary derived from Supabase Auth.
class AuthUserSummary {
  const AuthUserSummary({
    required this.id,
    required this.email,
    this.displayName,
    this.createdAtIso = '',
  });

  final String id;
  final String email;
  final String? displayName;
  final String createdAtIso;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AuthUserSummary &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            email == other.email &&
            displayName == other.displayName;
  }

  @override
  int get hashCode => Object.hash(id, email, displayName);
}

/// Auth state transition emitted by [AuthRepository.watchAuthChanges].
class AuthStateChange {
  const AuthStateChange({required this.status, this.user});

  final AppAuthStatus status;
  final AuthUserSummary? user;
}

/// Result of email/password signup handling optional email verification.
class SignUpResult {
  const SignUpResult({this.user, required this.requiresEmailConfirmation});

  final AuthUserSummary? user;
  final bool requiresEmailConfirmation;
}

/// Authenticated user profile backed by `public.profiles`.
class UserProfile {
  const UserProfile({
    required this.id,
    this.email,
    this.displayName,
    this.username,
    this.avatarUrl,
    this.bio,
    this.homeStationId,
    this.isPublic = false,
    this.createdAtIso = '',
    this.updatedAtIso = '',
  });

  /// Parses a `public.profiles` row cleanly without exposing or modifying `role`.
  factory UserProfile.fromSupabaseJson(
    Map<String, dynamic> json, {
    String? email,
    String? resolvedAvatarUrl,
  }) {
    return UserProfile(
      id: JsonParseUtils.asString(json['id']),
      email: JsonParseUtils.asNullableString(email),
      displayName: JsonParseUtils.asNullableString(json['display_name']),
      username: JsonParseUtils.asNullableString(json['username']),
      avatarUrl:
          resolvedAvatarUrl ??
          JsonParseUtils.asNullableString(json['avatar_storage_path']),
      bio: JsonParseUtils.asNullableString(json['bio']),
      homeStationId: JsonParseUtils.asNullableString(json['home_station_id']),
      isPublic: JsonParseUtils.asBool(json['is_public'], fallback: false),
      createdAtIso: JsonParseUtils.asDateLabel(json['created_at']),
      updatedAtIso: JsonParseUtils.asDateLabel(json['updated_at']),
    );
  }

  final String id;
  final String? email;
  final String? displayName;
  final String? username;
  final String? avatarUrl;
  final String? bio;
  final String? homeStationId;
  final bool isPublic;
  final String createdAtIso;
  final String updatedAtIso;

  String get preferredName {
    if (displayName != null && displayName!.isNotEmpty) {
      return displayName!;
    }
    if (username != null && username!.isNotEmpty) {
      return '@$username';
    }
    if (email != null && email!.isNotEmpty) {
      return email!.split('@').first;
    }
    return 'VIBORA Member';
  }
}
