import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/theme/app_colors.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/core/layout/app_breakpoints.dart';

/// Centers page content within [AppBreakpoints.maxContentWidth] with
/// responsive horizontal breathing room and optional pull-to-refresh.
class EditorialPageBody extends StatelessWidget {
  const EditorialPageBody({
    super.key,
    required this.child,
    this.topPadding = AppSpacing.lg,
    this.bottomPadding = AppSpacing.xxl,
    this.onRefresh,
  });

  final Widget child;
  final double topPadding;
  final double bottomPadding;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth <= AppBreakpoints.mobileMax;
          final horizontalPadding = isCompact ? AppSpacing.md : AppSpacing.xl;

          final scrollView = SingleChildScrollView(
            physics: onRefresh != null
                ? const AlwaysScrollableScrollPhysics()
                : null,
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              topPadding,
              horizontalPadding,
              bottomPadding,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppBreakpoints.maxContentWidth,
                ),
                child: child,
              ),
            ),
          );

          if (onRefresh == null) {
            return scrollView;
          }

          return RefreshIndicator(
            color: AppColors.royalBurgundy,
            backgroundColor: AppColors.lightCard,
            onRefresh: onRefresh!,
            child: scrollView,
          );
        },
      ),
    );
  }
}
