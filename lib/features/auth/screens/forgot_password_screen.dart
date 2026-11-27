import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../providers/auth_provider.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../../shared/widgets/primary_button.dart';
import '../widgets/auth_scaffold.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final code = await ref
        .read(authControllerProvider.notifier)
        .requestPasswordReset(_emailController.text.trim());
    if (!mounted) return;
    final state = ref.read(authControllerProvider);
    if (state.error != null) {
      showMutationFeedback(context, state.error, null);
      return;
    }
    if (code == null) {
      showMutationFeedback(
        context,
        null,
        'Check your inbox for the reset link',
      );
      return;
    }
    final useCode = await showAppConfirmation(
      context: context,
      title: 'Your reset code',
      body: 'Use this one-time code within 15 minutes: $code',
      confirmLabel: 'Use code',
      destructive: false,
    );
    if (!useCode || !mounted) return;
    context.go(
      Uri(
        path: '/reset-password',
        queryParameters: <String, String>{
          'email': _emailController.text.trim(),
          'code': code,
        },
      ).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    return AuthScaffold(
      title: 'Reset your password',
      subtitle: AppConfig.useFirebase
          ? 'We will email you a secure password reset link.'
          : 'Local mode generates a one-time reset code for your account.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTextField(
              controller: _emailController,
              label: 'Email address',
              hint: 'you@example.com',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Send reset instructions',
              onPressed: _submit,
              loading: state.loading,
              icon: Icons.send_rounded,
            ),
            const SizedBox(height: AppSpacing.md),
            TextButton(
              onPressed: () => context.go('/login'),
              child: const Text('Back to sign in'),
            ),
          ],
        ),
      ),
    );
  }
}
