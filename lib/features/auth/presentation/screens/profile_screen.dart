import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/router/app_routes.dart';
import 'package:vibora/app/theme/app_colors.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/app/theme/app_typography.dart';
import 'package:vibora/core/errors/app_exception.dart' as app_err;
import 'package:vibora/core/network/supabase_error_mapper.dart';
import 'package:vibora/core/widgets/editorial_page_body.dart';
import 'package:vibora/core/widgets/editorial_section_header.dart';
import 'package:vibora/core/widgets/empty_state_view.dart';
import 'package:vibora/core/widgets/error_state_view.dart';
import 'package:vibora/core/widgets/loading_skeleton.dart';
import 'package:vibora/features/auth/domain/entities/auth_models.dart';
import 'package:vibora/features/auth/presentation/providers/auth_providers.dart';
import 'package:vibora/features/saved/presentation/providers/saved_cafes_provider.dart';

/// User account and `public.profiles` management screen.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _avatarUrlController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();

  bool _isPublic = false;
  String? _hydratedProfileKey;
  String? _statusNotice;

  static final RegExp _usernamePattern = RegExp(r'^[a-z0-9_]{3,30}$');

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _avatarUrlController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _syncControllers(UserProfile profile) {
    final key =
        '${profile.id}|${profile.updatedAtIso}|${profile.displayName}|${profile.username}';
    if (_hydratedProfileKey == key) {
      return;
    }
    _hydratedProfileKey = key;
    _nameController.text = profile.displayName ?? '';
    _usernameController.text = profile.username ?? '';
    _avatarUrlController.text = profile.avatarUrl ?? '';
    _bioController.text = profile.bio ?? '';
    _isPublic = profile.isPublic;
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  Future<void> _saveProfile() async {
    ref.read(authControllerProvider.notifier).clearError();
    setState(() => _statusNotice = null);

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final updated = await ref
        .read(authControllerProvider.notifier)
        .updateProfile(
          displayName: _nameController.text.trim(),
          username: _usernameController.text.trim().toLowerCase(),
          avatarUrl: _avatarUrlController.text.trim(),
          bio: _bioController.text.trim(),
          isPublic: _isPublic,
        );

    if (updated != null && mounted) {
      setState(() => _statusNotice = 'Your VIBORA profile has been saved.');
    }
  }

  Future<void> _signOut() async {
    final ok = await ref.read(authControllerProvider.notifier).signOut();
    if (ok && mounted) {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentAuthUserProvider);
    final profileAsync = ref.watch(userProfileProvider);
    final authMutation = ref.watch(authControllerProvider);
    final savedCount = ref.watch(savedCafeIdsProvider).length;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => _handleBack(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Member Account'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: EditorialPageBody(
        onRefresh: currentUser == null
            ? null
            : () async {
                ref.invalidate(userProfileProvider);
                await ref.read(userProfileProvider.future);
              },
        child: currentUser == null
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: Column(
                  children: <Widget>[
                    EmptyStateView(
                      icon: Icons.person_outline_rounded,
                      title: 'Sign in to your VIBORA account',
                      description:
                          'Create an account or sign in to sync your saved Mumbai '
                          'cafes across devices and manage your member profile.',
                      actionLabel: 'Sign In',
                      onAction: () => context.push(AppRoutes.login),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextButton(
                      onPressed: () => context.push(AppRoutes.signup),
                      child: const Text('Create a new account'),
                    ),
                  ],
                ),
              )
            : profileAsync.when(
                loading: () =>
                    const LoadingSkeletonGrid(columns: 1, itemCount: 2),
                error: (error, stackTrace) => ErrorStateView.fromException(
                  error: SupabaseErrorMapper.map(error, stackTrace),
                  onRetry: () => ref.invalidate(userProfileProvider),
                ),
                data: (profile) {
                  final effectiveProfile =
                      profile ??
                      UserProfile(
                        id: currentUser.id,
                        email: currentUser.email,
                        displayName: currentUser.displayName,
                        createdAtIso: currentUser.createdAtIso,
                      );
                  _syncControllers(effectiveProfile);

                  final isBusy = authMutation.isLoading;
                  final errorText = authMutation.hasError
                      ? (authMutation.error is app_err.AppException
                            ? (authMutation.error as app_err.AppException)
                                  .message
                            : authMutation.error.toString())
                      : null;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const EditorialSectionHeader(
                        eyebrow: 'MEMBER PROFILE · PRIVATE & SYNCED',
                        title: 'Your VIBORA Account',
                        subtitle:
                            'Manage how your profile appears across community '
                            'contributions and saved Mumbai spots.',
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Profile Identity Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: AppColors.warmSand.withValues(alpha: 0.65),
                          border: Border.all(color: AppColors.borderStrong),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusSm,
                          ),
                        ),
                        child: Wrap(
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.md,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            _ProfileAvatar(profile: effectiveProfile),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  effectiveProfile.preferredName,
                                  style: textTheme.headlineMedium,
                                ),
                                if (effectiveProfile.username != null)
                                  Text(
                                    '@${effectiveProfile.username}',
                                    style: textTheme.labelMedium?.copyWith(
                                      color: AppColors.royalBurgundy,
                                    ),
                                  ),
                                if (effectiveProfile.email != null) ...<Widget>[
                                  const SizedBox(height: 2),
                                  Text(
                                    effectiveProfile.email!,
                                    style: textTheme.bodyMedium,
                                  ),
                                ],
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: AppSpacing.sm,
                                  runSpacing: 4,
                                  children: <Widget>[
                                    Text(
                                      effectiveProfile.createdAtIso.isNotEmpty
                                          ? 'Member since ${effectiveProfile.createdAtIso}'
                                          : 'Active Member',
                                      style: textTheme.bodySmall,
                                    ),
                                    Text(
                                      '· $savedCount saved ${savedCount == 1 ? 'cafe' : 'cafes'}',
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Editable Profile Form (`public.profiles`)
                      Material(
                        color: AppColors.lightCard,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusSm,
                          ),
                          side: const BorderSide(color: AppColors.borderStrong),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Text(
                                  'PROFILE DETAILS',
                                  style: AppTypography.eyebrow,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                if (errorText != null) ...<Widget>[
                                  Text(
                                    errorText,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: AppColors.error,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                ],
                                if (_statusNotice != null) ...<Widget>[
                                  Text(
                                    _statusNotice!,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: AppColors.deepForestGreen,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                ],
                                TextFormField(
                                  controller: _nameController,
                                  enabled: !isBusy,
                                  decoration: const InputDecoration(
                                    labelText: 'Full name',
                                    hintText: 'Your display name',
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                TextFormField(
                                  controller: _usernameController,
                                  enabled: !isBusy,
                                  decoration: const InputDecoration(
                                    labelText: 'Username (optional)',
                                    hintText: 'e.g. bandra_brew_99',
                                    helperText: '3–30 lowercase letters, numbers, or underscores.',
                                  ),
                                  validator: (value) {
                                    final normalized =
                                        value?.trim().toLowerCase() ?? '';
                                    if (normalized.isNotEmpty &&
                                        !_usernamePattern.hasMatch(
                                          normalized,
                                        )) {
                                      return 'Use 3–30 lowercase letters, digits, or _.';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: AppSpacing.md),
                                TextFormField(
                                  controller: _avatarUrlController,
                                  enabled: !isBusy,
                                  decoration: const InputDecoration(
                                    labelText: 'Profile photo URL (optional)',
                                    hintText: 'https://...',
                                  ),
                                  validator: (value) {
                                    final trimmed = value?.trim() ?? '';
                                    if (trimmed.isNotEmpty &&
                                        !trimmed.startsWith('http://') &&
                                        !trimmed.startsWith('https://')) {
                                      return 'Enter a valid http:// or https:// image URL.';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: AppSpacing.md),
                                TextFormField(
                                  controller: _bioController,
                                  enabled: !isBusy,
                                  maxLines: 2,
                                  decoration: const InputDecoration(
                                    labelText: 'Bio (optional)',
                                    hintText: 'Favourite coffee order or Mumbai station',
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  value: _isPublic,
                                  onChanged: isBusy
                                      ? null
                                      : (val) =>
                                            setState(() => _isPublic = val),
                                  title: const Text(
                                    'Show display name on public reviews',
                                  ),
                                  subtitle: const Text(
                                    'When off, your profile stays private and reviews show "VIBORA Member".',
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                ElevatedButton(
                                  onPressed: isBusy ? null : _saveProfile,
                                  child: isBusy
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text('Save Profile'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Security & Logout Controls
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: <Widget>[
                          OutlinedButton.icon(
                            onPressed: isBusy
                                ? null
                                : () => context.push(AppRoutes.resetPassword),
                            icon: const Icon(
                              Icons.lock_reset_rounded,
                              size: 18,
                            ),
                            label: const Text('Change Password'),
                          ),
                          OutlinedButton.icon(
                            onPressed: isBusy ? null : _signOut,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.error,
                              side: const BorderSide(color: AppColors.error),
                            ),
                            icon: const Icon(Icons.logout_rounded, size: 18),
                            label: const Text('Sign Out'),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final name = profile.preferredName.trim();
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'V';
    final url = profile.avatarUrl;

    if (url != null && url.isNotEmpty) {
      return ClipOval(
        child: SizedBox(
          width: 64,
          height: 64,
          child: CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            errorWidget: (context, url, error) =>
                _InitialAvatar(initial: initial),
          ),
        ),
      );
    }

    return _InitialAvatar(initial: initial);
  }
}

class _InitialAvatar extends StatelessWidget {
  const _InitialAvatar({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.royalBurgundy,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.burnishedBrass, width: 1.5),
      ),
      child: Text(
        initial,
        style: Theme.of(context).textTheme.headlineMedium
            ?.copyWith(color: AppColors.richWarmIvory),
      ),
    );
  }
}
