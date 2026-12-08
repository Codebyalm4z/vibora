import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/router/app_routes.dart';
import 'package:vibora/core/widgets/adaptive_navigation_shell.dart';
import 'package:vibora/features/auth/domain/entities/auth_models.dart';
import 'package:vibora/features/auth/presentation/providers/auth_providers.dart';
import 'package:vibora/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:vibora/features/auth/presentation/screens/login_screen.dart';
import 'package:vibora/features/auth/presentation/screens/profile_screen.dart';
import 'package:vibora/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:vibora/features/auth/presentation/screens/signup_screen.dart';
import 'package:vibora/features/cafes/presentation/screens/cafe_details_screen.dart';
import 'package:vibora/features/explore/presentation/screens/explore_screen.dart';
import 'package:vibora/features/explore/presentation/screens/search_screen.dart';
import 'package:vibora/features/explore/presentation/screens/station_discovery_screen.dart';
import 'package:vibora/features/explore/presentation/screens/station_neighbourhood_screen.dart';
import 'package:vibora/features/home/presentation/screens/home_screen.dart';
import 'package:vibora/features/map/presentation/screens/nearby_discovery_screen.dart';
import 'package:vibora/features/moods/presentation/screens/moods_screen.dart';
import 'package:vibora/features/saved/presentation/screens/saved_cafes_screen.dart';

/// Root [GoRouter] configuration for VIBORA.
final appRouterProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.home,
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AdaptiveNavigationShell(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.explore,
                builder: (context, state) => const ExploreScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.nearby,
                builder: (context, state) => const NearbyDiscoveryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.search,
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.saved,
                builder: (context, state) => const SavedCafesScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.stations,
        builder: (context, state) => const StationDiscoveryScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.stationDetail,
        builder: (context, state) {
          final slug = state.pathParameters['slug'] ?? '';
          return StationNeighbourhoodScreen(stationSlug: slug);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.moods,
        builder: (context, state) => const MoodsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.cafeDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return CafeDetailsScreen(cafeId: id);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.auth,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.signup,
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.resetPassword,
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
  );

  ref.listen<AsyncValue<AuthStateChange>>(authStateStreamProvider, (_, next) {
    final status = next.asData?.value.status;
    if (status == AppAuthStatus.passwordRecovery) {
      router.go(AppRoutes.resetPassword);
    }
  });

  return router;
});
