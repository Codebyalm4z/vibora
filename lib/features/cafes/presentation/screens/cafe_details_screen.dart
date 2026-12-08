import 'package:flutter/services.dart';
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
import 'package:vibora/core/widgets/demo_notice_banner.dart';
import 'package:vibora/core/widgets/editorial_page_body.dart';
import 'package:vibora/core/widgets/editorial_photo_frame.dart';
import 'package:vibora/core/widgets/empty_state_view.dart';
import 'package:vibora/core/widgets/error_state_view.dart';
import 'package:vibora/core/widgets/loading_skeleton.dart';
import 'package:vibora/features/cafes/domain/entities/cafe_preview.dart';
import 'package:vibora/features/explore/presentation/providers/discovery_providers.dart';
import 'package:vibora/features/saved/presentation/providers/saved_cafes_provider.dart';

/// Trust-first Cafe Detail page clearly separating verified venue facts,
/// illustrative demo previews, and future community sections.
class CafeDetailsScreen extends ConsumerStatefulWidget {
  const CafeDetailsScreen({super.key, required this.cafeId});

  final String cafeId;

  @override
  ConsumerState<CafeDetailsScreen> createState() => _CafeDetailsScreenState();
}

class _CafeDetailsScreenState extends ConsumerState<CafeDetailsScreen> {
  final PageController _pageController = PageController();
  int _activeSlide = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.explore);
    }
  }

  void _goToSlide(int index, int total) {
    if (index < 0 || index >= total) {
      return;
    }
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _sharePreview(BuildContext context, CafePreview cafe) async {
    final suffix = cafe.isDemoPreview ? ' (Demo Preview)' : '';
    await Clipboard.setData(
      ClipboardData(
        text: 'VIBORA · ${cafe.name} near ${cafe.stationName} Station$suffix',
      ),
    );
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Copied share summary for ${cafe.name}')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final cafeAsync = ref.watch(cafeDetailProvider(widget.cafeId));

    return cafeAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () => _handleBack(context),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text('Loading Cafe'),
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
          title: const Text('Cafe Details'),
        ),
        body: EditorialPageBody(
          onRefresh: () async {
            ref.invalidate(cafeDetailProvider(widget.cafeId));
            await ref.read(cafeDetailProvider(widget.cafeId).future);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: ErrorStateView.fromException(
              error: SupabaseErrorMapper.map(error, stackTrace),
              onRetry: () => ref.invalidate(cafeDetailProvider(widget.cafeId)),
            ),
          ),
        ),
      ),
      data: (cafe) {
        if (cafe == null) {
          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                tooltip: 'Back',
                onPressed: () => _handleBack(context),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              title: const Text('Cafe Details'),
            ),
            body: EditorialPageBody(
              child: EmptyStateView(
                icon: Icons.coffee_outlined,
                title: 'Cafe entry not found',
                description:
                    'This venue may have been removed or is not yet published.',
                actionLabel: 'Back to Explore',
                onAction: () => context.go(AppRoutes.explore),
              ),
            ),
          );
        }

        return _buildDetailScaffold(context, cafe);
      },
    );
  }

  Widget _buildDetailScaffold(BuildContext context, CafePreview cafe) {
    final savedIds = ref.watch(savedCafeIdsProvider);
    final isSaved = savedIds.contains(cafe.id);
    final textTheme = Theme.of(context).textTheme;
    final collections =
        ref.watch(discoveryCollectionsProvider).asData?.value ?? const [];

    String resolveTagLabel(String slug) {
      for (final col in collections) {
        if (col.slug == slug) {
          return col.name;
        }
      }
      return DemoFixtures.moodBySlug(slug)?.name ?? slug;
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => _handleBack(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(cafe.stationName, style: textTheme.titleMedium),
        actions: <Widget>[
          IconButton(
            tooltip: 'Share cafe',
            onPressed: () => _sharePreview(context, cafe),
            icon: const Icon(Icons.share_outlined, size: 20),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: OutlinedButton.icon(
              onPressed: () {
                ref.read(savedCafeIdsProvider.notifier).toggle(cafe.id);
              },
              style: OutlinedButton.styleFrom(
                backgroundColor: isSaved
                    ? AppColors.royalBurgundy
                    : AppColors.lightCard,
                foregroundColor: isSaved
                    ? AppColors.richWarmIvory
                    : AppColors.deepEspresso,
                side: BorderSide(
                  color: isSaved
                      ? AppColors.deepOxblood
                      : AppColors.burnishedBrass,
                ),
              ),
              icon: Icon(
                isSaved
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                size: 18,
                color: isSaved
                    ? AppColors.richWarmIvory
                    : AppColors.deepEspresso,
              ),
              label: Text(isSaved ? 'Saved' : 'Save'),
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
          ref.invalidate(cafeDetailProvider(widget.cafeId));
          await ref.read(cafeDetailProvider(widget.cafeId).future);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (cafe.isDemoPreview) ...<Widget>[
              const DemoNoticeBanner(
                message:
                    'Clearly labelled Demo Preview — verified street addresses, '
                    'real-time opening hours, third-party ratings, and user '
                    'reviews remain hidden/empty until verified venue data connects.',
              ),
              const SizedBox(height: AppSpacing.lg),
            ],

            // Image Gallery
            _GallerySection(
              cafe: cafe,
              pageController: _pageController,
              activeSlide: _activeSlide,
              onPageChanged: (index) => setState(() => _activeSlide = index),
              onPrevious: () =>
                  _goToSlide(_activeSlide - 1, cafe.gallery.length),
              onNext: () => _goToSlide(_activeSlide + 1, cafe.gallery.length),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Responsive Two-Column Editorial Detail Layout
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= AppBreakpoints.tabletMax;

                final primaryColumn = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'NEAR ${cafe.stationName.toUpperCase()} STATION · ${cafe.cafeType.label.toUpperCase()}',
                      style: AppTypography.eyebrow,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(cafe.name, style: textTheme.displayMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      cafe.description,
                      style: textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Why People Love This Place & Best Suited For
                    if (cafe.whyPeopleLoveIt.isNotEmpty) ...<Widget>[
                      _DetailInfoPanel(
                        title: cafe.isDemoPreview
                            ? 'Why People Love This Place (Editorial Preview)'
                            : 'Why People Love This Place',
                        children: <Widget>[
                          Text(
                            cafe.whyPeopleLoveIt,
                            style: textTheme.bodyMedium,
                          ),
                          if (cafe.bestSuitedFor.isNotEmpty) ...<Widget>[
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'BEST SUITED FOR',
                              style: AppTypography.eyebrow,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: cafe.bestSuitedFor
                                  .map((item) {
                                    return Chip(label: Text(item));
                                  })
                                  .toList(growable: false),
                            ),
                          ],
                          if (cafe.whatToTry.isNotEmpty) ...<Widget>[
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              cafe.isDemoPreview
                                  ? 'WHAT TO TRY (DEMO)'
                                  : 'SIGNATURES TO TRY',
                              style: AppTypography.eyebrow,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            for (final item in cafe.whatToTry)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  '• $item',
                                  style: textTheme.bodyMedium,
                                ),
                              ),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],

                    // Food & Drink Categories + Mood Tags
                    Text('FOOD, DRINK & MOODS', style: AppTypography.eyebrow),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: <Widget>[
                        for (final food in cafe.foodCategories)
                          ActionChip(
                            label: Text(food.label),
                            onPressed: () {
                              ref
                                  .read(exploreFilterProvider.notifier)
                                  .applyPreset(foodCategory: food);
                              context.go(AppRoutes.explore);
                            },
                          ),
                        for (final slug in cafe.moodSlugs)
                          ActionChip(
                            backgroundColor:
                                DemoFixtures.moodBySlug(slug) != null
                                ? Color(
                                    DemoFixtures.moodBySlug(slug)!.accentHex,
                                  )
                                : AppColors.softCream,
                            label: Text(resolveTagLabel(slug)),
                            onPressed: () {
                              ref
                                  .read(exploreFilterProvider.notifier)
                                  .applyPreset(
                                    collectionSlug:
                                        cafe.collectionSlugs.contains(slug)
                                        ? slug
                                        : null,
                                    moodSlug:
                                        cafe.collectionSlugs.contains(slug)
                                        ? null
                                        : slug,
                                  );
                              context.go(AppRoutes.explore);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    const Divider(),
                    const SizedBox(height: AppSpacing.lg),

                    // Menu Section
                    Text(
                      cafe.isDemoPreview ? 'SAMPLE MENU PREVIEW' : 'VENUE MENU',
                      style: AppTypography.eyebrow,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      cafe.isDemoPreview
                          ? 'Illustrative Menu & Pricing'
                          : 'Verified Menu Highlights',
                      style: textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (cafe.sampleMenu.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusSm,
                          ),
                        ),
                        child: Text(
                          'Menu items for ${cafe.name} are pending verification.',
                          style: textTheme.bodyMedium,
                        ),
                      )
                    else
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusSm,
                          ),
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: cafe.sampleMenu.length,
                          separatorBuilder: (context, index) => const Divider(),
                          itemBuilder: (context, index) {
                            final item = cafe.sampleMenu[index];
                            return Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          item.category.toUpperCase(),
                                          style: AppTypography.eyebrow.copyWith(
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item.name,
                                          style: textTheme.titleMedium,
                                        ),
                                        if (item.note.isNotEmpty) ...<Widget>[
                                          const SizedBox(height: 2),
                                          Text(
                                            item.note,
                                            style: textTheme.bodySmall,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Text(
                                    item.samplePriceLabel,
                                    style: textTheme.labelLarge?.copyWith(
                                      color: AppColors.burgundy,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: AppSpacing.xl),

                    // Community & Reviews (Real published reviews or honest empty state)
                    _DetailInfoPanel(
                      title: 'Community Reviews & Cafe-Hopping Lists',
                      children: cafe.reviews.isEmpty
                          ? <Widget>[
                              Text(
                                cafe.isDemoPreview
                                    ? 'No verified community reviews or photo contributions '
                                          'exist for this preview yet. VIBORA never displays '
                                          'fabricated star ratings or simulated user comments.'
                                    : 'No published VIBORA community reviews for ${cafe.name} yet.',
                                style: textTheme.bodyMedium,
                              ),
                            ]
                          : cafe.reviews
                                .map(
                                  (review) => Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppSpacing.md,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Row(
                                          children: <Widget>[
                                            Expanded(
                                              child: Text(
                                                review.authorName,
                                                style: textTheme.titleMedium,
                                              ),
                                            ),
                                            Text(
                                              '${review.rating.toStringAsFixed(1)} ★',
                                              style: textTheme.labelLarge
                                                  ?.copyWith(
                                                    color: AppColors.burgundy,
                                                  ),
                                            ),
                                          ],
                                        ),
                                        if (review.title != null) ...<Widget>[
                                          const SizedBox(height: 2),
                                          Text(
                                            review.title!,
                                            style: textTheme.labelLarge,
                                          ),
                                        ],
                                        const SizedBox(height: 4),
                                        Text(
                                          review.body,
                                          style: textTheme.bodyMedium,
                                        ),
                                        if (review
                                            .createdAtIso
                                            .isNotEmpty) ...<Widget>[
                                          const SizedBox(height: 2),
                                          Text(
                                            review.createdAtIso,
                                            style: textTheme.bodySmall,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                )
                                .toList(growable: false),
                    ),
                  ],
                );

                final secondaryColumn = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Verified Trust Facts Panel
                    _DetailInfoPanel(
                      title: 'Verified Venue Information',
                      children: <Widget>[
                        _InfoRow(
                          icon: Icons.verified_outlined,
                          label: 'Verified Address',
                          value:
                              cafe.verifiedAddress ??
                              'Pending verified venue onboarding',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _InfoRow(
                          icon: Icons.star_outline_rounded,
                          label: 'Rating & Attribution',
                          value: cafe.verifiedRating != null
                              ? '${cafe.verifiedRating} (${cafe.verifiedReviewCount ?? 0} reviews · ${cafe.ratingSource ?? 'Verified'})'
                              : 'No verified rating connected yet',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _InfoRow(
                          icon: Icons.schedule_outlined,
                          label: 'Opening Hours',
                          value:
                              cafe.openingHours ??
                              'Hours pending verified venue data',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _InfoRow(
                          icon: Icons.payments_outlined,
                          label: cafe.isDemoPreview
                              ? 'Sample Price Range'
                              : 'Budget Bracket',
                          value: cafe.budgetBracket != null
                              ? (cafe.samplePriceNote.isNotEmpty
                                    ? '${cafe.budgetBracket!.label} · ${cafe.samplePriceNote}'
                                    : cafe.budgetBracket!.label)
                              : (cafe.samplePriceNote.isNotEmpty
                                    ? 'Pricing pending verification · ${cafe.samplePriceNote}'
                                    : 'Pricing pending verification'),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _InfoRow(
                          icon: Icons.chair_outlined,
                          label: cafe.isDemoPreview
                              ? 'Seating Preview'
                              : 'Seating Details',
                          value: cafe.seatingNote,
                        ),
                        if (cafe.attributions.isNotEmpty) ...<Widget>[
                          const SizedBox(height: AppSpacing.sm),
                          _InfoRow(
                            icon: Icons.source_outlined,
                            label: 'Attribution',
                            value: cafe.attributions
                                .map((a) => a.attributionLabel)
                                .join(' · '),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Facilities, Pet Policy, Accessibility
                    _DetailInfoPanel(
                      title: 'Facilities & Policies',
                      children: cafe.facilities.isEmpty
                          ? <Widget>[
                              Text(
                                'Facility verification for ${cafe.name} is still pending.',
                                style: textTheme.bodyMedium,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              _InfoRow(
                                icon: Icons.pets_outlined,
                                label: 'Pet Policy',
                                value: cafe.petPolicyNote,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              _InfoRow(
                                icon: Icons.accessible_outlined,
                                label: 'Accessibility',
                                value: cafe.accessibilityNote,
                              ),
                            ]
                          : <Widget>[
                              Wrap(
                                spacing: AppSpacing.xs,
                                runSpacing: AppSpacing.xs,
                                children: cafe.facilities
                                    .map((facility) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.sm,
                                          vertical: 7,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.warmIvory,
                                          border: Border.all(
                                            color: AppColors.border,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            AppSpacing.radiusXs,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            Icon(
                                              _iconForFacility(facility),
                                              size: 15,
                                              color: AppColors.burgundy,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              facility.label,
                                              style: textTheme.labelMedium,
                                            ),
                                          ],
                                        ),
                                      );
                                    })
                                    .toList(growable: false),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              _InfoRow(
                                icon: Icons.pets_outlined,
                                label: 'Pet Policy',
                                value: cafe.petPolicyNote,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              _InfoRow(
                                icon: Icons.accessible_outlined,
                                label: 'Accessibility',
                                value: cafe.accessibilityNote,
                              ),
                            ],
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Things to Know Before Visiting
                    if (cafe.thingsToKnow.isNotEmpty) ...<Widget>[
                      _DetailInfoPanel(
                        title: 'Things to Know Before Visiting',
                        children: <Widget>[
                          for (final note in cafe.thingsToKnow)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text(
                                '• $note',
                                style: textTheme.bodySmall,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    // Station & Location Context (no fake GPS coordinates)
                    _DetailInfoPanel(
                      title: 'Station & Location Context',
                      children: <Widget>[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.warmIvory,
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusSm,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  const Icon(
                                    Icons.train_outlined,
                                    size: 18,
                                    color: AppColors.burgundy,
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: Text(
                                      '${cafe.stationName} Station · Mumbai',
                                      style: textTheme.titleMedium,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Exact street directions and map pins unlock '
                                'when verified coordinates are connected.',
                                style: textTheme.bodySmall,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Wrap(
                                spacing: AppSpacing.xs,
                                runSpacing: AppSpacing.xs,
                                children: <Widget>[
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      ref
                                          .read(exploreFilterProvider.notifier)
                                          .applyPreset(
                                            stationSlug: cafe.stationSlug,
                                          );
                                      context.go(AppRoutes.explore);
                                    },
                                    icon: const Icon(
                                      Icons.explore_outlined,
                                      size: 16,
                                    ),
                                    label: Text('Explore ${cafe.stationName}'),
                                  ),
                                  TextButton(
                                    onPressed: () => context.push(
                                      AppRoutes.stationDetailPath(
                                        cafe.stationSlug,
                                      ),
                                    ),
                                    child: Text('${cafe.stationName} Story'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                );

                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(flex: 3, child: primaryColumn),
                      const SizedBox(width: AppSpacing.xl),
                      Expanded(flex: 2, child: secondaryColumn),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    primaryColumn,
                    const SizedBox(height: AppSpacing.xl),
                    secondaryColumn,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForFacility(CafeFacility facility) {
    return switch (facility) {
      CafeFacility.wifi => Icons.wifi_rounded,
      CafeFacility.powerOutlets => Icons.power_outlined,
      CafeFacility.quietSeating => Icons.volume_mute_outlined,
      CafeFacility.outdoorTables => Icons.deck_outlined,
      CafeFacility.workTables => Icons.table_restaurant_outlined,
      CafeFacility.specialtyBrew => Icons.local_cafe_outlined,
      CafeFacility.petFriendly => Icons.pets_outlined,
      CafeFacility.accessible => Icons.accessible_outlined,
    };
  }
}

class _GallerySection extends StatelessWidget {
  const _GallerySection({
    required this.cafe,
    required this.pageController,
    required this.activeSlide,
    required this.onPageChanged,
    required this.onPrevious,
    required this.onNext,
  });

  final CafePreview cafe;
  final PageController pageController;
  final int activeSlide;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final plates = cafe.gallery.isNotEmpty
        ? cafe.gallery
        : <DemoGalleryPlate>[
            DemoGalleryPlate(
              caption: cafe.editorialSummary.isNotEmpty
                  ? cafe.editorialSummary
                  : 'Venue photographs pending verification',
              plateTitle: cafe.name,
              toneHex: 0xFFDCCBB5,
              accentHex: 0xFF702638,
            ),
          ];
    final safeIndex = activeSlide.clamp(0, plates.length - 1);
    final activePlate = plates[safeIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          child: AspectRatio(
            aspectRatio: 16 / 8.5,
            child: Stack(
              children: <Widget>[
                PageView.builder(
                  controller: pageController,
                  itemCount: plates.length,
                  onPageChanged: onPageChanged,
                  itemBuilder: (context, index) {
                    return EditorialPhotoFrame(
                      plate: plates[index],
                      aspectRatio: 16 / 8.5,
                      showDemoBadge: cafe.isDemoPreview,
                      borderRadius: BorderRadius.zero,
                    );
                  },
                ),
                if (plates.length > 1) ...<Widget>[
                  if (safeIndex > 0)
                    Positioned(
                      left: AppSpacing.sm,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: _GalleryNavButton(
                          icon: Icons.chevron_left_rounded,
                          tooltip: 'Previous image',
                          onTap: onPrevious,
                        ),
                      ),
                    ),
                  if (safeIndex < plates.length - 1)
                    Positioned(
                      right: AppSpacing.sm,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: _GalleryNavButton(
                          icon: Icons.chevron_right_rounded,
                          tooltip: 'Next image',
                          onTap: onNext,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(activePlate.caption, style: textTheme.bodySmall),
            ),
            Text(
              '${(safeIndex + 1).toString().padLeft(2, '0')} / '
              '${plates.length.toString().padLeft(2, '0')}',
              style: textTheme.labelMedium?.copyWith(color: AppColors.burgundy),
            ),
          ],
        ),
      ],
    );
  }
}

class _GalleryNavButton extends StatelessWidget {
  const _GalleryNavButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.warmIvory.withValues(alpha: 0.92),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
        side: const BorderSide(color: AppColors.border),
      ),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        icon: Icon(icon, color: AppColors.deepEspresso),
      ),
    );
  }
}

class _DetailInfoPanel extends StatelessWidget {
  const _DetailInfoPanel({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.warmSand.withValues(alpha: 0.55),
        border: Border.all(color: AppColors.borderStrong),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 17, color: AppColors.burgundy),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(value, style: textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
