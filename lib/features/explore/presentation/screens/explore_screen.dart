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
import 'package:vibora/features/cafes/domain/entities/cafe_preview.dart';
import 'package:vibora/features/explore/domain/entities/discovery_collection.dart';
import 'package:vibora/features/explore/domain/entities/station.dart';
import 'package:vibora/features/explore/presentation/providers/discovery_providers.dart';
import 'package:vibora/features/saved/presentation/providers/saved_cafes_provider.dart';

/// Multi-facet discovery workspace filtering by station, 20 collections,
/// moods, budget, cafe type, food/drink, facilities, and verified status.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  late final TextEditingController _queryController;
  bool _showAdvancedFilters = false;

  @override
  void initState() {
    super.initState();
    _queryController = TextEditingController(
      text: ref.read(exploreFilterProvider).query,
    );
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  void _syncControllerWithProvider(String providerQuery) {
    if (_queryController.text != providerQuery) {
      _queryController.text = providerQuery;
      _queryController.selection = TextSelection.collapsed(
        offset: providerQuery.length,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(exploreFilterProvider);
    final notifier = ref.read(exploreFilterProvider.notifier);
    final stationsAsync = ref.watch(stationsProvider);
    final collectionsAsync = ref.watch(discoveryCollectionsProvider);
    final moods = ref.watch(moodsProvider);
    final cafesAsync = ref.watch(filteredCafesProvider);
    final dataMode = ref.watch(discoveryDataSourceModeProvider);
    final isDemoMode = dataMode == DiscoveryDataSourceMode.demoFixtures;
    final savedIds = ref.watch(savedCafeIdsProvider);
    final textTheme = Theme.of(context).textTheme;

    _syncControllerWithProvider(filter.query);

    final loadedStations = stationsAsync.asData?.value;
    final loadedCollections = collectionsAsync.asData?.value;

    final Station? selectedStation =
        (filter.stationSlug != null && loadedStations != null)
        ? loadedStations
              .where((station) => station.slug == filter.stationSlug)
              .firstOrNull
        : null;

    final selectedMoodName = filter.moodSlug == null
        ? null
        : DemoFixtures.moodBySlug(filter.moodSlug!)?.name;

    String? selectedCollectionName;
    if (filter.collectionSlug != null && loadedCollections != null) {
      for (final col in loadedCollections) {
        if (col.slug == filter.collectionSlug) {
          selectedCollectionName = col.name;
          break;
        }
      }
    }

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
          EditorialSectionHeader(
            eyebrow: 'DISCOVERY ARCHIVE',
            title: 'Explore Mumbai',
            subtitle:
                'Filter across suburban stations, 20 discovery collections, '
                'budgets, food craft, and facilities.',
            actionLabel: loadedStations == null
                ? 'All stations'
                : 'All ${loadedStations.length} stations',
            onActionTap: () => context.push(AppRoutes.stations),
          ),
          if (isDemoMode) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            const DemoNoticeBanner(compact: true),
          ],
          const SizedBox(height: AppSpacing.md),

          // Search + Advanced Filter Toggle + Loading Preview Toggle
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              SizedBox(
                width: 460,
                child: TextField(
                  controller: _queryController,
                  onChanged: notifier.setQuery,
                  decoration: InputDecoration(
                    hintText: 'Filter by name, station, mood, or collection…',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: AppColors.burgundy,
                    ),
                    suffixIcon: filter.query.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear query',
                            onPressed: () {
                              _queryController.clear();
                              notifier.setQuery('');
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          )
                        : null,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => setState(
                  () => _showAdvancedFilters = !_showAdvancedFilters,
                ),
                icon: Icon(
                  _showAdvancedFilters
                      ? Icons.tune_rounded
                      : Icons.tune_outlined,
                  size: 16,
                ),
                label: Text(
                  _showAdvancedFilters ? 'Hide filters' : 'More filters',
                ),
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    notifier.setSimulatingLoading(!filter.isSimulatingLoading),
                icon: Icon(
                  filter.isSimulatingLoading
                      ? Icons.visibility_rounded
                      : Icons.hourglass_bottom_rounded,
                  size: 16,
                ),
                label: Text(
                  filter.isSimulatingLoading ? 'Show cards' : 'Loading state',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Discovery Collections Strip (20 categories)
          Text('COLLECTION', style: AppTypography.eyebrow),
          const SizedBox(height: AppSpacing.xs),
          collectionsAsync.when(
            loading: () => const SizedBox(
              height: 40,
              child: Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
            error: (error, stackTrace) => ErrorStateView.fromException(
              error: SupabaseErrorMapper.map(error, stackTrace),
              compact: true,
              onRetry: () => ref.invalidate(discoveryCollectionsProvider),
            ),
            data: (List<DiscoveryCollection> collections) => SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: collections.length + 1,
                separatorBuilder: (context, index) =>
                    const SizedBox(width: AppSpacing.xs),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return ChoiceChip(
                      label: const Text('All collections'),
                      selected: filter.collectionSlug == null,
                      showCheckmark: false,
                      onSelected: (_) => notifier.selectCollection(null),
                    );
                  }
                  final col = collections[index - 1];
                  return ChoiceChip(
                    label: Text(col.name),
                    selected: filter.collectionSlug == col.slug,
                    showCheckmark: false,
                    onSelected: (_) => notifier.selectCollection(col.slug),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Individual Station Strip
          Text('STATION', style: AppTypography.eyebrow),
          const SizedBox(height: AppSpacing.xs),
          stationsAsync.when(
            loading: () => const SizedBox(
              height: 40,
              child: Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
            error: (error, stackTrace) => ErrorStateView.fromException(
              error: SupabaseErrorMapper.map(error, stackTrace),
              compact: true,
              onRetry: () => ref.invalidate(stationsProvider),
            ),
            data: (List<Station> stations) => SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: stations.length + 1,
                separatorBuilder: (context, index) =>
                    const SizedBox(width: AppSpacing.xs),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return ChoiceChip(
                      label: const Text('All stations'),
                      selected: filter.stationSlug == null,
                      showCheckmark: false,
                      onSelected: (_) => notifier.selectStation(null),
                    );
                  }
                  final station = stations[index - 1];
                  return ChoiceChip(
                    label: Text(station.name),
                    selected: filter.stationSlug == station.slug,
                    showCheckmark: false,
                    onSelected: (_) => notifier.selectStation(station.slug),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Mood Strip
          Text('MOOD', style: AppTypography.eyebrow),
          const SizedBox(height: AppSpacing.xs),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: moods.length + 1,
              separatorBuilder: (context, index) =>
                  const SizedBox(width: AppSpacing.xs),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return ChoiceChip(
                    label: const Text('All moods'),
                    selected: filter.moodSlug == null,
                    showCheckmark: false,
                    onSelected: (_) => notifier.selectMood(null),
                  );
                }
                final mood = moods[index - 1];
                return ChoiceChip(
                  label: Text(mood.name),
                  selected: filter.moodSlug == mood.slug,
                  showCheckmark: false,
                  onSelected: (_) => notifier.selectMood(mood.slug),
                );
              },
            ),
          ),

          // Expandable Multi-Facet Filter Drawer (Budget, Food, Type, Facilities, Rating, Open Status)
          if (_showAdvancedFilters) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.warmParchment,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('BUDGET', style: AppTypography.eyebrow),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: BudgetBracket.values
                        .map((budget) {
                          return ChoiceChip(
                            label: Text(budget.label),
                            selected: filter.budgetBracket == budget,
                            showCheckmark: false,
                            onSelected: (_) => notifier.selectBudget(budget),
                          );
                        })
                        .toList(growable: false),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('FOOD & DRINK', style: AppTypography.eyebrow),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: FoodDrinkCategory.values
                        .map((food) {
                          return ChoiceChip(
                            label: Text(food.label),
                            selected: filter.foodCategory == food,
                            showCheckmark: false,
                            onSelected: (_) =>
                                notifier.selectFoodCategory(food),
                          );
                        })
                        .toList(growable: false),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('CAFE TYPE', style: AppTypography.eyebrow),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: CafeType.values
                        .map((type) {
                          return ChoiceChip(
                            label: Text(type.label),
                            selected: filter.cafeType == type,
                            showCheckmark: false,
                            onSelected: (_) => notifier.selectCafeType(type),
                          );
                        })
                        .toList(growable: false),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('FACILITIES', style: AppTypography.eyebrow),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: CafeFacility.values
                        .map((facility) {
                          return FilterChip(
                            label: Text(facility.label),
                            selected: filter.facilities.contains(facility),
                            showCheckmark: false,
                            onSelected: (_) =>
                                notifier.toggleFacility(facility),
                          );
                        })
                        .toList(growable: false),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'VERIFIED STATUS & RATING (REQUIRES LIVE DATA)',
                    style: AppTypography.eyebrow,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: <Widget>[
                      FilterChip(
                        label: const Text('Open now (verified hours)'),
                        selected: filter.onlyOpenNow,
                        showCheckmark: false,
                        onSelected: (_) => notifier.toggleOpenNow(),
                      ),
                      ChoiceChip(
                        label: const Text('Verified 4.0+'),
                        selected: filter.minVerifiedRating == 4.0,
                        showCheckmark: false,
                        onSelected: (_) => notifier.selectMinRating(4.0),
                      ),
                      ChoiceChip(
                        label: const Text('Verified 4.5+'),
                        selected: filter.minVerifiedRating == 4.5,
                        showCheckmark: false,
                        onSelected: (_) => notifier.selectMinRating(4.5),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.near_me_outlined, size: 15),
                        label: const Text('Distance radius (Nearby tab)'),
                        onPressed: () => context.go(AppRoutes.nearby),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.lg),
          const Divider(),
          const SizedBox(height: AppSpacing.md),

          // Active Result Summary & Station Dossier Shortcut
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                cafesAsync.when(
                  data: (cafes) => _buildSummaryLabel(
                    count: cafes.length,
                    isDemoMode: isDemoMode,
                    stationName: selectedStation?.name,
                    collectionName: selectedCollectionName,
                    moodName: selectedMoodName,
                  ),
                  loading: () => 'Loading Mumbai cafes…',
                  error: (e, st) => 'Unable to load Mumbai cafes',
                ),
                style: textTheme.labelLarge,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (selectedStation != null)
                    TextButton.icon(
                      onPressed: () => context.push(
                        AppRoutes.stationDetailPath(selectedStation.slug),
                      ),
                      icon: const Icon(Icons.menu_book_outlined, size: 15),
                      label: Text('${selectedStation.name} story'),
                    ),
                  if (filter.hasActiveFilters)
                    TextButton(
                      onPressed: () {
                        _queryController.clear();
                        notifier.clearAll();
                      },
                      child: const Text('Reset filters'),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Results / Loading / Empty State
          LayoutBuilder(
            builder: (context, constraints) {
              final size = AppBreakpoints.sizeForWidth(constraints.maxWidth);
              final columns = switch (size) {
                ScreenSize.mobile => 1,
                ScreenSize.tablet => 2,
                ScreenSize.desktop => 3,
              };

              if (filter.isSimulatingLoading) {
                return LoadingSkeletonGrid(columns: columns, itemCount: 3);
              }

              return cafesAsync.when(
                loading: () =>
                    LoadingSkeletonGrid(columns: columns, itemCount: 3),
                error: (error, stackTrace) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: ErrorStateView.fromException(
                    error: SupabaseErrorMapper.map(error, stackTrace),
                    onRetry: () => ref.invalidate(cafesProvider),
                  ),
                ),
                data: (cafes) {
                  if (cafes.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xl,
                      ),
                      child: EmptyStateView(
                        icon: Icons.coffee_outlined,
                        title: selectedStation != null
                            ? (isDemoMode
                                  ? 'No demo previews near ${selectedStation.name} yet'
                                  : 'No published cafes near ${selectedStation.name} yet')
                            : (isDemoMode
                                  ? 'No matching verified or demo entries'
                                  : 'No matching published cafes'),
                        description:
                            filter.onlyOpenNow ||
                                filter.minVerifiedRating != null
                            ? 'Open-now and rating filters only match verified '
                                  'venues with real hours and ratings.'
                            : 'Adjust or clear your active filters to view '
                                  'available cafes, or read a station’s '
                                  'neighbourhood story.',
                        actionLabel: 'Clear all filters',
                        onAction: () {
                          _queryController.clear();
                          notifier.clearAll();
                        },
                      ),
                    );
                  }

                  return EditorialCardGrid(
                    columns: columns,
                    children: cafes
                        .map(
                          (cafe) => CafePreviewCard(
                            cafe: cafe,
                            isSaved: savedIds.contains(cafe.id),
                            onTap: () {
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
              );
            },
          ),
        ],
      ),
    );
  }

  String _buildSummaryLabel({
    required int count,
    required bool isDemoMode,
    String? stationName,
    String? collectionName,
    String? moodName,
  }) {
    final unit = isDemoMode
        ? 'demo ${count == 1 ? 'preview' : 'previews'}'
        : (count == 1 ? 'cafe' : 'cafes');
    final parts = <String>['$count $unit'];
    if (stationName != null) {
      parts.add('near $stationName');
    }
    if (collectionName != null) {
      parts.add('in $collectionName');
    }
    if (moodName != null) {
      parts.add('for $moodName');
    }
    return parts.join(' · ');
  }
}
