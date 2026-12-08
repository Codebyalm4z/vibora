import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/router/app_routes.dart';
import 'package:vibora/app/theme/app_colors.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/app/theme/app_typography.dart';
import 'package:vibora/core/widgets/editorial_page_body.dart';

/// Shared Mumbai Royalty editorial card layout for authentication screens.
class AuthFormShell extends StatelessWidget {
  const AuthFormShell({
    super.key,
    required this.appBarTitle,
    required this.eyebrow,
    required this.heading,
    required this.subtitle,
    required this.child,
    this.errorMessage,
    this.infoMessage,
    this.footer,
  });

  final String appBarTitle;
  final String eyebrow;
  final String heading;
  final String subtitle;
  final String? errorMessage;
  final String? infoMessage;
  final Widget child;
  final Widget? footer;

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => _handleBack(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(appBarTitle),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: EditorialPageBody(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(eyebrow, style: AppTypography.eyebrow),
                const SizedBox(height: AppSpacing.xs),
                Text(heading, style: textTheme.displayMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(subtitle, style: textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.lightCard,
                    border: Border.all(color: AppColors.borderStrong),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (errorMessage != null) ...<Widget>[
                        _InlineFeedbackBanner(
                          message: errorMessage!,
                          isError: true,
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      if (infoMessage != null) ...<Widget>[
                        _InlineFeedbackBanner(
                          message: infoMessage!,
                          isError: false,
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      child,
                    ],
                  ),
                ),
                if (footer != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  footer!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InlineFeedbackBanner extends StatelessWidget {
  const _InlineFeedbackBanner({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final accent = isError ? AppColors.error : AppColors.deepForestGreen;
    final bg = isError
        ? AppColors.error.withValues(alpha: 0.08)
        : AppColors.mutedPistachio.withValues(alpha: 0.35);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: accent.withValues(alpha: 0.45)),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            isError
                ? Icons.error_outline_rounded
                : Icons.check_circle_outline_rounded,
            size: 18,
            color: accent,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.deepEspresso, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
