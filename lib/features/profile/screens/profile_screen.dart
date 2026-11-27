import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/app_user.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/core_providers.dart';
import '../../../providers/settings_provider.dart';
import '../../../providers/stats_provider.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_error.dart';
import '../../../shared/widgets/app_loading.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../../shared/widgets/user_avatar.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProfileProvider);
    final status = ref.watch(authControllerProvider);
    final stats = ref.watch(statsProvider);
    final themeMode = ref.watch(themeControllerProvider);

    ref.listen(authControllerProvider, (previous, next) {
      showMutationFeedback(context, next.error, next.message);
    });

    if (userAsync.isLoading) {
      return const Scaffold(body: AppLoading(message: 'Loading profile...'));
    }
    if (userAsync.hasError || userAsync.value == null) {
      return Scaffold(
        body: AppError(
          message: userAsync.error?.toString() ?? 'Please sign in again.',
          onRetry: () => ref.invalidate(userProfileProvider),
        ),
      );
    }

    final user = userAsync.value!;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.profile),
        actions: <Widget>[
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.go('/profile/settings'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          AppSpacing.md,
          AppSpacing.pagePadding,
          100,
        ),
        children: <Widget>[
          Center(
            child: EditableAvatar(
              name: user.name,
              imagePath: user.profileImage,
              onEdit: () => _pickImage(ref, user),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            user.name,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            user.email,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.62),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: Chip(
              avatar: const Icon(Icons.calendar_month_rounded, size: 15),
              label: Text(
                'Growing since ${DateUtilsX.formatMonthYear(user.createdAt)}',
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(title: 'At a glance', subtitle: 'Your journey so far'),
          const SizedBox(height: AppSpacing.md),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            childAspectRatio: 1.7,
            children: <Widget>[
              StatTile(
                icon: Icons.check_circle_outline_rounded,
                label: 'Completions',
                value: '${stats.totalCompletions}',
              ),
              StatTile(
                icon: Icons.local_fire_department_rounded,
                label: 'Current streak',
                value: '${stats.currentStreak}',
              ),
              StatTile(
                icon: Icons.checklist_rounded,
                label: 'Active habits',
                value: '${stats.activeHabits}',
              ),
              StatTile(
                icon: Icons.emoji_events_outlined,
                label: 'Best streak',
                value: '${stats.longestStreak}',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(title: 'Account'),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                _ProfileTile(
                  icon: Icons.person_outline_rounded,
                  title: 'Edit name',
                  subtitle: user.name,
                  onTap: () => _editName(context, ref, user),
                ),
                _divider(context),
                _ProfileTile(
                  icon: Icons.settings_outlined,
                  title: 'Settings',
                  subtitle: 'Theme, reminders and more',
                  onTap: () => context.go('/profile/settings'),
                ),
                _divider(context),
                _ProfileTile(
                  icon: Icons.dark_mode_outlined,
                  title: 'Appearance',
                  subtitle: _themeLabel(themeMode),
                  onTap: () => context.go('/profile/settings'),
                ),
                _divider(context),
                _ProfileTile(
                  icon: Icons.privacy_tip_outlined,
                  title: AppStrings.privacy,
                  subtitle: 'How your data is handled',
                  onTap: () => context.go('/profile/privacy'),
                ),
                _divider(context),
                _ProfileTile(
                  icon: Icons.info_outline_rounded,
                  title: AppStrings.about,
                  subtitle: 'About HabitBloom',
                  onTap: () => context.go('/profile/about'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          OutlinedButton.icon(
            onPressed: status.loading
                ? null
                : () async {
                    final confirmed = await showAppConfirmation(
                      context: context,
                      title: 'Sign out?',
                      body: 'You can sign back in any time.',
                      confirmLabel: 'Sign out',
                      destructive: false,
                    );
                    if (!confirmed || !context.mounted) return;
                    await ref.read(authControllerProvider.notifier).signOut();
                  },
            icon: const Icon(Icons.logout_rounded),
            label: const Text(AppStrings.signOut),
          ),
        ],
      ),
    );
  }

  Widget _divider(BuildContext context) => Divider(
    height: 1,
    color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.15),
  );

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

  Future<void> _editName(
    BuildContext context,
    WidgetRef ref,
    AppUser user,
  ) async {
    final controller = TextEditingController(text: user.name);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit your name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Display name'),
          maxLength: 40,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final error = Validators.name(controller.text);
              if (error != null) return;
              Navigator.pop(context, controller.text.trim());
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null || result.isEmpty) return;
    await ref
        .read(authControllerProvider.notifier)
        .updateUser(user.copyWith(name: result));
  }

  Future<void> _pickImage(WidgetRef ref, AppUser user) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 640,
      maxHeight: 640,
    );
    if (file == null) return;
    final url = await ref
        .read(profileImageServiceProvider)
        .upload(userId: user.id, file: file);
    await ref
        .read(authControllerProvider.notifier)
        .updateUser(user.copyWith(profileImage: url));
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
