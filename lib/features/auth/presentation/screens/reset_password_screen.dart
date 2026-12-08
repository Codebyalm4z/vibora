import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/router/app_routes.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/core/errors/app_exception.dart' as app_err;
import 'package:vibora/features/auth/presentation/providers/auth_providers.dart';
import 'package:vibora/features/auth/presentation/widgets/auth_form_shell.dart';

/// Password update screen used both after Supabase password-recovery deep links
/// and for authenticated members changing their password.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _updated = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    ref.read(authControllerProvider.notifier).clearError();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final ok = await ref
        .read(authControllerProvider.notifier)
        .updatePassword(newPassword: _passwordController.text);

    if (ok && mounted) {
      setState(() => _updated = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final currentUser = ref.watch(currentAuthUserProvider);
    final isLoading = authState.isLoading;
    final errorMsg = authState.hasError
        ? (authState.error is app_err.AppException
              ? (authState.error as app_err.AppException).message
              : authState.error.toString())
        : null;

    if (currentUser == null && !_updated) {
      return AuthFormShell(
        appBarTitle: 'Set New Password',
        eyebrow: 'ACCOUNT RECOVERY · VIBORA',
        heading: 'Recovery Session Required',
        subtitle:
            'Open the password recovery link sent to your email, or request a '
            'new recovery email below.',
        footer: TextButton(
          onPressed: () => context.go(AppRoutes.login),
          child: const Text('Back to Sign In'),
        ),
        child: ElevatedButton(
          onPressed: () => context.go(AppRoutes.forgotPassword),
          child: const Text('Request Reset Link'),
        ),
      );
    }

    return AuthFormShell(
      appBarTitle: 'Set New Password',
      eyebrow: 'ACCOUNT SECURITY · VIBORA',
      heading: 'Update Your Password',
      subtitle: 'Choose a strong password of at least 6 characters.',
      errorMessage: errorMsg,
      infoMessage: _updated ? 'Your password has been updated securely.' : null,
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          TextButton(
            onPressed: () => context.go(AppRoutes.profile),
            child: const Text('Go to Profile'),
          ),
          TextButton(
            onPressed: () => context.go(AppRoutes.home),
            child: const Text('Back to Home'),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              enabled: !isLoading && !_updated,
              decoration: InputDecoration(
                labelText: 'New password',
                hintText: 'Minimum 6 characters',
                suffixIcon: IconButton(
                  tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 19,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.length < 6) {
                  return 'Password must be at least 6 characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _confirmController,
              obscureText: _obscurePassword,
              enabled: !isLoading && !_updated,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Confirm new password',
              ),
              validator: (value) {
                if (value != _passwordController.text) {
                  return 'Passwords do not match.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            if (_updated)
              ElevatedButton(
                onPressed: () => context.go(AppRoutes.profile),
                child: const Text('Continue to Profile'),
              )
            else
              ElevatedButton(
                onPressed: isLoading ? null : _submit,
                child: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save New Password'),
              ),
          ],
        ),
      ),
    );
  }
}
