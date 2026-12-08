import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/router/app_routes.dart';
import 'package:vibora/app/theme/app_colors.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/app/theme/app_typography.dart';
import 'package:vibora/core/constants/app_constants.dart';
import 'package:vibora/core/demo/demo_fixtures.dart';
import 'package:vibora/core/layout/app_breakpoints.dart';
import 'package:vibora/core/network/supabase_error_mapper.dart';
import 'package:vibora/core/widgets/cafe_preview_card.dart';
import 'package:vibora/core/widgets/demo_notice_banner.dart';
import 'package:vibora/core/widgets/editorial_card_grid.dart';
import 'package:vibora/core/widgets/editorial_page_body.dart';
import 'package:vibora/core/widgets/editorial_photo_frame.dart';
import 'package:vibora/core/widgets/editorial_section_header.dart';
import 'package:vibora/core/widgets/empty_state_view.dart';
import 'package:vibora/core/widgets/error_state_view.dart';
import 'package:vibora/core/widgets/loading_skeleton.dart';
import 'package:vibora/core/widgets/station_chip_card.dart';
import 'package:vibora/features/auth/presentation/providers/auth_providers.dart';
import 'package:vibora/features/cafes/domain/entities/cafe_preview.dart';
import 'package:vibora/features/explore/domain/entities/discovery_collection.dart';
import 'package:vibora/features/explore/domain/entities/station.dart';
import 'package:vibora/features/explore/presentation/providers/discovery_providers.dart';
import 'package:vibora/features/moods/domain/entities/mood.dart';
import 'package:vibora/features/saved/presentation/providers/saved_cafes_provider.dart';

/// Magazine-inspired editorial landing screen for VIBORA ("Mumbai Royalty").
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _openCollection(
    BuildContext context,
    WidgetRef ref,
    String collectionSlug,
  ) {
    ref
        .read(exploreFilterProvider.notifier)
        .applyPreset(collectionSlug: collectionSlug);
    context.go(AppRoutes.explore);
  }

  void _openMood(BuildContext context, WidgetRef ref, Mood mood) {
    ref.read(exploreFilterProvider.notifier).applyPreset(moodSlug: mood.slug);
    context.go(AppRoutes.explore);
  }

  Station? _findStation(List<Station> stations, String? slug) {
    if (slug == null || stations.isEmpty) {
      return null;
    }
    for (final station in stations) {
      if (station.slug == slug) {
        return station;
      }
    }
    return null;
  }

  DiscoveryCollection? _findCollection(
    List<DiscoveryCollection> collections,
    String slug,
  ) {
    for (final collection in collections) {
      if (collection.slug == slug) {
        return collection;
      }
    }
    return collections.isNotEmpty ? collections.first : null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final savedIds = ref.watch(savedCafeIdsProvider);
    final currentUser = ref.watch(currentAuthUserProvider);
    final activeStationSlug = ref.watch(activeHomeStationProvider);
    final recentCafeIds = ref.watch(recentlyExploredCafeIdsProvider);
    final moods = ref.watch(moodsProvider);
    final stationsAsync = ref.watch(stationsProvider);
    final collectionsAsync = ref.watch(discoveryCollectionsProvider);
    final cafesAsync = ref.watch(cafesProvider);
    final dataMode = ref.watch(discoveryDataSourceModeProvider);
    final isDemoMode = dataMode == DiscoveryDataSourceMode.demoFixtures;

    final loadedStations = stationsAsync.asData?.value ?? const <Station>[];
    final loadedCollections =
        collectionsAsync.asData?.value ?? const <DiscoveryCollection>[];

    final hasError = stationsAsync.hasError || collectionsAsync.hasError;
    final isInitialLoading =
        (stationsAsync.isLoading && !stationsAsync.hasValue) ||
        (collectionsAsync.isLoading && !collectionsAsync.hasValue);

    if (hasError) {
      final rawError = stationsAsync.error ?? collectionsAsync.error!;
      return EditorialPageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _HomeMastheadRow(
              textTheme: textTheme,
              stations: loadedStations,
              activeStationSlug: activeStationSlug,
              savedCount: savedIds.length,
              isSignedIn: currentUser != null,
              onSelectStation: (slug) =>
                  ref.read(activeHomeStationProvider.notifier).select(slug),
              onOpenSaved: () => context.go(AppRoutes.saved),
              onOpenAccount: () => context.push(
                currentUser != null ? AppRoutes.profile : AppRoutes.login,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(),
            const SizedBox(height: AppSpacing.xl),
            ErrorStateView.fromException(
              error: SupabaseErrorMapper.map(rawError),
              onRetry: () {
                if (stationsAsync.hasError) {
                  ref.invalidate(stationsProvider);
                }
                if (collectionsAsync.hasError) {
                  ref.invalidate(discoveryCollectionsProvider);
                }
              },
            ),
          ],
        ),
      );
    }

    if (isInitialLoading) {
      return EditorialPageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _HomeMastheadRow(
              textTheme: textTheme,
              stations: loadedStations,
              activeStationSlug: activeStationSlug,
              savedCount: savedIds.length,
              isSignedIn: currentUser != null,
              onSelectStation: (slug) =>
                  ref.read(activeHomeStationProvider.notifier).select(slug),
              onOpenSaved: () => context.go(AppRoutes.saved),
              onOpenAccount: () => context.push(
                currentUser != null ? AppRoutes.profile : AppRoutes.login,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(),
            const SizedBox(height: AppSpacing.xl),
            const LoadingSkeletonGrid(columns: 3, itemCount: 3),
          ],
        ),
      );
    }

    if (loadedStations.isEmpty || loadedCollections.isEmpty) {
      return EditorialPageBody(
        child: EmptyStateView(
          icon: Icons.train_outlined,
          title: 'Mumbai discovery data is not available yet',
          description:
              'Stations and curated collections will appear once active '
              'records are published.',
          actionLabel: 'Refresh',
          onAction: () {
            ref.invalidate(stationsProvider);
            ref.invalidate(discoveryCollectionsProvider);
          },
        ),
      );
    }

    final activeStation =
        _findStation(loadedStations, activeStationSlug) ??
        _findStation(loadedStations, 'bandra') ??
        loadedStations.first;

    final featuredFromSlugs = DemoFixtures.featuredStationSlugs
        .map((slug) => _findStation(loadedStations, slug))
        .whereType<Station>()
        .toList(growable: false);
    final featuredStations = featuredFromSlugs.isNotEmpty
        ? featuredFromSlugs
        : loadedStations.take(6).toList(growable: false);

    final loadedCafes = cafesAsync.asData?.value ?? const <CafePreview>[];

    CafePreview? findCafeById(String id) {
      for (final cafe in loadedCafes) {
        if (cafe.id == id) {
          return cafe;
        }
      }
      return null;
    }

    final hiddenGemsCafes = loadedCafes
        .where(
          (c) =>
              c.collectionSlugs.contains('hidden-gems') &&
              (activeStationSlug == null ||
                  c.matchesStationSlug(activeStationSlug)),
        )
        .toList(growable: false);

    final featuredPool = activeStationSlug == null
        ? loadedCafes.where((c) => c.isFeatured)
        : loadedCafes.where((c) => c.matchesStationSlug(activeStationSlug));
    final featuredCafes =
        (featuredPool.isNotEmpty || activeStationSlug != null
                ? featuredPool
                : loadedCafes.take(6))
            .toList(growable: false);

    final recentlyExplored = recentCafeIds
        .map(findCafeById)
        .whereType<CafePreview>()
        .toList(growable: false);

    final hiddenGemsCollection = _findCollection(
      loadedCollections,
      'hidden-gems',
    )!;
    final dateNightCollection = _findCollection(
      loadedCollections,
      'date-night-worthy',
    )!;
    final viralCollection = _findCollection(
      loadedCollections,
      'viral-this-week',
    )!;
    final matchaCollection = _findCollection(
      loadedCollections,
      'matcha-moments',
    )!;
    final coffeeCollection = _findCollection(
      loadedCollections,
      'coffee-conversations',
    )!;

    final storyStationOne =
        _findStation(loadedStations, 'bandra') ?? loadedStations.first;
    final storyStationTwo =
        _findStation(loadedStations, 'churchgate') ??
        (loadedStations.length > 1 ? loadedStations[1] : loadedStations.first);

    return EditorialPageBody(
      onRefresh: () async {
        ref.invalidate(stationsProvider);
        ref.invalidate(discoveryCollectionsProvider);
        ref.invalidate(cafesProvider);
        await Future.wait<Object?>([
          ref.read(stationsProvider.future),
          ref.read(discoveryCollectionsProvider.future),
          ref.read(cafesProvider.future),
        ]);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // 1. VIBORA Magazine Masthead + Location Selector + Saved Shortcut
          _HomeMastheadRow(
            textTheme: textTheme,
            stations: loadedStations,
            activeStationSlug: activeStationSlug,
            savedCount: savedIds.length,
            isSignedIn: currentUser != null,
            onSelectStation: (slug) =>
                ref.read(activeHomeStationProvider.notifier).select(slug),
            onOpenSaved: () => context.go(AppRoutes.saved),
            onOpenAccount: () => context.push(
              currentUser != null ? AppRoutes.profile : AppRoutes.login,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          const SizedBox(height: AppSpacing.lg),

          // 2. Asymmetric Editorial Hero ("MUMBAI, SERVED DIFFERENTLY.")
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 820;

              final copyBlock = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('MUMBAI ROYALTY EDITION', style: AppTypography.eyebrow),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'MUMBAI, SERVED DIFFERENTLY.',
                    style: textTheme.displayLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Find your corner. Sip your story.',
                    style: AppTypography.editorialQuote,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Explore Mumbai through its suburban railway stations—'
                    'from Old Bombay stone colonnades to sunlit Bandra '
                    'gaothans and lakeside Thane mornings.',
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _HomeSearchBar(onTap: () => context.go(AppRoutes.search)),
                ],
              );

              final spotlightPlate = _HeroNeighbourhoodSpotlight(
                station: activeStation,
                onExploreStory: () => context.push(
                  AppRoutes.stationDetailPath(activeStation.slug),
                ),
              );

              if (!isWide) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    copyBlock,
                    const SizedBox(height: AppSpacing.lg),
                    spotlightPlate,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(flex: 6, child: copyBlock),
                  const SizedBox(width: AppSpacing.xl),
                  Expanded(flex: 5, child: spotlightPlate),
                ],
              );
            },
          ),
          if (isDemoMode) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            const DemoNoticeBanner(compact: true),
          ],
          const SizedBox(height: AppSpacing.xl),

          // 3. HIDDEN GEMS — First Major Discovery Category
          if (cafesAsync.hasError && !cafesAsync.hasValue)
            ErrorStateView.fromException(
              error: SupabaseErrorMapper.map(cafesAsync.error!),
              compact: true,
              onRetry: () => ref.invalidate(cafesProvider),
            )
          else if (cafesAsync.isLoading && !cafesAsync.hasValue)
            const LoadingSkeletonGrid(columns: 3, itemCount: 3)
          else
            _HiddenGemsEditorialBand(
              collection: hiddenGemsCollection,
              cafes: hiddenGemsCafes,
              savedIds: savedIds,
              isDemoMode: isDemoMode,
              onExploreAll: () =>
                  _openCollection(context, ref, hiddenGemsCollection.slug),
              onTapCafe: (id) {
                ref
                    .read(recentlyExploredCafeIdsProvider.notifier)
                    .recordCafe(id);
                context.push(AppRoutes.cafeDetailPath(id));
              },
              onToggleSave: (id) =>
                  ref.read(savedCafeIdsProvider.notifier).toggle(id),
            ),
          const SizedBox(height: AppSpacing.xl),

          // 4. Date-Worthy, Viral & Trending, Coffee & Matcha Culture
          EditorialSectionHeader(
            eyebrow: 'CURATED COLLECTIONS',
            title: '20 Ways to Experience Mumbai',
            subtitle:
                'Distinctive collections across moods, budgets, coffee craft, '
                'and neighbourhood rhythms.',
            actionLabel: 'All 20 collections',
            onActionTap: () => context.push(AppRoutes.moods),
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final isStacked = constraints.maxWidth < AppBreakpoints.tabletMax;
              final cards = <Widget>[
                _CollectionFeatureCard(
                  collection: dateNightCollection,
                  onTap: () =>
                      _openCollection(context, ref, dateNightCollection.slug),
                ),
                _CollectionFeatureCard(
                  collection: viralCollection,
                  statusNote:
                      'Live rankings connect when real check-ins go live',
                  onTap: () =>
                      _openCollection(context, ref, viralCollection.slug),
                ),
                _CollectionFeatureCard(
                  collection: matchaCollection,
                  secondaryCollection: coffeeCollection,
                  onTap: () =>
                      _openCollection(context, ref, matchaCollection.slug),
                ),
              ];

              if (isStacked) {
                return Column(
                  children: <Widget>[
                    for (var i = 0; i < cards.length; i++) ...<Widget>[
                      cards[i],
                      if (i < cards.length - 1)
                        const SizedBox(height: AppSpacing.md),
                    ],
                  ],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(child: cards[0]),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: cards[1]),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: cards[2]),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.xl),

          // 5. Discover by Mood (Preserved interactive horizontal strip)
          EditorialSectionHeader(
            eyebrow: 'ATMOSPHERE',
            title: 'Discover by Mood',
            subtitle: 'Select an intention to filter cafe previews.',
            actionLabel: 'All moods',
            onActionTap: () => context.push(AppRoutes.moods),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: moods.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final mood = moods[index];
                return _HomeMoodCard(
                  mood: mood,
                  onTap: () => _openMood(context, ref, mood),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // 6. Explore by Station (Western, Central, Harbour, Trans-Harbour)
          EditorialSectionHeader(
            eyebrow: 'SUBURBAN NETWORK',
            title: 'Explore by Station',
            subtitle:
                'Tap any station to read its neighbourhood story, verified '
                'facts, and cafe culture.',
            actionLabel: 'All ${loadedStations.length} stations',
            onActionTap: () => context.push(AppRoutes.stations),
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final size = AppBreakpoints.sizeForWidth(constraints.maxWidth);
              final columns = switch (size) {
                ScreenSize.mobile => 1,
                ScreenSize.tablet => 2,
                ScreenSize.desktop => 3,
              };
              return EditorialCardGrid(
                columns: columns,
                horizontalSpacing: AppSpacing.sm,
                verticalSpacing: AppSpacing.sm,
                children: featuredStations
                    .map(
                      (station) => StationChipCard(
                        station: station,
                        onTap: () => context.push(
                          AppRoutes.stationDetailPath(station.slug),
                        ),
                      ),
                    )
                    .toList(growable: false),
              );
            },
          ),
          const SizedBox(height: AppSpacing.xl),

          // 7. Live Nearby Discovery Callout (Permission requested only on tap)
          _NearbyDiscoveryCallout(onTap: () => context.go(AppRoutes.nearby)),
          const SizedBox(height: AppSpacing.xl),

          // 8. Featured Discovery
          EditorialSectionHeader(
            eyebrow: isDemoMode ? 'CURATED PREVIEWS' : 'CURATED CAFES',
            title: 'Featured Discovery',
            subtitle: activeStationSlug == null
                ? (isDemoMode
                      ? 'Illustrative editorial previews across Mumbai stations.'
                      : 'Verified, published cafes across Mumbai stations.')
                : (isDemoMode
                      ? 'Demo previews near ${activeStation.name} Station.'
                      : 'Published cafes near ${activeStation.name} Station.'),
            actionLabel: 'Open Explore',
            onActionTap: () {
              ref
                  .read(exploreFilterProvider.notifier)
                  .applyPreset(stationSlug: activeStationSlug);
              context.go(AppRoutes.explore);
            },
          ),
          const SizedBox(height: AppSpacing.md),
          if (cafesAsync.hasError && !cafesAsync.hasValue)
            ErrorStateView.fromException(
              error: SupabaseErrorMapper.map(cafesAsync.error!),
              compact: true,
              onRetry: () => ref.invalidate(cafesProvider),
            )
          else if (cafesAsync.isLoading && !cafesAsync.hasValue)
            const LoadingSkeletonGrid(columns: 3, itemCount: 3)
          else if (featuredCafes.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.softCream,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    activeStationSlug == null
                        ? (isDemoMode
                              ? 'No demo previews loaded yet.'
                              : 'No published cafes in the database yet.')
                        : (isDemoMode
                              ? 'No demo preview assigned to ${activeStation.name} yet.'
                              : 'No published cafes linked to ${activeStation.name} yet.'),
                    style: textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Read ${activeStation.name}’s neighbourhood story or switch '
                    'the location selector back to All Mumbai.',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: <Widget>[
                      OutlinedButton(
                        onPressed: () => context.push(
                          AppRoutes.stationDetailPath(activeStation.slug),
                        ),
                        child: Text('Read ${activeStation.name} story'),
                      ),
                      TextButton(
                        onPressed: () => ref
                            .read(activeHomeStationProvider.notifier)
                            .select(null),
                        child: const Text('Show All Mumbai'),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final size = AppBreakpoints.sizeForWidth(constraints.maxWidth);
                final columns = switch (size) {
                  ScreenSize.mobile => 1,
                  ScreenSize.tablet => 2,
                  ScreenSize.desktop => 3,
                };
                return EditorialCardGrid(
                  columns: columns,
                  children: featuredCafes
                      .map(
                        (cafe) => CafePreviewCard(
                          cafe: cafe,
                          isSaved: savedIds.contains(cafe.id),
                          onTap: () {
                            ref
                                .read(recentlyExploredCafeIdsProvider.notifier)
                                .recordCafe(cafe.id);
                            context.push(AppRoutes.cafeDetailPath(cafe.id));
                          },
                          onToggleSave: () => ref
                              .read(savedCafeIdsProvider.notifier)
                              .toggle(cafe.id),
                        ),
                      )
                      .toList(growable: false),
                );
              },
            ),
          const SizedBox(height: AppSpacing.xl),

          // 9. Curated Neighbourhood Stories
          EditorialSectionHeader(
            eyebrow: 'NEIGHBOURHOOD STORIES',
            title: 'Read the City',
            subtitle:
                'Source-backed dossiers tracing Mumbai’s architecture and '
                'cafe culture.',
            actionLabel: 'Browse dossiers',
            onActionTap: () => context.push(AppRoutes.stations),
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final isStacked = constraints.maxWidth < AppBreakpoints.tabletMax;
              final storyOne = _NeighbourhoodStoryCard(
                station: storyStationOne,
                onTap: () => context.push(
                  AppRoutes.stationDetailPath(storyStationOne.slug),
                ),
              );
              final storyTwo = _NeighbourhoodStoryCard(
                station: storyStationTwo,
                onTap: () => context.push(
                  AppRoutes.stationDetailPath(storyStationTwo.slug),
                ),
              );

              if (isStacked) {
                return Column(
                  children: <Widget>[
                    storyOne,
                    const SizedBox(height: AppSpacing.md),
                    storyTwo,
                  ],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(child: storyOne),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: storyTwo),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.xl),

          // 10. Recently Explored Places (Session-accurate, never fabricated)
          const EditorialSectionHeader(
            eyebrow: 'YOUR TRAIL',
            title: 'Recently Explored',
          ),
          const SizedBox(height: AppSpacing.sm),
          if (recentlyExplored.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.warmParchment,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Text(
                'Places you open during this session appear here automatically—'
                'no pre-filled or synthetic browsing history.',
                style: textTheme.bodyMedium,
              ),
            )
          else
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: recentlyExplored
                  .map((cafe) {
                    return ActionChip(
                      avatar: const Icon(
                        Icons.history_rounded,
                        size: 16,
                        color: AppColors.burgundy,
                      ),
                      label: Text('${cafe.name} · ${cafe.stationName}'),
                      onPressed: () =>
                          context.push(AppRoutes.cafeDetailPath(cafe.id)),
                    );
                  })
                  .toList(growable: false),
            ),
        ],
      ),
    );
  }
}

class _HomeMastheadRow extends StatelessWidget {
  const _HomeMastheadRow({
    required this.textTheme,
    required this.stations,
    required this.activeStationSlug,
    required this.savedCount,
    required this.isSignedIn,
    required this.onSelectStation,
    required this.onOpenSaved,
    required this.onOpenAccount,
  });

  final TextTheme textTheme;
  final List<Station> stations;
  final String? activeStationSlug;
  final int savedCount;
  final bool isSignedIn;
  final ValueChanged<String?> onSelectStation;
  final VoidCallback onOpenSaved;
  final VoidCallback onOpenAccount;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              AppConstants.appName,
              style: textTheme.displayMedium?.copyWith(
                letterSpacing: 2.2,
                fontSize: 30,
              ),
            ),
            Text(
              'ISSUE NO. 01 · MUMBAI CAFE CULTURE & NEIGHBOURHOODS',
              style: AppTypography.eyebrow.copyWith(fontSize: 10),
            ),
          ],
        ),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            _LocationSelectorPill(
              stations: stations,
              selectedStationSlug: activeStationSlug,
              onSelected: onSelectStation,
            ),
            OutlinedButton.icon(
              onPressed: onOpenSaved,
              icon: const Icon(
                Icons.bookmark_outline_rounded,
                size: 17,
                color: AppColors.burgundy,
              ),
              label: Text('Saved ($savedCount)'),
            ),
            IconButton(
              tooltip: isSignedIn ? 'Member Profile' : 'Sign In',
              onPressed: onOpenAccount,
              icon: Icon(
                isSignedIn
                    ? Icons.person_rounded
                    : Icons.person_outline_rounded,
                size: 20,
                color: AppColors.deepEspresso,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LocationSelectorPill extends StatelessWidget {
  const _LocationSelectorPill({
    required this.stations,
    required this.selectedStationSlug,
    required this.onSelected,
  });

  final List<Station> stations;
  final String? selectedStationSlug;
  final ValueChanged<String?> onSelected;

  Station? _findBySlug(String slug) {
    for (final station in stations) {
      if (station.slug == slug) {
        return station;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final currentName = selectedStationSlug == null
        ? 'All Mumbai'
        : (_findBySlug(selectedStationSlug!)?.name ?? 'All Mumbai');

    final featuredChoices = DemoFixtures.featuredStationSlugs
        .map(_findBySlug)
        .whereType<Station>()
        .toList(growable: false);
    final selectorStations = featuredChoices.isNotEmpty
        ? featuredChoices
        : stations.take(6).toList(growable: false);

    return PopupMenuButton<String>(
      tooltip: 'Select Mumbai station focus',
      onSelected: (value) => onSelected(value == '__all__' ? null : value),
      itemBuilder: (context) => <PopupMenuEntry<String>>[
        const PopupMenuItem<String>(
          value: '__all__',
          child: Text('All Mumbai'),
        ),
        const PopupMenuDivider(),
        for (final station in selectorStations)
          PopupMenuItem<String>(
            value: station.slug,
            child: Text('${station.name} · ${station.editorialPersona}'),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: AppColors.lightCard,
          border: Border.all(color: AppColors.burnishedBrass),
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.location_on_outlined,
              size: 16,
              color: AppColors.burgundy,
            ),
            const SizedBox(width: 6),
            Text(currentName, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 17),
          ],
        ),
      ),
    );
  }
}

class _HeroNeighbourhoodSpotlight extends StatelessWidget {
  const _HeroNeighbourhoodSpotlight({
    required this.station,
    required this.onExploreStory,
  });

  final Station station;
  final VoidCallback onExploreStory;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Color(station.palette.heroBackgroundHex),
        border: Border.all(
          color: Color(station.palette.accentHex).withValues(alpha: 0.55),
          width: 1.2,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          EditorialPhotoFrame(
            aspectRatio: 16 / 9,
            showDemoBadge: false,
            plate: DemoGalleryPlate(
              plateTitle: '${station.name} · ${station.palette.motifLabel}',
              caption: station.editorialPersona,
              toneHex: station.palette.surfaceTintHex,
              accentHex: station.palette.accentHex,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'STATION SPOTLIGHT · EDITORIAL PERSONA',
            style: AppTypography.eyebrow.copyWith(
              color: Color(station.palette.accentHex),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${station.name} — ${station.editorialPersona}',
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(station.tagline, style: textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.sm),
          ElevatedButton.icon(
            onPressed: onExploreStory,
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(station.palette.accentHex),
              foregroundColor: AppColors.richWarmIvory,
            ),
            icon: const Icon(Icons.menu_book_outlined, size: 16),
            label: Text('Open ${station.name} Dossier'),
          ),
        ],
      ),
    );
  }
}

class _HiddenGemsEditorialBand extends StatelessWidget {
  const _HiddenGemsEditorialBand({
    required this.collection,
    required this.cafes,
    required this.savedIds,
    required this.isDemoMode,
    required this.onExploreAll,
    required this.onTapCafe,
    required this.onToggleSave,
  });

  final DiscoveryCollection collection;
  final List<CafePreview> cafes;
  final Set<String> savedIds;
  final bool isDemoMode;
  final VoidCallback onExploreAll;
  final ValueChanged<String> onTapCafe;
  final ValueChanged<String> onToggleSave;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Color(collection.surfaceHex),
        border: Border.all(
          color: AppColors.deepForestGreen.withValues(alpha: 0.45),
          width: 1.2,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: <Widget>[
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      collection.eyebrow,
                      style: AppTypography.eyebrow.copyWith(
                        color: Color(collection.accentHex),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(collection.name, style: textTheme.displayMedium),
                    const SizedBox(height: 4),
                    Text(collection.editorialNote, style: textTheme.bodyMedium),
                  ],
                ),
              ),
              OutlinedButton(
                onPressed: onExploreAll,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.deepForestGreen,
                  side: const BorderSide(color: AppColors.deepForestGreen),
                ),
                child: const Text('Explore Hidden Gems'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (cafes.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.lightCard.withValues(alpha: 0.78),
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Text(
                isDemoMode
                    ? 'No Hidden Gems demo previews match this station filter yet.'
                    : 'No published Hidden Gems cafes for this selection yet. Tap Explore Hidden Gems as venues go live.',
                style: textTheme.bodyMedium,
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final size = AppBreakpoints.sizeForWidth(constraints.maxWidth);
                final columns = switch (size) {
                  ScreenSize.mobile => 1,
                  ScreenSize.tablet => 2,
                  ScreenSize.desktop => 3,
                };
                return EditorialCardGrid(
                  columns: columns,
                  children: cafes
                      .take(3)
                      .map(
                        (cafe) => CafePreviewCard(
                          cafe: cafe,
                          isSaved: savedIds.contains(cafe.id),
                          onTap: () => onTapCafe(cafe.id),
                          onToggleSave: () => onToggleSave(cafe.id),
                        ),
                      )
                      .toList(growable: false),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _CollectionFeatureCard extends StatelessWidget {
  const _CollectionFeatureCard({
    required this.collection,
    required this.onTap,
    this.secondaryCollection,
    this.statusNote,
  });

  final DiscoveryCollection collection;
  final DiscoveryCollection? secondaryCollection;
  final String? statusNote;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accent = Color(collection.accentHex);

    return Material(
      color: Color(collection.surfaceHex),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                collection.eyebrow,
                style: AppTypography.eyebrow.copyWith(color: accent),
              ),
              const SizedBox(height: 6),
              Text(
                secondaryCollection == null
                    ? collection.name
                    : '${collection.name} & ${secondaryCollection!.name}',
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(collection.editorialNote, style: textTheme.bodyMedium),
              if (statusNote != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  statusNote!,
                  style: textTheme.bodySmall?.copyWith(color: accent),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      'Browse collection',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelLarge?.copyWith(color: accent),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_forward_rounded, size: 15, color: accent),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NearbyDiscoveryCallout extends StatelessWidget {
  const _NearbyDiscoveryCallout({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.deepOxblood,
        border: Border.all(color: AppColors.antiqueGold, width: 1.2),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Wrap(
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.md,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'LIVE RADIUS DISCOVERY · 1 TO 15 KM',
                  style: AppTypography.eyebrow.copyWith(
                    color: AppColors.pistachio,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'See what is around your corner right now.',
                  style: textTheme.headlineLarge?.copyWith(
                    color: AppColors.warmIvory,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Location permission is requested only when you activate '
                  'Nearby Discovery—with full manual station fallback if denied.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.champagneBeige,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.richWarmIvory,
              foregroundColor: AppColors.deepOxblood,
            ),
            icon: const Icon(Icons.near_me_outlined, size: 18),
            label: const Text('Open Nearby Discovery'),
          ),
        ],
      ),
    );
  }
}

class _NeighbourhoodStoryCard extends StatelessWidget {
  const _NeighbourhoodStoryCard({required this.station, required this.onTap});

  final Station station;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accent = Color(station.palette.accentHex);

    return Material(
      color: Color(station.palette.surfaceTintHex),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '${station.name.toUpperCase()} · ${station.editorialPersona.toUpperCase()}',
                style: AppTypography.eyebrow.copyWith(color: accent),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(station.tagline, style: textTheme.headlineMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(station.introduction, style: textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      'Read neighbourhood dossier',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelLarge?.copyWith(color: accent),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_forward_rounded, size: 15, color: accent),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeSearchBar extends StatelessWidget {
  const _HomeSearchBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: 'Search Mumbai cafes, railway stations, or moods',
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          side: const BorderSide(color: AppColors.borderStrong),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 14,
            ),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: AppColors.burgundy,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Try “cute cafe near Bandra under ₹500 for a first date”…',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warmParchment,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
                  ),
                  child: Text(
                    'Search',
                    style: textTheme.labelMedium?.copyWith(
                      fontSize: 11,
                      color: AppColors.deepEspresso,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeMoodCard extends StatelessWidget {
  const _HomeMoodCard({required this.mood, required this.onTap});

  final Mood mood;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      width: 214,
      child: Material(
        color: Color(mood.accentHex),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        mood.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge?.copyWith(
                          fontSize: 19,
                          color: AppColors.deepEspresso,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_outward_rounded,
                      size: 15,
                      color: AppColors.burgundy,
                    ),
                  ],
                ),
                Text(
                  mood.tagline,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
