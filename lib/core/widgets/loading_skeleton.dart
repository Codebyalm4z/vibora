import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/theme/app_colors.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/core/widgets/editorial_card_grid.dart';

/// Calm editorial skeleton placeholder grid for simulated or async loading states.
class LoadingSkeletonGrid extends StatelessWidget {
  const LoadingSkeletonGrid({
    super.key,
    required this.columns,
    this.itemCount = 3,
  });

  final int columns;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return EditorialCardGrid(
      columns: columns,
      children: List<Widget>.generate(
        itemCount,
        (_) => const _SkeletonCard(),
        growable: false,
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.softCream,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(height: 12, width: 140, color: AppColors.softCream),
          const SizedBox(height: 8),
          Container(height: 22, width: 200, color: AppColors.warmBeige),
          const SizedBox(height: 8),
          Container(
            height: 14,
            width: double.infinity,
            color: AppColors.softCream,
          ),
          const SizedBox(height: 6),
          Container(height: 14, width: 180, color: AppColors.softCream),
        ],
      ),
    );
  }
}
