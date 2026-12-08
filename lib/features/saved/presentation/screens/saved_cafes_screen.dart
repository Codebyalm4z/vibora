import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/router/app_routes.dart';
import 'package:vibora/app/theme/app_colors.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/app/theme/app_typography.dart';
import 'package:vibora/core/layout/app_breakpoints.dart';
import 'package:vibora/core/network/supabase_error_mapper.dart';
import 'package:vibora/core/widgets/cafe_preview_card.dart';
import 'package:vibora/core/widgets/demo_notice_banner.dart';
import 'package:vibora/core/widgets/editorial_card_grid.dart';
import 'package:vibora/core/widgets/editorial_page_body.dart';
import 'package:vibora/core/widgets/editorial_section_header.dart';
import 'package:vibora/core/widgets/empty_state_view.dart';
import 'package:vibora/core/widgets/error_state_view.dart';
import 'package:vibora/core/widgets/loading_skeleton.dart';
import 'package:vibora/features/auth/presentation/providers/auth_providers.dart';
import 'package:vibora/features/explore/presentation/providers/discovery_providers.dart';
import 'package:vibora/features/saved/presentation/providers/saved_cafes_provider.dart';

/// Displays bookmarked cafes from Supabase (`saved_cafes` when authenticated) or
/// session state / isolated demo previews when Supabase is not configured.
class SavedCafesScreen extends ConsumerWidget {
  const SavedCafesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedCafesAsync = ref.watch(savedCafesProvider);
    final savedNotifier = ref.read(savedCafeIdsProvider.notifier);
    final dataMode = ref.watch(discoveryDataSourceModeProvider);
    final isSignedIn = ref.watch(isAuthenticatedProvider);
    final isCloudSynced = ref.watch(savedCafesRepositoryProvider).isCloudSynced;
    final savedCount = ref.watch(savedCafeIdsProvider).length;

    return EditorialPageBody(
      onRefresh: () async {
        await savedNotifier.refresh();
        ref.invalidate(cafesProvider);
        ref.invalidate(savedCafesProvider);
        await ref.read(savedCafesProvider.future);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          EditorialSectionHeader(
            eyebrow: 'PERSONAL ARCHIVE',
            title: 'Saved Cafes',
            subtitle: savedCount == 0
                ? 'Bookmark cafes while exploring Mumbai stations.'
                : dataMode == DiscoveryDataSourceMode.demoFixtures
                ? '$savedCount ${savedCount == 1 ? 'preview' : 'previews'} '
                      'saved locally for this session.'
                : '$savedCount ${savedCount == 1 ? 'cafe' : 'cafes'} '
                      '${isCloudSynced ? 'synced to your account.' : 'saved for this session.'}',
            actionLabel: isSignedIn ? 'Account' : 'Sign in to sync',
            onActionTap: () =>
                context.push(isSignedIn ? AppRoutes.profile : AppRoutes.login),
          ),
          if (dataMode == DiscoveryDataSourceMode.demoFixtures ||
              !isCloudSynced) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            DemoNoticeBanner(
              compact: true,
              message: dataMode == DiscoveryDataSourceMode.demoFixtures
                  ? 'Saved items are stored locally in app state. Configure '
                        'Supabase to enable account sync across devices.'
                  : 'Saved items are kept for this browser/app session. Sign in '
                        'to migrate and sync your saved cafes across devices.',
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          savedCafesAsync.when(
            loading: () => const LoadingSkeletonGrid(columns: 3, itemCount: 3),
            error: (error, stackTrace) => ErrorStateView.fromException(
              error: SupabaseErrorMapper.map(error, stackTrace),
              onRetry: () {
                ref.invalidate(cafesProvider);
                ref.invalidate(savedCafesProvider);
              },
            ),
            data: (savedCafes) {
              if (savedCafes.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: EmptyStateView(
                    icon: Icons.bookmark_border_rounded,
                    title: 'No saved cafes yet',
                    description:
                        'Save spaces while browsing stations or collections to keep '
                        'a shortlist for your next Mumbai cafe walk.',
                    actionLabel: 'Explore Mumbai stations',
                    onAction: () {
                      ref.read(exploreFilterProvider.notifier).clearAll();
                      context.go(AppRoutes.explore);
                    },
                  ),
                );
              }

              return LayoutBuilder(
                builder: (context, constraints) {
                  final size = AppBreakpoints.sizeForWidth(
                    constraints.maxWidth,
                  );
                  final columns = switch (size) {
                    ScreenSize.mobile => 1,
                    ScreenSize.tablet => 2,
                    ScreenSize.desktop => 3,
                  };
                  return EditorialCardGrid(
                    columns: columns,
                    children: savedCafes
                        .map(
                          (cafe) => CafePreviewCard(
                            cafe: cafe,
                            isSaved: true,
                            removeLabel: true,
                            onTap: () {
                              ref
                                  .read(
                                    recentlyExploredCafeIdsProvider.notifier,
                                  )
                                  .recordCafe(cafe.id);
                              context.push(AppRoutes.cafeDetailPath(cafe.id));
                            },
                            onToggleSave: () {
                              savedNotifier.remove(cafe.id);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Removed ${cafe.name} from Saved',
                                    ),
                                    action: SnackBarAction(
                                      label: 'Undo',
                                      onPressed: () =>
                                          savedNotifier.add(cafe.id),
                                    ),
                                  ),
                                );
                            },
                          ),
                        )
                        .toList(growable: false),
                  );
                },
              );
            },
          ),
          const SizedBox(height: AppSpacing.xl),
          const Divider(),
          const SizedBox(height: AppSpacing.lg),

          // Honest Community & Itineraries Architecture Prep
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.warmParchment,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'COMMUNITY LISTS & CAFE-HOPPING ITINERARIES',
                  style: AppTypography.eyebrow,
                ),
                const SizedBox(height: 6),
                Text(
                  'Shared itineraries & friend recommendations launch with user accounts',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'No simulated friend activity or fake public lists are shown '
                  'here. Domain models for reviews, photo contributions, '
                  'public lists, and station itineraries are ready for backend '
                  'sync.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
