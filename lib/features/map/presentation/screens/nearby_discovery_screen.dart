import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/router/app_routes.dart';
import 'package:vibora/app/theme/app_colors.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/app/theme/app_typography.dart';
import 'package:vibora/core/demo/demo_fixtures.dart';
import 'package:vibora/core/layout/app_breakpoints.dart';
import 'package:vibora/core/widgets/cafe_preview_card.dart';
import 'package:vibora/core/widgets/editorial_card_grid.dart';
import 'package:vibora/core/widgets/editorial_page_body.dart';
import 'package:vibora/core/widgets/editorial_section_header.dart';
import 'package:vibora/core/widgets/empty_state_view.dart';
import 'package:vibora/core/widgets/error_state_view.dart';
import 'package:vibora/core/widgets/loading_skeleton.dart';
import 'package:vibora/features/cafes/domain/repositories/cafe_repository.dart';
import 'package:vibora/features/explore/domain/entities/station.dart';
import 'package:vibora/features/explore/presentation/providers/discovery_providers.dart';
import 'package:vibora/features/map/presentation/providers/nearby_discovery_provider.dart';
import 'package:vibora/features/saved/presentation/providers/saved_cafes_provider.dart';

/// On-demand live location cafe discovery screen with radius controls,
/// quick food/intent chips, map/list toggles, and manual station fallback.
class NearbyDiscoveryScreen extends ConsumerStatefulWidget {
  const NearbyDiscoveryScreen({super.key});

  @override
  ConsumerState<NearbyDiscoveryScreen> createState() =>
      _NearbyDiscoveryScreenState();
}

class _NearbyDiscoveryScreenState extends ConsumerState<NearbyDiscoveryScreen> {
  final TextEditingController _keywordController = TextEditingController();

  @override
  void dispose() {
    _keywordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(nearbyDiscoveryProvider);
    final notifier = ref.read(nearbyDiscoveryProvider.notifier);
    final savedIds = ref.watch(savedCafeIdsProvider);
    final stations =
        ref.watch(stationsProvider).asData?.value ?? const <Station>[];
    final textTheme = Theme.of(context).textTheme;

    return EditorialPageBody(
      onRefresh: state.phase == NearbyFlowPhase.granted
          ? notifier.retrySearch
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const EditorialSectionHeader(
            eyebrow: 'LIVE RADIUS DISCOVERY',
            title: 'Cafes Near You',
            subtitle:
                'Activated only when you tap below—never tracked in the '
                'background. Select a 1–15 km radius or browse manually by station.',
          ),
          const SizedBox(height: AppSpacing.lg),

          // Search + Quick Intent Chips (Coffee, Matcha, Cold Brew, etc.)
          TextField(
            controller: _keywordController,
            onChanged: notifier.setKeyword,
            decoration: InputDecoration(
              hintText:
                  'Search nearby for coffee, matcha, cold brew, brunch, quiet…',
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 20,
                color: AppColors.burgundy,
              ),
              suffixIcon: state.keyword.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear nearby search',
                      onPressed: () {
                        _keywordController.clear();
                        notifier.setKeyword('');
                      },
                      icon: const Icon(Icons.close_rounded, size: 18),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: NearbyDiscoveryNotifier.quickIntentChips
                .map((chip) {
                  return ChoiceChip(
                    label: Text(chip),
                    selected: state.selectedFoodChip == chip,
                    showCheckmark: false,
                    onSelected: (_) => notifier.selectFoodChip(chip),
                  );
                })
                .toList(growable: false),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Radius, Sort & View Controls
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.warmParchment,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.md,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('RADIUS', style: AppTypography.eyebrow),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      children: NearbyDiscoveryNotifier.radiusOptionsKm
                          .map((km) {
                            return ChoiceChip(
                              label: Text('$km km'),
                              selected: state.radiusKm == km,
                              showCheckmark: false,
                              onSelected: (_) => notifier.setRadius(km),
                            );
                          })
                          .toList(growable: false),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('SORT BY', style: AppTypography.eyebrow),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      children: NearbySortOrder.values
                          .map((sort) {
                            return ChoiceChip(
                              label: Text(sort.label),
                              selected: state.sortOrder == sort,
                              showCheckmark: false,
                              onSelected: (_) => notifier.setSortOrder(sort),
                            );
                          })
                          .toList(growable: false),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('VIEW', style: AppTypography.eyebrow),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      children: NearbyViewMode.values
                          .map((mode) {
                            return ChoiceChip(
                              label: Text(mode.label),
                              selected: state.viewMode == mode,
                              showCheckmark: false,
                              onSelected: (_) => notifier.setViewMode(mode),
                            );
                          })
                          .toList(growable: false),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Permission & Provider State Machine
          switch (state.phase) {
            NearbyFlowPhase.awaitingActivation => _PermissionIntroCard(
              radiusKm: state.radiusKm,
              onEnable: notifier.activateNearbyDiscovery,
            ),
            NearbyFlowPhase.requestingPermission => Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: AppColors.softCream,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: const Column(
                children: <Widget>[
                  CircularProgressIndicator(strokeWidth: 2),
                  SizedBox(height: AppSpacing.md),
                  Text('Checking device location permission…'),
                ],
              ),
            ),
            NearbyFlowPhase.granted => _GrantedNearbyView(
              state: state,
              savedIds: savedIds,
              onBrowseStations: () => context.push(AppRoutes.stations),
              onRetrySearch: notifier.retrySearch,
              onTapCafe: (id) {
                ref
                    .read(recentlyExploredCafeIdsProvider.notifier)
                    .recordCafe(id);
                context.push(AppRoutes.cafeDetailPath(id));
              },
              onToggleSave: (id) =>
                  ref.read(savedCafeIdsProvider.notifier).toggle(id),
            ),
            NearbyFlowPhase.denied ||
            NearbyFlowPhase.deniedForever ||
            NearbyFlowPhase.serviceDisabled => _PermissionDeniedFallback(
              phase: state.phase,
              stations: stations,
              manualStationSlug: state.manualStationSlug,
              onRetryPermission: notifier.activateNearbyDiscovery,
              onSelectManualStation: (slug) {
                notifier.selectManualStation(slug);
              },
              onOpenStationDossier: (slug) =>
                  context.push(AppRoutes.stationDetailPath(slug)),
              onOpenExploreForStation: (slug) {
                ref
                    .read(exploreFilterProvider.notifier)
                    .applyPreset(stationSlug: slug);
                context.go(AppRoutes.explore);
              },
            ),
          },

          const SizedBox(height: AppSpacing.xl),
          const Divider(),
          const SizedBox(height: AppSpacing.lg),

          // Always-available manual area / station quick selector
          Text('MANUAL STATION & AREA FALLBACK', style: AppTypography.eyebrow),
          const SizedBox(height: 4),
          Text(
            'Prefer browsing without GPS? Jump directly into any Mumbai '
            'station neighbourhood.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: DemoFixtures.featuredStationSlugs
                .map((slug) {
                  for (final s in stations) {
                    if (s.slug == slug) {
                      return s;
                    }
                  }
                  return null;
                })
                .whereType<Station>()
                .map((station) {
                  return ActionChip(
                    label: Text(station.name),
                    onPressed: () =>
                        context.push(AppRoutes.stationDetailPath(station.slug)),
                  );
                })
                .toList(growable: false),
          ),
        ],
      ),
    );
  }
}

class _PermissionIntroCard extends StatelessWidget {
  const _PermissionIntroCard({required this.radiusKm, required this.onEnable});

  final int radiusKm;
  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.softCream,
        border: Border.all(color: AppColors.borderStrong),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('LOCATION PERMISSION EXPLANATION', style: AppTypography.eyebrow),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Find cafes within $radiusKm km of where you are',
            style: textTheme.headlineLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'VIBORA uses your approximate position only while this screen is '
            'open to calculate real distances and sort nearby verified '
            'venues. We never track you in the background, and you can browse '
            'any Mumbai station manually at any time.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          ElevatedButton.icon(
            onPressed: onEnable,
            icon: const Icon(Icons.my_location_rounded, size: 18),
            label: const Text('Enable Nearby Discovery'),
          ),
        ],
      ),
    );
  }
}

class _GrantedNearbyView extends StatelessWidget {
  const _GrantedNearbyView({
    required this.state,
    required this.savedIds,
    required this.onBrowseStations,
    required this.onRetrySearch,
    required this.onTapCafe,
    required this.onToggleSave,
  });

  final NearbyDiscoveryState state;
  final Set<String> savedIds;
  final VoidCallback onBrowseStations;
  final VoidCallback onRetrySearch;
  final ValueChanged<String> onTapCafe;
  final ValueChanged<String> onToggleSave;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final result = state.searchResult;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.mutedPistachio.withValues(alpha: 0.45),
            border: Border.all(
              color: AppColors.deepForestGreen.withValues(alpha: 0.55),
            ),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.check_circle_outline_rounded,
                size: 18,
                color: AppColors.deepForestGreen,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Location active · Searching ${state.radiusKm} km radius '
                  '(${state.latitude?.toStringAsFixed(3)}, '
                  '${state.longitude?.toStringAsFixed(3)}) · '
                  'Sorted by ${state.sortOrder.label} · '
                  '${state.viewMode.label} view',
                  style: textTheme.labelLarge,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (state.isRefreshing)
          const LoadingSkeletonGrid(columns: 3, itemCount: 3)
        else if (result == null ||
            result.status ==
                NearbySearchStatus.unconnectedProvider) ...<Widget>[
          if (state.viewMode == NearbyViewMode.map)
            Container(
              width: double.infinity,
              height: 220,
              margin: const EdgeInsets.only(bottom: AppSpacing.lg),
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.warmParchment,
                border: Border.all(color: AppColors.borderStrong),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Icon(
                    Icons.map_outlined,
                    size: 28,
                    color: AppColors.burgundy,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Live Map Canvas Ready (${state.radiusKm} km Radius)',
                    style: textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pins render once verified cafe coordinates are returned by '
                    'the backend provider—never plotting fake markers.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          EmptyStateView(
            icon: Icons.cloud_off_outlined,
            title: 'Verified Nearby Provider Not Connected Yet',
            description:
                result?.providerMessage ??
                'Live distance search requires a verified venue coordinate '
                    'provider. VIBORA does not invent fake nearby results.',
            actionLabel: 'Browse Mumbai Stations Instead',
            onAction: onBrowseStations,
          ),
        ] else if (result.status == NearbySearchStatus.error)
          ErrorStateView(
            title: 'Could not load nearby cafes',
            description:
                result.providerMessage ??
                'Unable to reach VIBORA nearby search right now.',
            onRetry: onRetrySearch,
          )
        else if (result.matches.isEmpty)
          EmptyStateView(
            icon: Icons.near_me_outlined,
            title: 'No published cafes within ${state.radiusKm} km yet',
            description: result.providerMessage ?? 'Try increasing your radius or selecting a Mumbai station manually.',
            actionLabel: 'Browse Mumbai Stations Instead',
            onAction: onBrowseStations,
          )
        else ...<Widget>[
          if (state.viewMode == NearbyViewMode.map)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: AppSpacing.lg),
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.warmParchment,
                border: Border.all(color: AppColors.borderStrong),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'COORDINATE SUMMARY (${result.matches.length} MATCHES WITHIN ${state.radiusKm} KM)',
                    style: AppTypography.eyebrow,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final match in result.matches)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: InkWell(
                        onTap: () => onTapCafe(match.cafe.id),
                        child: Row(
                          children: <Widget>[
                            const Icon(
                              Icons.location_on_outlined,
                              size: 16,
                              color: AppColors.royalBurgundy,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${match.cafe.name} · ${match.cafe.stationName}',
                                style: textTheme.labelLarge,
                              ),
                            ),
                            Text(
                              '${match.distanceKm.toStringAsFixed(2)} km'
                              '${match.cafe.latitude != null && match.cafe.longitude != null ? ' (${match.cafe.latitude!.toStringAsFixed(4)}, ${match.cafe.longitude!.toStringAsFixed(4)})' : ''}',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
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
                children: result.matches
                    .map(
                      (match) => CafePreviewCard(
                        cafe: match.cafe,
                        isSaved: savedIds.contains(match.cafe.id),
                        onTap: () => onTapCafe(match.cafe.id),
                        onToggleSave: () => onToggleSave(match.cafe.id),
                      ),
                    )
                    .toList(growable: false),
              );
            },
          ),
        ],
      ],
    );
  }
}

class _PermissionDeniedFallback extends StatelessWidget {
  const _PermissionDeniedFallback({
    required this.phase,
    required this.stations,
    required this.manualStationSlug,
    required this.onRetryPermission,
    required this.onSelectManualStation,
    required this.onOpenStationDossier,
    required this.onOpenExploreForStation,
  });

  final NearbyFlowPhase phase;
  final List<Station> stations;
  final String? manualStationSlug;
  final VoidCallback onRetryPermission;
  final ValueChanged<String?> onSelectManualStation;
  final ValueChanged<String> onOpenStationDossier;
  final ValueChanged<String> onOpenExploreForStation;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final headline = switch (phase) {
      NearbyFlowPhase.serviceDisabled => 'Device Location Services Are Off',
      NearbyFlowPhase.deniedForever => 'Location Permission Is Disabled',
      _ => 'Location Permission Not Granted',
    };

    final Station? selectedStation = manualStationSlug == null
        ? null
        : stations
              .where((station) => station.slug == manualStationSlug)
              .firstOrNull;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.softCream,
        border: Border.all(color: AppColors.borderStrong),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('MANUAL FALLBACK ACTIVE', style: AppTypography.eyebrow),
          const SizedBox(height: 6),
          Text(headline, style: textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text(
            'No problem—VIBORA works completely without GPS. Pick any of our '
            '${stations.length} Mumbai railway stations manually below, or retry '
            'location access whenever you choose.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              DropdownMenu<String>(
                initialSelection: manualStationSlug,
                hintText: 'Choose a Mumbai station manually',
                onSelected: onSelectManualStation,
                dropdownMenuEntries: stations
                    .map(
                      (s) => DropdownMenuEntry<String>(
                        value: s.slug,
                        label: '${s.name} · ${s.editorialPersona}',
                      ),
                    )
                    .toList(growable: false),
              ),
              if (phase != NearbyFlowPhase.deniedForever)
                OutlinedButton.icon(
                  onPressed: onRetryPermission,
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Try Location Again'),
                ),
            ],
          ),
          if (selectedStation != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                ElevatedButton(
                  onPressed: () =>
                      onOpenExploreForStation(selectedStation.slug),
                  child: Text('Explore ${selectedStation.name}'),
                ),
                OutlinedButton(
                  onPressed: () => onOpenStationDossier(selectedStation.slug),
                  child: Text('Read ${selectedStation.name} Story'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
