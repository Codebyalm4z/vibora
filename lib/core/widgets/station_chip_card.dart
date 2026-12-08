import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/theme/app_colors.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/features/explore/domain/entities/station.dart';

/// Editorial discovery tile for an individual Mumbai suburban railway station,
/// displaying its unique persona and visual accent.
class StationChipCard extends StatelessWidget {
  const StationChipCard({
    super.key,
    required this.station,
    required this.onTap,
    this.isSelected = false,
    this.indexNumber,
  });

  final Station station;
  final VoidCallback onTap;
  final bool isSelected;
  final int? indexNumber;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accentColor = Color(station.palette.accentHex);

    return Material(
      color: isSelected
          ? AppColors.deepEspresso
          : Color(station.palette.surfaceTintHex),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        side: BorderSide(
          color: isSelected ? AppColors.deepEspresso : AppColors.border,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 3,
                height: 32,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.pistachio : accentColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (indexNumber != null) ...<Widget>[
                Text(
                  indexNumber!.toString().padLeft(2, '0'),
                  style: textTheme.labelMedium?.copyWith(
                    fontSize: 11,
                    letterSpacing: 1.0,
                    color: isSelected
                        ? AppColors.pistachio
                        : AppColors.textMuted,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      station.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleLarge?.copyWith(
                        fontSize: 19,
                        color: isSelected
                            ? AppColors.warmIvory
                            : AppColors.deepEspresso,
                      ),
                    ),
                    Text(
                      station.editorialPersona,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
                        color: isSelected
                            ? AppColors.champagneBeige
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_outward_rounded,
                size: 15,
                color: isSelected ? AppColors.warmIvory : accentColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
