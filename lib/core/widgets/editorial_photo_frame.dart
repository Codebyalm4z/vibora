import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/theme/app_colors.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/features/cafes/domain/entities/cafe_preview.dart';

/// Renders either a cached network photograph when [plate.imageUrl] is provided
/// or an understated editorial tonal plate for offline-safe Milestone 1 demos.
class EditorialPhotoFrame extends StatelessWidget {
  const EditorialPhotoFrame({
    super.key,
    required this.plate,
    this.aspectRatio = 16 / 10,
    this.showDemoBadge = true,
    this.borderRadius,
  });

  final DemoGalleryPlate plate;
  final double aspectRatio;
  final bool showDemoBadge;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(AppSpacing.radiusSm);

    return ClipRRect(
      borderRadius: radius,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (plate.imageUrl != null && plate.imageUrl!.isNotEmpty)
              CachedNetworkImage(
                imageUrl: plate.imageUrl!,
                fit: BoxFit.cover,
                placeholder: (context, url) => _EditorialPlateArt(plate: plate),
                errorWidget: (context, url, error) =>
                    _EditorialPlateArt(plate: plate),
              )
            else
              _EditorialPlateArt(plate: plate),
            if (showDemoBadge)
              Positioned(
                top: AppSpacing.sm,
                left: AppSpacing.sm,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightCard.withValues(alpha: 0.95),
                    border: Border.all(color: AppColors.burnishedBrass),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
                  ),
                  child: Text(
                    'DEMO PREVIEW',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontSize: 10,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepOxblood,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EditorialPlateArt extends StatelessWidget {
  const _EditorialPlateArt({required this.plate});

  final DemoGalleryPlate plate;

  @override
  Widget build(BuildContext context) {
    final bgColor = Color(plate.toneHex);
    final accentColor = Color(plate.accentHex);

    return ColoredBox(
      color: bgColor,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          CustomPaint(
            painter: _ArchitecturalPlatePainter(accentColor: accentColor),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightCard.withValues(alpha: 0.92),
                  border: Border.all(color: AppColors.borderStrong),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
                ),
                child: Text(
                  plate.plateTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.deepEspresso,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArchitecturalPlatePainter extends CustomPainter {
  const _ArchitecturalPlatePainter({required this.accentColor});

  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final archPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;

    final linePaint = Paint()
      ..color = accentColor.withValues(alpha: 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // Subtle editorial arch silhouette
    final archRect = Rect.fromCenter(
      center: Offset(size.width * 0.72, size.height * 0.56),
      width: size.width * 0.34,
      height: size.height * 0.68,
    );
    final archPath = Path()
      ..moveTo(archRect.left, archRect.bottom)
      ..lineTo(archRect.left, archRect.top + archRect.width / 2)
      ..arcTo(
        Rect.fromLTWH(
          archRect.left,
          archRect.top,
          archRect.width,
          archRect.width,
        ),
        3.14159,
        3.14159,
        false,
      )
      ..lineTo(archRect.right, archRect.bottom)
      ..close();
    canvas.drawPath(archPath, archPaint);
    canvas.drawPath(archPath, linePaint);

    // Subtle minimalist horizon line
    canvas.drawLine(
      Offset(size.width * 0.08, size.height * 0.76),
      Offset(size.width * 0.92, size.height * 0.76),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ArchitecturalPlatePainter oldDelegate) {
    return oldDelegate.accentColor != accentColor;
  }
}
