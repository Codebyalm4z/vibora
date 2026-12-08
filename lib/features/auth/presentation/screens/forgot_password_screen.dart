import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/router/app_routes.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/core/errors/app_exception.dart' as app_err;
import 'package:vibora/features/auth/presentation/providers/auth_providers.dart';
import 'package:vibora/features/auth/presentation/widgets/auth_form_shell.dart';

/// Forgot password request flow calling `resetPasswordForEmail`.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    ref.read(authControllerProvider.notifier).clearError();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final ok = await ref
        .read(authControllerProvider.notifier)
        .sendPasswordReset(email: _emailController.text.trim());

    if (ok && mounted) {
      setState(() => _sent = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;
    final errorMsg = authState.hasError
        ? (authState.error is app_err.AppException
              ? (authState.error as app_err.AppException).message
              : authState.error.toString())
        : null;

    return AuthFormShell(
      appBarTitle: 'Reset Password',
      eyebrow: 'ACCOUNT RECOVERY · VIBORA',
      heading: 'Forgot Password?',
      subtitle:
          'Enter the email linked to your account and we will send a recovery '
          'link.',
      errorMessage: errorMsg,
      infoMessage: _sent
          ? 'If an account matches ${_emailController.text.trim()}, a password '
                'reset email has been sent. Open that link to set a new password.'
          : null,
      footer: TextButton(
        onPressed: isLoading ? null : () => context.go(AppRoutes.login),
        child: const Text('Return to Sign In'),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              enabled: !isLoading,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Email address',
                hintText: 'you@example.com',
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty ||
                    !text.contains('@') ||
                    !text.contains('.')) {
                  return 'Enter a valid email address.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              onPressed: isLoading ? null : _submit,
              child: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_sent ? 'Resend Reset Link' : 'Send Reset Link'),
            ),
          ],
        ),
      ),
    );
  }
}
