import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_header.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.privacy)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          AppSpacing.md,
          AppSpacing.pagePadding,
          100,
        ),
        children: const <Widget>[
          _Intro(),
          SectionHeader(title: 'What we store'),
          SizedBox(height: AppSpacing.md),
          _InfoCard(
            icon: Icons.person_outline_rounded,
            title: 'Your account',
            body:
                'Your name, email address and display preferences. '
                'Your password is never stored in plain text.',
          ),
          _InfoCard(
            icon: Icons.checklist_rounded,
            title: 'Your habits',
            body:
                'Habits, completion history and achievements are tied to your account '
                'so they stay available across devices when cloud sync is enabled.',
          ),
          _InfoCard(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            body:
                'Reminder times are stored locally so HabitBloom can notify you '
                'at the right moment. You can turn reminders off any time.',
          ),
          SizedBox(height: AppSpacing.xxl),
          SectionHeader(title: 'Your control'),
          SizedBox(height: AppSpacing.md),
          _InfoCard(
            icon: Icons.visibility_off_outlined,
            title: 'Private by default',
            body:
                'HabitBloom does not sell your data or share it with advertisers. '
                'Firestore and Storage security rules restrict access to your own account.',
          ),
          _InfoCard(
            icon: Icons.delete_forever_outlined,
            title: 'Delete your data',
            body:
                'Open Settings → Delete account to permanently remove your account, '
                'habits, history and achievements.',
          ),
          SizedBox(height: AppSpacing.xxl),
          _Footer(),
        ],
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Text(
        'Your habits are personal. Here is a plain-language summary of how '
        'HabitBloom handles your information.',
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    body,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.68),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Text(
      'Last updated: 2026',
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
      ),
      textAlign: TextAlign.center,
    );
  }
}
