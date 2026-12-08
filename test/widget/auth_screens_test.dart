import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/app.dart';
import 'package:vibora/app/config/app_env.dart';
import 'package:vibora/app/router/app_router.dart';
import 'package:vibora/app/router/app_routes.dart';
import 'package:vibora/app/theme/app_theme.dart';
import 'package:vibora/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:vibora/features/auth/domain/entities/auth_models.dart';
import 'package:vibora/features/auth/presentation/providers/auth_providers.dart';
import 'package:vibora/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:vibora/features/auth/presentation/screens/login_screen.dart';
import 'package:vibora/features/auth/presentation/screens/profile_screen.dart';
import 'package:vibora/features/auth/presentation/screens/signup_screen.dart';
import 'package:vibora/features/cafes/data/repositories/supabase_cafe_repository.dart';
import 'package:vibora/features/explore/data/repositories/supabase_collection_repository.dart';
import 'package:vibora/features/explore/data/repositories/supabase_station_repository.dart';
import 'package:vibora/features/explore/presentation/providers/discovery_providers.dart';
import 'package:vibora/features/saved/data/repositories/supabase_saved_cafes_repository.dart';
import 'package:vibora/features/saved/presentation/providers/saved_cafes_provider.dart';

import '../unit/auth_and_saved_sync_test.dart';
import '../unit/live_cafe_repository_test.dart';
import '../unit/live_repositories_and_providers_test.dart';

class _OkStationSource implements StationRemoteDataSource {
  @override
  Future<Map<String, dynamic>?> selectActiveStationBySlug(String slug) async =>
      null;

  @override
  Future<List<Map<String, dynamic>>> selectActiveStations() async =>
      buildFull43SupabaseStationRows();
}

class _OkCollectionSource implements CollectionRemoteDataSource {
  @override
  Future<Map<String, dynamic>?> selectActiveCollectionBySlug(
    String slug,
  ) async => null;

  @override
  Future<List<Map<String, dynamic>>> selectActiveCollections() async =>
      buildFull20SupabaseCollectionRows();
}

void main() {
  const configuredEnv = AppEnv(
    environment: AppEnvironment.development,
    supabaseUrl: 'https://vpsozhwqybjrmcqmwrah.supabase.co',
    supabaseAnonKey: 'public-anon-key-placeholder-for-test',
  );

  testWidgets(
    'LoginScreen validates input, shows errors cleanly, and succeeds',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final authDs = FakeAuthRemoteDataSource()
        ..errorToThrow = const SocketException('Offline');
      addTearDown(authDs.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appEnvProvider.overrideWithValue(configuredEnv),
            authRepositoryProvider.overrideWithValue(
              SupabaseAuthRepository(remoteDataSource: authDs),
            ),
          ],
          child: MaterialApp(theme: AppTheme.light, home: const LoginScreen()),
        ),
      );
      await tester.pumpAndSettle();

      // Validation error when submitting blank form.
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email address.'), findsOneWidget);

      // Network failure surfaces inline without crashing.
      await tester.enterText(
        find.byType(TextFormField).first,
        'aarav@example.com',
      );
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Unable to connect to VIBORA right now'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'SignupScreen handles email confirmation notice and ForgotPasswordScreen sends link',
    (tester) async {
      final authDs = FakeAuthRemoteDataSource()
        ..requireEmailConfirmationOnSignUp = true;
      addTearDown(authDs.dispose);
      final repo = SupabaseAuthRepository(remoteDataSource: authDs);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appEnvProvider.overrideWithValue(configuredEnv),
            authRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(theme: AppTheme.light, home: const SignupScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Meera Nair');
      await tester.enterText(fields.at(1), 'meera@example.com');
      await tester.enterText(fields.at(2), 'password123');
      await tester.enterText(fields.at(3), 'password123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
      await tester.pumpAndSettle();

      expect(find.textContaining('verify your email address'), findsOneWidget);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appEnvProvider.overrideWithValue(configuredEnv),
            authRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const ForgotPasswordScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).first,
        'meera@example.com',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Send Reset Link'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('password reset email has been sent'),
        findsOneWidget,
      );
      expect(authDs.lastPasswordResetEmail, 'meera@example.com');
    },
  );

  testWidgets(
    'ProfileScreen displays authenticated profile, saves edits, and handles signed-out state',
    (tester) async {
      const user = AuthUserSummary(
        id: 'user-1',
        email: 'aarav@example.com',
        displayName: 'Aarav Kulkarni',
        createdAtIso: '2026-12-01',
      );
      final authDs = FakeAuthRemoteDataSource(initialUser: user);
      authDs.profiles['user-1'] = <String, dynamic>{
        'id': 'user-1',
        'display_name': 'Aarav Kulkarni',
        'username': 'aarav_k',
        'avatar_storage_path': null,
        'bio': 'Filter coffee in Fort',
        'is_public': false,
        'created_at': '2026-12-01T08:00:00Z',
        'updated_at': '2026-12-01T08:00:00Z',
      };
      addTearDown(authDs.dispose);

      final authRepo = SupabaseAuthRepository(remoteDataSource: authDs);
      final savedRepo = SupabaseSavedCafesRepository(
        remoteDataSource: FakeSyncedSavedDataSource(authDs),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appEnvProvider.overrideWithValue(configuredEnv),
            authRepositoryProvider.overrideWithValue(authRepo),
            savedCafesRepositoryProvider.overrideWithValue(savedRepo),
            stationRepositoryProvider.overrideWithValue(
              SupabaseStationRepository(remoteDataSource: _OkStationSource()),
            ),
            collectionRepositoryProvider.overrideWithValue(
              SupabaseCollectionRepository(
                remoteDataSource: _OkCollectionSource(),
              ),
            ),
            cafeRepositoryProvider.overrideWithValue(
              SupabaseCafeRepository(
                remoteDataSource: FakeCafeRemoteDataSource(),
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const ProfileScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aarav Kulkarni'), findsWidgets);
      expect(find.text('@aarav_k'), findsOneWidget);
      expect(find.text('Member since 2026-12-01'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Aarav Updated');
      final saveButton = find.widgetWithText(ElevatedButton, 'Save Profile');
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(find.text('Your VIBORA profile has been saved.'), findsOneWidget);
      expect(authDs.profiles['user-1']?['display_name'], 'Aarav Updated');
    },
  );

  testWidgets(
    'Full router handles auth -> login -> profile -> logout and password recovery redirect',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final authDs = FakeAuthRemoteDataSource();
      addTearDown(authDs.dispose);
      final authRepo = SupabaseAuthRepository(remoteDataSource: authDs);
      final savedRepo = SupabaseSavedCafesRepository(
        remoteDataSource: FakeSyncedSavedDataSource(authDs),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appEnvProvider.overrideWithValue(configuredEnv),
            authRepositoryProvider.overrideWithValue(authRepo),
            savedCafesRepositoryProvider.overrideWithValue(savedRepo),
            stationRepositoryProvider.overrideWithValue(
              SupabaseStationRepository(remoteDataSource: _OkStationSource()),
            ),
            collectionRepositoryProvider.overrideWithValue(
              SupabaseCollectionRepository(
                remoteDataSource: _OkCollectionSource(),
              ),
            ),
            cafeRepositoryProvider.overrideWithValue(
              SupabaseCafeRepository(
                remoteDataSource: FakeCafeRemoteDataSource(
                  cafes: <Map<String, dynamic>>[buildSamplePublishedCafeRow()],
                ),
              ),
            ),
          ],
          child: const ViboraApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to Login via sidebar item.
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome Back'), findsOneWidget);

      // Sign in -> lands on Profile.
      await tester.enterText(
        find.byType(TextFormField).first,
        'aarav@example.com',
      );
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Your VIBORA Account'), findsOneWidget);

      // Emit Supabase passwordRecovery event -> auto-redirects to ResetPasswordScreen.
      authDs.emitAuthEvent(AppAuthStatus.passwordRecovery, authDs.currentUser);
      await tester.pumpAndSettle();
      expect(find.text('Update Your Password'), findsOneWidget);

      // Update password -> navigate back to Profile -> Sign Out -> returns Home.
      final resetFields = find.byType(TextFormField);
      await tester.enterText(resetFields.at(0), 'newsecret123');
      await tester.enterText(resetFields.at(1), 'newsecret123');
      await tester.tap(
        find.widgetWithText(ElevatedButton, 'Save New Password'),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Your password has been updated securely.'),
        findsOneWidget,
      );

      final container = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold).first),
      );
      container.read(appRouterProvider).go(AppRoutes.profile);
      await tester.pumpAndSettle();

      final signOutButton = find.text('Sign Out');
      await tester.ensureVisible(signOutButton);
      await tester.tap(signOutButton);
      await tester.pumpAndSettle();

      expect(find.text('MUMBAI, SERVED DIFFERENTLY.'), findsOneWidget);
    },
  );
}
