import 'package:flutter_test/flutter_test.dart';

import 'package:vibora/app/config/app_env.dart';

void main() {
  group('AppEnv', () {
    test('treats empty credentials as unconfigured', () {
      const env = AppEnv(
        environment: AppEnvironment.development,
        supabaseUrl: '',
        supabaseAnonKey: '',
      );

      expect(env.isSupabaseConfigured, isFalse);
    });

    test('treats placeholder credentials as unconfigured', () {
      const env = AppEnv(
        environment: AppEnvironment.development,
        supabaseUrl: 'https://your-project-ref.supabase.co',
        supabaseAnonKey: 'your-supabase-anon-public-key',
      );

      expect(env.isSupabaseConfigured, isFalse);
    });

    test('accepts valid public Supabase configuration', () {
      const env = AppEnv(
        environment: AppEnvironment.production,
        supabaseUrl: 'https://exampleproject.supabase.co',
        supabaseAnonKey: 'public-anon-key-value',
      );

      expect(env.isSupabaseConfigured, isTrue);
      expect(env.environment, AppEnvironment.production);
    });
  });
}
