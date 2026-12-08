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
import 'package:vibora/core/widgets/editorial_card_grid.dart';
import 'package:vibora/core/widgets/editorial_page_body.dart';
import 'package:vibora/core/widgets/editorial_photo_frame.dart';
import 'package:vibora/core/widgets/empty_state_view.dart';
import 'package:vibora/core/widgets/error_state_view.dart';
import 'package:vibora/core/widgets/loading_skeleton.dart';
import 'package:vibora/features/cafes/domain/entities/cafe_preview.dart';
import 'package:vibora/features/explore/domain/entities/station.dart';
import 'package:vibora/features/explore/presentation/providers/discovery_providers.dart';
import 'package:vibora/features/saved/presentation/providers/saved_cafes_provider.dart';

/// Rich neighbourhood editorial dossier uniquely styled for each Mumbai
/// suburban railway station.
class StationNeighbourhoodScreen extends ConsumerWidget {
  const StationNeighbourhoodScreen({super.key, required this.stationSlug});

  final String stationSlug;

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.stations);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stationAsync = ref.watch(stationDetailProvider(stationSlug));

    return stationAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () => _handleBack(context),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text('Neighbourhood'),
        ),
        body: const EditorialPageBody(
          child: LoadingSkeletonGrid(columns: 1, itemCount: 2),
        ),
      ),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () => _handleBack(context),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text('Neighbourhood'),
        ),
        body: EditorialPageBody(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: ErrorStateView.fromException(
              error: SupabaseErrorMapper.map(error, stackTrace),
              onRetry: () => ref.invalidate(stationDetailProvider(stationSlug)),
            ),
          ),
        ),
      ),
      data: (station) {
        if (station == null) {
          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                tooltip: 'Back',
                onPressed: () => _handleBack(context),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              title: const Text('Neighbourhood'),
            ),
            body: EditorialPageBody(
              child: EmptyStateView(
                icon: Icons.train_outlined,
                title: 'Station dossier not found',
                description: 'Return to the Mumbai Station Directory to select another stop.',
                actionLabel: 'Open Station Directory',
                onAction: () => context.go(AppRoutes.stations),
              ),
            ),
          );
        }

        return _buildStationContent(context, ref, station);
      },
    );
  }

  Widget _buildStationContent(
    BuildContext context,
    WidgetRef ref,
    Station station,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final palette = station.palette;
    final accentColor = Color(palette.accentHex);
    final savedIds = ref.watch(savedCafeIdsProvider);
    final collectionsAsync = ref.watch(discoveryCollectionsProvider);
    final stationCafesAsync = ref.watch(stationCafesProvider(station.slug));
    final dataMode = ref.watch(discoveryDataSourceModeProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => _handleBack(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text('${station.name} · ${station.city}'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: OutlinedButton.icon(
              onPressed: () {
                ref
                    .read(exploreFilterProvider.notifier)
                    .applyPreset(stationSlug: station.slug);
                context.go(AppRoutes.explore);
              },
              icon: const Icon(Icons.explore_outlined, size: 16),
              label: const Text('Explore Cafes'),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: EditorialPageBody(
        onRefresh: () async {
          ref.invalidate(stationDetailProvider(stationSlug));
          ref.invalidate(discoveryCollectionsProvider);
          ref.invalidate(stationCafesProvider(station.slug));
          await Future.wait<Object?>([
            ref.read(stationDetailProvider(stationSlug).future),
            ref.read(stationCafesProvider(station.slug).future),
          ]);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // A. HERO EXPERIENCE (Unique per station palette)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: Color(palette.heroBackgroundHex),
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.55),
                  width: 1.3,
                ),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 760;
                  final heroCopy = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: <Widget>[
                          _BadgePill(
                            label: 'EDITORIAL PERSONA · NOT AN OFFICIAL TITLE',
                            accentColor: accentColor,
                          ),
                          for (final corridor in station.corridors)
                            _BadgePill(
                              label: '${corridor.label} Corridor',
                              accentColor: AppColors.deepEspresso,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        station.name.toUpperCase(),
                        style: textTheme.displayLarge?.copyWith(
                          color: Color(palette.inkHex),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        station.editorialPersona,
                        style: AppTypography.editorialQuote.copyWith(
                          fontSize: 26,
                          color: accentColor,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '"${station.tagline}"',
                        style: textTheme.bodyLarge?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: AppColors.deepEspresso,
                        ),
                      ),
                      if (station.introduction.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.sm),
                        Text(station.introduction, style: textTheme.bodyMedium),
                      ],
                    ],
                  );

                  final heroFrame = EditorialPhotoFrame(
                    aspectRatio: 4 / 3,
                    showDemoBadge: false,
                    plate: DemoGalleryPlate(
                      plateTitle: '${station.name} · ${palette.motifLabel}',
                      caption: station.editorialPersona,
                      toneHex: palette.surfaceTintHex,
                      accentHex: palette.accentHex,
                    ),
                  );

                  if (!isWide) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        heroFrame,
                        const SizedBox(height: AppSpacing.lg),
                        heroCopy,
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(flex: 6, child: heroCopy),
                      const SizedBox(width: AppSpacing.xl),
                      Expanded(flex: 5, child: heroFrame),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // D. WHAT THE NEIGHBOURHOOD IS KNOWN FOR (only when supported by research)
            if (station.knownFor.isNotEmpty) ...<Widget>[
              Text(
                'WHAT ${station.name.toUpperCase()} IS KNOWN FOR',
                style: AppTypography.eyebrow.copyWith(color: accentColor),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: station.knownFor
                    .map((item) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Color(palette.surfaceTintHex),
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusXs,
                          ),
                        ),
                        child: Text(item.label, style: textTheme.labelLarge),
                      );
                    })
                    .toList(growable: false),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],

            // B. THE STORY OF THE NEIGHBOURHOOD
            if (station.story != null) ...<Widget>[
              Text(
                'THE STORY OF THE NEIGHBOURHOOD',
                style: AppTypography.eyebrow.copyWith(color: accentColor),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Heritage, Streets & Character',
                style: textTheme.headlineLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns =
                      constraints.maxWidth >= AppBreakpoints.tabletMax ? 2 : 1;
                  final story = station.story!;
                  return EditorialCardGrid(
                    columns: columns,
                    children: <Widget>[
                      _StoryChapterCard(
                        number: '01',
                        title: 'Origins & Development',
                        body: story.development,
                        surfaceHex: palette.surfaceTintHex,
                        accentColor: accentColor,
                      ),
                      _StoryChapterCard(
                        number: '02',
                        title: 'Cultural Personality',
                        body: story.culturalPersonality,
                        surfaceHex: palette.surfaceTintHex,
                        accentColor: accentColor,
                      ),
                      _StoryChapterCard(
                        number: '03',
                        title: 'Architectural Character',
                        body: story.architecturalCharacter,
                        surfaceHex: palette.surfaceTintHex,
                        accentColor: accentColor,
                      ),
                      _StoryChapterCard(
                        number: '04',
                        title: 'Landmarks & Cafe Culture',
                        body:
                            '${story.famousStreetsAndLandmarks}\n\n${story.cafeCulture}',
                        surfaceHex: palette.surfaceTintHex,
                        accentColor: accentColor,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Editorial synthesis · ${station.story!.sourceNote} · Last verified: ${station.story!.lastVerifiedDate}',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.xl),
            ] else ...<Widget>[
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
                      station.researchStatus.label.toUpperCase(),
                      style: AppTypography.eyebrow,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${station.name} Dossier Queued for Local Verification',
                      style: textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'VIBORA never invents local history, landmarks, or '
                      'popular claims. Verified neighbourhood chapters for '
                      '${station.name} will be published once sourced.',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],

            // C. INTERESTING LOCAL FACTS (Source-Verified Only)
            if (station.facts.isNotEmpty) ...<Widget>[
              Text(
                'INTERESTING LOCAL FACTS',
                style: AppTypography.eyebrow.copyWith(color: accentColor),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Verified Historical & Civic Highlights',
                style: textTheme.headlineLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns =
                      constraints.maxWidth >= AppBreakpoints.tabletMax ? 2 : 1;
                  return EditorialCardGrid(
                    columns: columns,
                    children: station.facts
                        .map(
                          (fact) => Container(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              color: AppColors.lightCard,
                              border: Border.all(color: AppColors.borderStrong),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusSm,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  fact.category.toUpperCase(),
                                  style: AppTypography.eyebrow.copyWith(
                                    color: accentColor,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(fact.title, style: textTheme.titleLarge),
                                const SizedBox(height: 6),
                                Text(fact.detail, style: textTheme.bodyMedium),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  'Source: ${fact.sourceName} · Verified ${fact.lastVerifiedDate}',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(growable: false),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),
            ],

            // E. CAFE CULTURE & COLLECTIONS FOR THIS STATION
            Text(
              'CAFE CULTURE NEAR ${station.name.toUpperCase()}',
              style: AppTypography.eyebrow.copyWith(color: accentColor),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Explore ${station.name} by Discovery Collection',
              style: textTheme.headlineLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            collectionsAsync.when(
              loading: () =>
                  const LoadingSkeletonGrid(columns: 2, itemCount: 2),
              error: (error, stackTrace) => ErrorStateView.fromException(
                error: SupabaseErrorMapper.map(error, stackTrace),
                compact: true,
                onRetry: () => ref.invalidate(discoveryCollectionsProvider),
              ),
              data: (collections) => Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: collections
                    .take(10)
                    .map((col) {
                      return ActionChip(
                        backgroundColor: Color(col.surfaceHex),
                        label: Text(col.name),
                        onPressed: () {
                          ref
                              .read(exploreFilterProvider.notifier)
                              .applyPreset(
                                stationSlug: station.slug,
                                collectionSlug: col.slug,
                              );
                          context.go(AppRoutes.explore);
                        },
                      );
                    })
                    .toList(growable: false),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            stationCafesAsync.when(
              loading: () =>
                  const LoadingSkeletonGrid(columns: 2, itemCount: 2),
              error: (error, stackTrace) => ErrorStateView.fromException(
                error: SupabaseErrorMapper.map(error, stackTrace),
                compact: true,
                onRetry: () =>
                    ref.invalidate(stationCafesProvider(station.slug)),
              ),
              data: (stationCafes) {
                if (stationCafes.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.local_cafe_outlined,
                    title: dataMode == DiscoveryDataSourceMode.demoFixtures
                        ? 'No demo previews near ${station.name} yet'
                        : 'No published cafes near ${station.name} yet',
                    description:
                        dataMode == DiscoveryDataSourceMode.demoFixtures
                        ? 'Verified cafes, menus, and hours for ${station.name} will '
                              'populate once real venue data connects. You can still '
                              'browse all discovery collections.'
                        : 'Active, verified cafes linked to ${station.name} will '
                              'appear here once published. You can still browse all '
                              'discovery collections.',
                    actionLabel:
                        dataMode == DiscoveryDataSourceMode.demoFixtures
                        ? 'Browse All Explore Previews'
                        : 'Open Explore',
                    onAction: () {
                      ref.read(exploreFilterProvider.notifier).clearAll();
                      context.go(AppRoutes.explore);
                    },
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
                      children: stationCafes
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
      ),
    );
  }
}

class _BadgePill extends StatelessWidget {
  const _BadgePill({required this.label, required this.accentColor});

  final String label;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.lightCard.withValues(alpha: 0.94),
        border: Border.all(color: accentColor.withValues(alpha: 0.45)),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          fontSize: 10.5,
          letterSpacing: 0.9,
          color: accentColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StoryChapterCard extends StatelessWidget {
  const _StoryChapterCard({
    required this.number,
    required this.title,
    required this.body,
    required this.surfaceHex,
    required this.accentColor,
  });

  final String number;
  final String title;
  final String body;
  final int surfaceHex;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Color(surfaceHex),
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'CHAPTER $number',
            style: AppTypography.eyebrow.copyWith(color: accentColor),
          ),
          const SizedBox(height: 6),
          Text(title, style: textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(body, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}
