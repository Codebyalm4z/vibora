import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/router/app_routes.dart';
import 'package:vibora/app/theme/app_colors.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/app/theme/app_typography.dart';
import 'package:vibora/core/layout/app_breakpoints.dart';
import 'package:vibora/core/network/supabase_error_mapper.dart';
import 'package:vibora/core/widgets/editorial_card_grid.dart';
import 'package:vibora/core/widgets/editorial_page_body.dart';
import 'package:vibora/core/widgets/editorial_section_header.dart';
import 'package:vibora/core/widgets/empty_state_view.dart';
import 'package:vibora/core/widgets/error_state_view.dart';
import 'package:vibora/core/widgets/loading_skeleton.dart';
import 'package:vibora/features/cafes/domain/entities/cafe_preview.dart';
import 'package:vibora/features/explore/domain/entities/discovery_collection.dart';
import 'package:vibora/features/explore/presentation/providers/discovery_providers.dart';
import 'package:vibora/features/moods/domain/entities/mood.dart';

/// Editorial Discovery Engine showcasing all 20 prioritized collections and 8
/// core moods with distinct visual treatments.
class MoodsScreen extends ConsumerWidget {
  const MoodsScreen({super.key});

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collectionsAsync = ref.watch(discoveryCollectionsProvider);
    final cafes =
        ref.watch(cafesProvider).asData?.value ?? const <CafePreview>[];
    final dataMode = ref.watch(discoveryDataSourceModeProvider);
    final isDemoMode = dataMode == DiscoveryDataSourceMode.demoFixtures;
    final moods = ref.watch(moodsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => _handleBack(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Collections & Moods'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: EditorialPageBody(
        onRefresh: () async {
          ref.invalidate(discoveryCollectionsProvider);
          ref.invalidate(cafesProvider);
          await Future.wait<Object?>([
            ref.read(discoveryCollectionsProvider.future),
            ref.read(cafesProvider.future),
          ]);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            EditorialSectionHeader(
              eyebrow:
                  'DISCOVERY ENGINE · ${collectionsAsync.asData?.value.length ?? 20} COLLECTIONS',
              title: 'Curated Collections & Moods',
              subtitle:
                  'Explore Mumbai cafe culture by vibe, budget, coffee craft, '
                  'pet policy, or golden-hour setting.',
            ),
            const SizedBox(height: AppSpacing.lg),

            // 20 Discovery Collections with distinct visual treatments
            LayoutBuilder(
              builder: (context, constraints) {
                final size = AppBreakpoints.sizeForWidth(constraints.maxWidth);
                final columns = switch (size) {
                  ScreenSize.mobile => 1,
                  ScreenSize.tablet => 2,
                  ScreenSize.desktop => 3,
                };

                return collectionsAsync.when(
                  loading: () =>
                      LoadingSkeletonGrid(columns: columns, itemCount: 6),
                  error: (error, stackTrace) => ErrorStateView.fromException(
                    error: SupabaseErrorMapper.map(error, stackTrace),
                    onRetry: () => ref.invalidate(discoveryCollectionsProvider),
                  ),
                  data: (collections) {
                    if (collections.isEmpty) {
                      return const EmptyStateView(
                        icon: Icons.collections_bookmark_outlined,
                        title: 'No discovery collections available',
                        description:
                            'Active Mumbai cafe collections will appear here '
                            'once published.',
                      );
                    }
                    return EditorialCardGrid(
                      columns: columns,
                      children: collections
                          .map((collection) {
                            final matchCount = cafes
                                .where(
                                  (c) => c.collectionSlugs.contains(
                                    collection.slug,
                                  ),
                                )
                                .length;
                            return _CollectionEditorialTile(
                              collection: collection,
                              matchCount: matchCount,
                              isDemoMode: isDemoMode,
                              onTap: () {
                                ref
                                    .read(exploreFilterProvider.notifier)
                                    .applyPreset(
                                      collectionSlug: collection.slug,
                                    );
                                context.go(AppRoutes.explore);
                              },
                            );
                          })
                          .toList(growable: false),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            const Divider(),
            const SizedBox(height: AppSpacing.xl),

            // 8 Core Mood Pillars
            const EditorialSectionHeader(
              eyebrow: 'ATMOSPHERE PILLARS',
              title: 'Discover by Mood',
            ),
            const SizedBox(height: AppSpacing.md),
            LayoutBuilder(
              builder: (context, constraints) {
                final size = AppBreakpoints.sizeForWidth(constraints.maxWidth);
                final columns = switch (size) {
                  ScreenSize.mobile => 1,
                  ScreenSize.tablet => 2,
                  ScreenSize.desktop => 2,
                };
                return EditorialCardGrid(
                  columns: columns,
                  children: moods
                      .asMap()
                      .entries
                      .map((entry) {
                        final index = entry.key;
                        final mood = entry.value;
                        final matchCount = cafes
                            .where((c) => c.moodSlugs.contains(mood.slug))
                            .length;

                        return _MoodEditorialCard(
                          mood: mood,
                          indexNumber: index + 1,
                          matchCount: matchCount,
                          isDemoMode: isDemoMode,
                          onTap: () {
                            ref
                                .read(exploreFilterProvider.notifier)
                                .applyPreset(moodSlug: mood.slug);
                            context.go(AppRoutes.explore);
                          },
                        );
                      })
                      .toList(growable: false),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CollectionEditorialTile extends StatelessWidget {
  const _CollectionEditorialTile({
    required this.collection,
    required this.matchCount,
    required this.isDemoMode,
    required this.onTap,
  });

  final DiscoveryCollection collection;
  final int matchCount;
  final bool isDemoMode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accent = Color(collection.accentHex);

    return Material(
      color: Color(collection.surfaceHex),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        side: BorderSide(
          color: collection.treatment == CollectionTreatment.editorialHero
              ? accent.withValues(alpha: 0.45)
              : AppColors.border,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      collection.eyebrow,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.eyebrow.copyWith(
                        fontSize: 9.5,
                        color: accent,
                      ),
                    ),
                  ),
                  Text(
                    isDemoMode
                        ? '$matchCount demo'
                        : '$matchCount ${matchCount == 1 ? 'cafe' : 'cafes'}',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                collection.name,
                style: collection.treatment == CollectionTreatment.editorialHero
                    ? textTheme.headlineMedium
                    : textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                collection.editorialNote,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      collection.tagline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium?.copyWith(color: accent),
                    ),
                  ),
                  Icon(Icons.arrow_outward_rounded, size: 15, color: accent),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoodEditorialCard extends StatelessWidget {
  const _MoodEditorialCard({
    required this.mood,
    required this.indexNumber,
    required this.matchCount,
    required this.isDemoMode,
    required this.onTap,
  });

  final Mood mood;
  final int indexNumber;
  final int matchCount;
  final bool isDemoMode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: Color(mood.accentHex),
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
              Row(
                children: <Widget>[
                  Text(
                    'MOOD ${indexNumber.toString().padLeft(2, '0')}',
                    style: AppTypography.eyebrow,
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warmIvory.withValues(alpha: 0.85),
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
                    ),
                    child: Text(
                      isDemoMode
                          ? '$matchCount demo'
                          : '$matchCount ${matchCount == 1 ? 'cafe' : 'cafes'}',
                      style: textTheme.labelMedium?.copyWith(fontSize: 11),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                mood.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                mood.editorialNote,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      mood.tagline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.burgundy,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: AppColors.deepEspresso,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
