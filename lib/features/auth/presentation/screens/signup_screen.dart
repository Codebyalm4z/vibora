import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/router/app_routes.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/core/errors/app_exception.dart' as app_err;
import 'package:vibora/features/auth/presentation/providers/auth_providers.dart';
import 'package:vibora/features/auth/presentation/widgets/auth_form_shell.dart';

/// Email & password registration screen connected to Supabase Auth & profiles.
class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  bool _obscurePassword = true;
  String? _confirmationBanner;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    ref.read(authControllerProvider.notifier).clearError();
    setState(() => _confirmationBanner = null);

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final result = await ref
        .read(authControllerProvider.notifier)
        .signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          fullName: _nameController.text.trim(),
        );

    if (!mounted || result == null) {
      return;
    }

    if (result.requiresEmailConfirmation) {
      setState(() {
        _confirmationBanner =
            'Account created. Please verify your email address via the link '
            'we sent to ${_emailController.text.trim()} before signing in.';
      });
    } else {
      context.go(AppRoutes.profile);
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
      appBarTitle: 'Create Account',
      eyebrow: 'JOIN VIBORA · MUMBAI',
      heading: 'Create Your Account',
      subtitle:
          'Save your favourite spots across Western, Central, Harbour, and '
          'Trans-Harbour lines.',
      errorMessage: errorMsg,
      infoMessage: _confirmationBanner,
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            'Already a member?',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          TextButton(
            onPressed: isLoading ? null : () => context.go(AppRoutes.login),
            child: const Text('Sign in'),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              enabled: !isLoading,
              decoration: const InputDecoration(
                labelText: 'Full name',
                hintText: 'Aarav Kulkarni',
              ),
              validator: (value) {
                if ((value?.trim() ?? '').isEmpty) {
                  return 'Enter your full name.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const <String>[AutofillHints.email],
              enabled: !isLoading,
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
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              enabled: !isLoading,
              decoration: InputDecoration(
                labelText: 'Password',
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
              enabled: !isLoading,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(labelText: 'Confirm password'),
              validator: (value) {
                if (value != _passwordController.text) {
                  return 'Passwords do not match.';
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
                  : const Text('Create Account'),
            ),
          ],
        ),
      ),
    );
  }
}
