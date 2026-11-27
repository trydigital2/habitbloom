import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/validators.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/section_header.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeControllerProvider);
    final userAsync = ref.watch(userProfileProvider);
    final notificationState = ref.watch(notificationControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final notificationsEnabled = userAsync.value?.notificationsEnabled ?? true;

    ref.listen(notificationControllerProvider, (previous, next) {
      showMutationFeedback(context, next.error, next.message);
    });
    ref.listen(authControllerProvider, (previous, next) {
      showMutationFeedback(context, next.error, next.message);
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          AppSpacing.md,
          AppSpacing.pagePadding,
          100,
        ),
        children: <Widget>[
          if (!AppConfig.useFirebase) _LocalModeBanner(),
          SectionHeader(
            title: 'Appearance',
            subtitle: 'Make HabitBloom feel like yours',
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Wrap(
              spacing: AppSpacing.sm,
              children: ThemeMode.values.map((mode) {
                final selected = mode == themeMode;
                return ChoiceChip(
                  label: Text(_themeLabel(mode)),
                  avatar: Icon(_themeIcon(mode), size: 17),
                  selected: selected,
                  onSelected: (_) {
                    unawaited(
                      ref.read(themeControllerProvider.notifier).setMode(mode),
                    );
                  },
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(
            title: 'Notifications',
            subtitle: 'Gentle reminders, never spam',
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: SwitchListTile(
              value: notificationsEnabled,
              onChanged: (value) => unawaited(
                ref
                    .read(notificationControllerProvider.notifier)
                    .setEnabled(value),
              ),
              title: const Text('Habit reminders'),
              subtitle: const Text('Notify me when a habit is due'),
              secondary: const Icon(Icons.notifications_active_outlined),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: notificationState.loading
                ? null
                : () => unawaited(
                    ref
                        .read(notificationControllerProvider.notifier)
                        .sendTestNotification(),
                  ),
            icon: const Icon(Icons.notifications_none_rounded),
            label: const Text('Send test notification'),
          ),
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(title: 'Security', subtitle: 'Keep your account safe'),
          const SizedBox(height: AppSpacing.md),
          _ChangePasswordCard(authLoading: authState.loading),
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(title: 'More'),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text(AppStrings.privacy),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go('/profile/privacy'),
                ),
                Divider(
                  height: 1,
                  color: Theme.of(
                    context,
                  ).colorScheme.outline.withValues(alpha: 0.15),
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text(AppStrings.about),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go('/profile/about'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          OutlinedButton.icon(
            onPressed: authState.loading
                ? null
                : () async {
                    final confirmed = await showAppConfirmation(
                      context: context,
                      title: 'Delete account?',
                      body:
                          'This permanently removes your habits, history and achievements. '
                          'This cannot be undone.',
                      confirmLabel: 'Delete everything',
                      destructive: true,
                    );
                    if (!confirmed || !context.mounted) return;
                    await ref
                        .read(authControllerProvider.notifier)
                        .deleteAccount();
                  },
            icon: const Icon(Icons.delete_forever_outlined, color: Colors.red),
            label: const Text(
              'Delete account',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'Follow system';
    }
  }

  IconData _themeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return Icons.light_mode_outlined;
      case ThemeMode.dark:
        return Icons.dark_mode_outlined;
      case ThemeMode.system:
        return Icons.brightness_auto_outlined;
    }
  }
}

class _LocalModeBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.cloud_off_rounded),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Local mode is active. Your data is stored on this device until Firebase is configured.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChangePasswordCard extends ConsumerStatefulWidget {
  const _ChangePasswordCard({required this.authLoading});

  final bool authLoading;

  @override
  ConsumerState<_ChangePasswordCard> createState() =>
      _ChangePasswordCardState();
}

class _ChangePasswordCardState extends ConsumerState<_ChangePasswordCard> {
  final _controller = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppTextField(
            controller: _controller,
            label: AppStrings.email,
            hint: 'you@example.com',
            prefixIcon: Icons.email_outlined,
            validator: Validators.email,
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: 'Send password reset link',
            icon: Icons.email_rounded,
            expanded: false,
            loading: _sending || widget.authLoading,
            onPressed: () async {
              final error = Validators.validateOrThrow(
                Validators.email(_controller.text),
              );
              if (error != null) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(error)));
                return;
              }
              final messenger = ScaffoldMessenger.of(context);
              setState(() => _sending = true);
              final sent = await ref
                  .read(authControllerProvider.notifier)
                  .sendPasswordResetEmail(_controller.text.trim());
              if (mounted) setState(() => _sending = false);
              if (sent && mounted) {
                messenger.showSnackBar(
                  const SnackBar(content: Text('Reset instructions sent')),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
