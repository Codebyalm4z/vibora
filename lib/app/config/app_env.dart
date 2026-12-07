/// Supported runtime environments for VIBORA.
enum AppEnvironment {
  development,
  staging,
  production;

  /// Resolves an [AppEnvironment] from a compile-time string value.
  static AppEnvironment fromString(String value) {
    switch (value.trim().toLowerCase()) {
      case 'staging':
        return AppEnvironment.staging;
      case 'production':
      case 'prod':
        return AppEnvironment.production;
      case 'development':
      case 'dev':
      default:
        return AppEnvironment.development;
    }
  }
}

/// Compile-time environment configuration loaded via `--dart-define` or
/// `--dart-define-from-file=config/env.json`.
///
/// Only public client configuration belongs here. Never store or pass
/// Supabase `service_role` keys or private secrets in Flutter builds.
class AppEnv {
  const AppEnv({
    required this.environment,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
  });

  /// Reads environment variables injected at build/run time.
  factory AppEnv.fromEnvironment() {
    const rawEnv = String.fromEnvironment(
      'APP_ENV',
      defaultValue: 'development',
    );
    const url = String.fromEnvironment('SUPABASE_URL');
    const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

    return AppEnv(
      environment: AppEnvironment.fromString(rawEnv),
      supabaseUrl: url.trim(),
      supabaseAnonKey: anonKey.trim(),
    );
  }

  final AppEnvironment environment;
  final String supabaseUrl;
  final String supabaseAnonKey;

  /// Returns true only when non-placeholder Supabase client values exist.
  bool get isSupabaseConfigured {
    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      return false;
    }
    if (supabaseUrl.contains('your-project-ref') ||
        supabaseAnonKey.contains('your-supabase-anon-public-key')) {
      return false;
    }
    final uri = Uri.tryParse(supabaseUrl);
    return uri != null && uri.hasScheme && uri.host.isNotEmpty;
  }
}
