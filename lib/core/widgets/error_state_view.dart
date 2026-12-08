import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/theme/app_colors.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/core/errors/app_exception.dart';

/// Restrained Mumbai Royalty editorial error state with optional retry action.
class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    super.key,
    this.title = 'Unable to load right now',
    this.description = 'We could not refresh this Mumbai edition. Check your connection and try again.',
    this.icon = Icons.cloud_off_rounded,
    this.retryLabel = 'Try Again',
    this.onRetry,
    this.compact = false,
  });

  /// Creates an [ErrorStateView] directly from a typed [AppException].
  factory ErrorStateView.fromException({
    Key? key,
    required AppException error,
    String? title,
    String retryLabel = 'Try Again',
    VoidCallback? onRetry,
    bool compact = false,
  }) {
    final resolvedTitle =
        title ??
        switch (error) {
          AuthException() => 'Sign-in needed',
          LocationException() => 'Location unavailable',
          ConfigException() => 'Configuration required',
          DataFormatException() => 'Unexpected data received',
          NetworkException() => 'Connection interrupted',
        };

    final resolvedIcon = switch (error) {
      AuthException() => Icons.lock_outline_rounded,
      LocationException() => Icons.location_off_outlined,
      ConfigException() => Icons.tune_rounded,
      DataFormatException() => Icons.warning_amber_rounded,
      NetworkException() => Icons.wifi_off_rounded,
    };

    return ErrorStateView(
      key: key,
      title: resolvedTitle,
      description: error.message,
      icon: resolvedIcon,
      retryLabel: retryLabel,
      onRetry: onRetry,
      compact: compact,
    );
  }

  final String title;
  final String description;
  final IconData icon;
  final String retryLabel;
  final VoidCallback? onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final padding = compact ? AppSpacing.md : AppSpacing.xl;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: compact ? 360 : 420),
        child: Container(
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            color: AppColors.warmSand.withValues(alpha: 0.65),
            border: Border.all(color: AppColors.borderStrong),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.lightCard,
                  border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.45),
                  ),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Icon(icon, size: 22, color: AppColors.error),
              ),
              SizedBox(height: compact ? AppSpacing.sm : AppSpacing.md),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium?.copyWith(
                  fontSize: compact ? 19 : 22,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                description,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium,
              ),
              if (onRetry != null) ...<Widget>[
                SizedBox(height: compact ? AppSpacing.md : AppSpacing.lg),
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(retryLabel),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
