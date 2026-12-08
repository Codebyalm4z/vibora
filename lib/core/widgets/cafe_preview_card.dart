import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/theme/app_colors.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/core/demo/demo_fixtures.dart';
import 'package:vibora/core/widgets/editorial_photo_frame.dart';
import 'package:vibora/features/cafes/domain/entities/cafe_preview.dart';

/// Reusable editorial card representing a clearly labelled cafe demo preview.
class CafePreviewCard extends StatelessWidget {
  const CafePreviewCard({
    super.key,
    required this.cafe,
    required this.isSaved,
    required this.onTap,
    required this.onToggleSave,
    this.removeLabel = false,
  });

  final CafePreview cafe;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;
  final bool removeLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final priceLabel = cafe.samplePriceTier.trim().isNotEmpty
        ? cafe.samplePriceTier.trim()
        : (cafe.budgetBracket?.label ?? 'Pricing pending');
    final coverPlate = cafe.gallery.isNotEmpty
        ? cafe.gallery.first
        : DemoGalleryPlate(
            caption: cafe.editorialSummary,
            plateTitle: cafe.name,
            toneHex: 0xFFDCCBB5,
            accentHex: 0xFF702638,
          );

    return Material(
      color: AppColors.lightCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        side: const BorderSide(color: AppColors.borderStrong),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Stack(
                children: <Widget>[
                  EditorialPhotoFrame(
                    plate: coverPlate,
                    aspectRatio: 16 / 10,
                    showDemoBadge: cafe.isDemoPreview,
                  ),
                  Positioned(
                    top: AppSpacing.xs,
                    right: AppSpacing.xs,
                    child: Semantics(
                      button: true,
                      label: isSaved
                          ? 'Remove ${cafe.name} from saved cafes'
                          : 'Save ${cafe.name}',
                      child: Material(
                        color: (!removeLabel && isSaved)
                            ? AppColors.royalBurgundy
                            : AppColors.lightCard.withValues(alpha: 0.95),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusXs,
                          ),
                          side: BorderSide(
                            color: (!removeLabel && isSaved)
                                ? AppColors.deepOxblood
                                : AppColors.borderStrong,
                          ),
                        ),
                        child: InkWell(
                          onTap: onToggleSave,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusXs,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(7),
                            child: Icon(
                              removeLabel
                                  ? Icons.close_rounded
                                  : (isSaved
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded),
                              size: 18,
                              color: (!removeLabel && isSaved)
                                  ? AppColors.richWarmIvory
                                  : AppColors.deepEspresso,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'NEAR ${cafe.stationName.toUpperCase()} STATION',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium?.copyWith(
                        fontSize: 11,
                        letterSpacing: 1.1,
                        color: AppColors.royalBurgundy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    cafe.distanceKm != null
                        ? '${cafe.distanceKm!.toStringAsFixed(1)} km · $priceLabel'
                        : priceLabel,
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.burnishedBrass,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                cafe.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.headlineMedium?.copyWith(fontSize: 21),
              ),
              const SizedBox(height: 4),
              Text(
                cafe.editorialSummary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: cafe.moodSlugs
                    .take(2)
                    .map((slug) {
                      final tagName =
                          DemoFixtures.collectionBySlug(slug)?.name ??
                          DemoFixtures.moodBySlug(slug)?.name ??
                          slug;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.softCream,
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusXs,
                          ),
                        ),
                        child: Text(
                          tagName,
                          style: textTheme.labelMedium?.copyWith(fontSize: 11),
                        ),
                      );
                    })
                    .toList(growable: false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
