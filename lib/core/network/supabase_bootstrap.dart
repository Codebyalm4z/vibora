import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:vibora/app/config/app_env.dart';
import 'package:vibora/core/errors/app_exception.dart';

/// Handles environment-gated initialization of the Supabase client.
abstract final class SupabaseBootstrap {
  static bool _initialized = false;

  /// Whether [Supabase] has been initialized in this process.
  static bool get isInitialized => _initialized;

  /// Initializes Supabase only when valid non-placeholder credentials exist.
  ///
  /// Returns `true` if initialized, or `false` when running without backend
  /// configuration (e.g. local Milestone 0 shell or widget tests).
  static Future<bool> initializeIfConfigured(AppEnv env) async {
    if (_initialized) {
      return true;
    }
    if (!env.isSupabaseConfigured) {
      return false;
    }

    await Supabase.initialize(
      url: env.supabaseUrl,
      publishableKey: env.supabaseAnonKey,
    );
    _initialized = true;
    return true;
  }
}

/// Exposes the initialized [SupabaseClient].
///
/// Throws [ConfigException] if accessed before Supabase is configured.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  if (!SupabaseBootstrap.isInitialized) {
    throw const ConfigException(
      'Supabase is not configured. Provide SUPABASE_URL and SUPABASE_ANON_KEY '
      'via --dart-define-from-file=config/env.json.',
    );
  }
  return Supabase.instance.client;
});
