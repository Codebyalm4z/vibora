import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/router/app_routes.dart';
import 'package:vibora/app/theme/app_colors.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/app/theme/app_typography.dart';
import 'package:vibora/core/demo/demo_fixtures.dart';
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
import 'package:vibora/core/widgets/station_chip_card.dart';
import 'package:vibora/features/cafes/domain/entities/cafe_preview.dart';
import 'package:vibora/features/explore/domain/entities/discovery_collection.dart';
import 'package:vibora/features/explore/domain/entities/station.dart';
import 'package:vibora/features/explore/presentation/providers/discovery_providers.dart';
import 'package:vibora/features/moods/domain/entities/mood.dart';
import 'package:vibora/features/saved/presentation/providers/saved_cafes_provider.dart';

/// Intelligent discovery search supporting stations, neighbourhoods, food &
/// drinks, moods, budgets, facilities, and natural-language filter queries.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ref.read(searchProvider).query);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applySearchTerm(String term) {
    _controller.text = term;
    _controller.selection = TextSelection.collapsed(offset: term.length);
    ref.read(searchProvider.notifier).submitQuery(term);
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);
    final searchNotifier = ref.read(searchProvider.notifier);
    final parsedIntent = ref.watch(parsedSearchIntentProvider);
    final stationsAsync = ref.watch(stationsProvider);
    final collectionsAsync = ref.watch(discoveryCollectionsProvider);
    final cafesAsync = ref.watch(cafesProvider);
    final dataMode = ref.watch(discoveryDataSourceModeProvider);
    final isDemoMode = dataMode == DiscoveryDataSourceMode.demoFixtures;
    final stations = stationsAsync.asData?.value ?? const <Station>[];
    final collections =
        collectionsAsync.asData?.value ?? const <DiscoveryCollection>[];
    final cafes = cafesAsync.asData?.value ?? const <CafePreview>[];
    final moods = ref.watch(moodsProvider);
    final savedIds = ref.watch(savedCafeIdsProvider);

    if (_controller.text != searchState.query) {
      _controller.text = searchState.query;
      _controller.selection = TextSelection.collapsed(
        offset: searchState.query.length,
      );
    }

    final query = searchState.query.trim().toLowerCase();

    final List<Station> matchingStations = query.isEmpty
        ? const <Station>[]
        : stations
              .where(
                (s) =>
                    s.name.toLowerCase().contains(query) ||
                    s.editorialPersona.toLowerCase().contains(query) ||
                    (parsedIntent.station?.slug == s.slug),
              )
              .toList(growable: false);

    final List<DiscoveryCollection> matchingCollections = query.isEmpty
        ? const <DiscoveryCollection>[]
        : collections
              .where(
                (c) =>
                    c.name.toLowerCase().contains(query) ||
                    c.tagline.toLowerCase().contains(query) ||
                    parsedIntent.collectionSlugs.contains(c.slug),
              )
              .toList(growable: false);

    final List<Mood> matchingMoods = query.isEmpty
        ? const <Mood>[]
        : moods
              .where(
                (m) =>
                    m.name.toLowerCase().contains(query) ||
                    m.tagline.toLowerCase().contains(query),
              )
              .toList(growable: false);

    final List<CafePreview> matchingCafes = query.isEmpty
        ? const <CafePreview>[]
        : cafes
              .where((cafe) {
                if (parsedIntent.budgetBracket != null &&
                    cafe.budgetBracket != parsedIntent.budgetBracket) {
                  return false;
                }
                if (parsedIntent.hasDetectedFilters) {
                  var score = 0;
                  if (parsedIntent.station != null &&
                      cafe.matchesStationSlug(parsedIntent.station!.slug)) {
                    score++;
                  }
                  if (parsedIntent.budgetBracket != null &&
                      cafe.budgetBracket == parsedIntent.budgetBracket) {
                    score++;
                  }
                  if (parsedIntent.collectionSlugs.any(
                    cafe.collectionSlugs.contains,
                  )) {
                    score++;
                  }
                  if (parsedIntent.foodCategories.any(
                    cafe.foodCategories.contains,
                  )) {
                    score++;
                  }
                  if (score > 0) {
                    return true;
                  }
                }
                final moodMatch = cafe.moodSlugs.any((slug) {
                  final mood = DemoFixtures.moodBySlug(slug);
                  return slug.contains(query) ||
                      (mood?.name.toLowerCase().contains(query) ?? false);
                });
                final collectionMatch = cafe.collectionSlugs.any((slug) {
                  DiscoveryCollection? col;
                  for (final item in collections) {
                    if (item.slug == slug) {
                      col = item;
                      break;
                    }
                  }
                  return slug.contains(query) ||
                      (col?.name.toLowerCase().contains(query) ?? false);
                });
                final stationMatch =
                    cafe.stationName.toLowerCase().contains(query) ||
                    cafe.stationLinks.any(
                      (link) => link.stationName.toLowerCase().contains(query),
                    );
                return cafe.name.toLowerCase().contains(query) ||
                    stationMatch ||
                    cafe.editorialSummary.toLowerCase().contains(query) ||
                    moodMatch ||
                    collectionMatch;
              })
              .toList(growable: false);

    final hasNoMatches =
        query.isNotEmpty &&
        !cafesAsync.isLoading &&
        !cafesAsync.hasError &&
        matchingStations.isEmpty &&
        matchingCollections.isEmpty &&
        matchingMoods.isEmpty &&
        matchingCafes.isEmpty;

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
          const EditorialSectionHeader(
            eyebrow: 'DISCOVERY SEARCH',
            title: 'Find Your Space',
            subtitle:
                'Search by station, neighbourhood, mood, budget, food, or '
                'try a natural-language query.',
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onChanged: searchNotifier.updateQuery,
            onSubmitted: searchNotifier.submitQuery,
            decoration: InputDecoration(
              hintText: 'Try "Find me a cute cafe near Bandra under ₹500 for a first date"',
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 20,
                color: AppColors.burgundy,
              ),
              suffixIcon: searchState.query.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _controller.clear();
                        searchNotifier.updateQuery('');
                      },
                      icon: const Icon(Icons.close_rounded, size: 18),
                    )
                  : null,
            ),
          ),
          if (isDemoMode) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            const DemoNoticeBanner(compact: true),
          ],
          if (stationsAsync.hasError ||
              collectionsAsync.hasError ||
              cafesAsync.hasError) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            ErrorStateView.fromException(
              error: SupabaseErrorMapper.map(
                stationsAsync.error ??
                    collectionsAsync.error ??
                    cafesAsync.error!,
              ),
              compact: true,
              onRetry: () {
                if (stationsAsync.hasError) {
                  ref.invalidate(stationsProvider);
                }
                if (collectionsAsync.hasError) {
                  ref.invalidate(discoveryCollectionsProvider);
                }
                if (cafesAsync.hasError) {
                  ref.invalidate(cafesProvider);
                }
              },
            ),
          ],
          const SizedBox(height: AppSpacing.lg),

          // Detected Structured Intent Chips (Deterministic query parsing)
          if (query.isNotEmpty && parsedIntent.hasDetectedFilters) ...<Widget>[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.warmParchment,
                border: Border.all(color: AppColors.borderStrong),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'DETECTED QUERY FILTERS (RULE-BASED MATCHING)',
                    style: AppTypography.eyebrow,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: <Widget>[
                      if (parsedIntent.station != null)
                        Chip(
                          label: Text('Station: ${parsedIntent.station!.name}'),
                        ),
                      if (parsedIntent.budgetBracket != null)
                        Chip(
                          label: Text(
                            'Budget: ${parsedIntent.budgetBracket!.label}',
                          ),
                        ),
                      for (final slug in parsedIntent.collectionSlugs)
                        Chip(
                          label: Text(
                            collections
                                    .where((c) => c.slug == slug)
                                    .map((c) => c.name)
                                    .firstOrNull ??
                                slug,
                          ),
                        ),
                      for (final food in parsedIntent.foodCategories)
                        Chip(label: Text('Menu: ${food.label}')),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    onPressed: () {
                      ref
                          .read(exploreFilterProvider.notifier)
                          .applyPreset(
                            stationSlug: parsedIntent.station?.slug,
                            budgetBracket: parsedIntent.budgetBracket,
                            collectionSlug: parsedIntent.collectionSlugs.isEmpty
                                ? null
                                : parsedIntent.collectionSlugs.first,
                            foodCategory: parsedIntent.foodCategories.isEmpty
                                ? null
                                : parsedIntent.foodCategories.first,
                            facilities: parsedIntent.facilities.toSet(),
                          );
                      context.go(AppRoutes.explore);
                    },
                    icon: const Icon(Icons.explore_outlined, size: 16),
                    label: const Text('Apply detected filters in Explore'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          if (query.isEmpty) ...<Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text('RECENT SEARCHES', style: AppTypography.eyebrow),
                ),
                if (searchState.recentSearches.isNotEmpty)
                  TextButton(
                    onPressed: searchNotifier.clearRecent,
                    child: const Text('Clear all'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            if (searchState.recentSearches.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: EmptyStateView(
                  icon: Icons.search_rounded,
                  title: 'No recent searches',
                  description:
                      'Type a Mumbai station, food craving, budget, or mood '
                      'below to explore.',
                ),
              )
            else
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: searchState.recentSearches
                    .map((term) {
                      return InputChip(
                        label: Text(term),
                        avatar: const Icon(
                          Icons.history_rounded,
                          size: 16,
                          color: AppColors.burgundy,
                        ),
                        onPressed: () => _applySearchTerm(term),
                        onDeleted: () => searchNotifier.removeRecent(term),
                      );
                    })
                    .toList(growable: false),
              ),
            const SizedBox(height: AppSpacing.xl),
            Text('SUGGESTED QUERIES', style: AppTypography.eyebrow),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children:
                  const <String>[
                        'Churchgate',
                        'Bandra',
                        'Thane',
                        'Matcha near Khar Road',
                        'Work friendly Lower Parel',
                        'Under ₹300 Dadar',
                      ]
                      .map((term) {
                        return ActionChip(
                          label: Text(term),
                          onPressed: () => _applySearchTerm(term),
                        );
                      })
                      .toList(growable: false),
            ),
          ] else if (hasNoMatches) ...<Widget>[
            EmptyStateView(
              icon: Icons.search_off_rounded,
              title: 'No results for "${searchState.query.trim()}"',
              description:
                  'Try an individual Mumbai station (Bandra, CSMT, Thane, '
                  'Vashi), a collection like Hidden Gems, or a budget like '
                  'under ₹500.',
              actionLabel: 'Clear search',
              onAction: () {
                _controller.clear();
                searchNotifier.updateQuery('');
              },
            ),
          ] else ...<Widget>[
            if (matchingStations.isNotEmpty) ...<Widget>[
              Text(
                'STATIONS & NEIGHBOURHOODS (${matchingStations.length})',
                style: AppTypography.eyebrow,
              ),
              const SizedBox(height: AppSpacing.sm),
              LayoutBuilder(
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
                    horizontalSpacing: AppSpacing.sm,
                    verticalSpacing: AppSpacing.sm,
                    children: matchingStations
                        .map(
                          (station) => StationChipCard(
                            station: station,
                            onTap: () {
                              searchNotifier.submitQuery(searchState.query);
                              context.push(
                                AppRoutes.stationDetailPath(station.slug),
                              );
                            },
                          ),
                        )
                        .toList(growable: false),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
            if (matchingCollections.isNotEmpty) ...<Widget>[
              Text(
                'COLLECTIONS (${matchingCollections.length})',
                style: AppTypography.eyebrow,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: matchingCollections
                    .map((col) {
                      return ActionChip(
                        backgroundColor: Color(col.surfaceHex),
                        label: Text('${col.name} · ${col.tagline}'),
                        onPressed: () {
                          searchNotifier.submitQuery(searchState.query);
                          ref
                              .read(exploreFilterProvider.notifier)
                              .applyPreset(collectionSlug: col.slug);
                          context.go(AppRoutes.explore);
                        },
                      );
                    })
                    .toList(growable: false),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
            if (matchingMoods.isNotEmpty) ...<Widget>[
              Text(
                'MOODS (${matchingMoods.length})',
                style: AppTypography.eyebrow,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: matchingMoods
                    .map((mood) {
                      return ActionChip(
                        backgroundColor: Color(mood.accentHex),
                        label: Text('${mood.name} · ${mood.tagline}'),
                        onPressed: () {
                          searchNotifier.submitQuery(searchState.query);
                          ref
                              .read(exploreFilterProvider.notifier)
                              .applyPreset(moodSlug: mood.slug);
                          context.go(AppRoutes.explore);
                        },
                      );
                    })
                    .toList(growable: false),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
            if (query.isNotEmpty &&
                cafesAsync.isLoading &&
                matchingCafes.isEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              const LoadingSkeletonGrid(columns: 3, itemCount: 3),
            ] else if (matchingCafes.isNotEmpty) ...<Widget>[
              Text(
                isDemoMode
                    ? 'DEMO CAFE PREVIEWS (${matchingCafes.length})'
                    : 'CAFES (${matchingCafes.length})',
                style: AppTypography.eyebrow,
              ),
              const SizedBox(height: AppSpacing.sm),
              LayoutBuilder(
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
                    children: matchingCafes
                        .map(
                          (cafe) => CafePreviewCard(
                            cafe: cafe,
                            isSaved: savedIds.contains(cafe.id),
                            onTap: () {
                              searchNotifier.submitQuery(searchState.query);
                              ref
                                  .read(
                                    recentlyExploredCafeIdsProvider.notifier,
                                  )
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
            ],
          ],
        ],
      ),
    );
  }
}
