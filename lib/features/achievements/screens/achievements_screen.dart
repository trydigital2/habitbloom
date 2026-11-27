import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/achievement.dart';
import '../../../data/models/enums.dart';
import '../../../providers/achievement_provider.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_error.dart';
import '../../../shared/widgets/app_loading.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/section_header.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final achievementsAsync = ref.watch(achievementsProvider);
    final controller = ref.watch(achievementControllerProvider);

    ref.listen(achievementControllerProvider, (previous, next) {
      showMutationFeedback(context, next.error, next.message);
    });

    if (achievementsAsync.isLoading) {
      return const Scaffold(
        body: AppLoading(message: 'Gathering your trophies...'),
      );
    }
    if (achievementsAsync.hasError) {
      return Scaffold(
        body: AppError(
          message:
              achievementsAsync.error?.toString() ?? AppStrings.somethingWrong,
          onRetry: () => ref.invalidate(achievementsProvider),
        ),
      );
    }

    final unlocked = achievementsAsync.value ?? const <Achievement>[];
    final byType = <AchievementType, Achievement>{
      for (final achievement in unlocked) achievement.type: achievement,
    };
    final total = Achievement.catalog.length;
    final progress = total == 0 ? 0.0 : unlocked.length / total;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.achievements)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          AppSpacing.md,
          AppSpacing.pagePadding,
          100,
        ),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.tertiary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.emoji_events_rounded,
                      size: 34,
                      color: Colors.white,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        '${unlocked.length} of $total unlocked',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    Text(
                      '${(progress * 100).round()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor: Colors.white.withValues(alpha: 0.25),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Small steps grow into a garden. Keep going!',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const SectionHeader(title: 'All achievements'),
              PrimaryButton(
                label: 'Check',
                expanded: false,
                icon: Icons.refresh_rounded,
                loading: controller.loading,
                onPressed: () =>
                    ref.read(achievementControllerProvider.notifier).evaluate(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            childAspectRatio: 0.86,
            children: Achievement.catalog.map((definition) {
              final achievement = byType[definition.type];
              return _AchievementCard(
                definition: definition,
                unlockedAt: achievement?.unlockedAt,
                onTap: achievement == null
                    ? null
                    : () => _showUnlocked(context, achievement),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  void _showUnlocked(BuildContext context, Achievement achievement) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: CircleAvatar(
          backgroundColor: Color(achievement.color).withValues(alpha: 0.14),
          child: Icon(achievement.iconData, color: Color(achievement.color)),
        ),
        title: Text(achievement.title),
        content: Text(
          '${achievement.description}\n\nUnlocked on '
          '${DateUtilsX.formatFullDate(achievement.unlockedAt)}',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Great!'),
          ),
        ],
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({
    required this.definition,
    required this.unlockedAt,
    required this.onTap,
  });

  final AchievementDefinition definition;
  final DateTime? unlockedAt;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final unlocked = unlockedAt != null;
    final color = unlocked
        ? Color(definition.colorValue)
        : Theme.of(context).colorScheme.outline;
    final theme = Theme.of(context);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: color.withValues(alpha: unlocked ? 0.14 : 0.06),
              shape: BoxShape.circle,
            ),
            child: Icon(
              definition.iconData,
              size: 30,
              color: unlocked
                  ? color
                  : theme.colorScheme.onSurface.withValues(alpha: 0.3),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            definition.title,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: unlocked
                  ? null
                  : theme.colorScheme.onSurface.withValues(alpha: 0.45),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            definition.description,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(
                alpha: unlocked ? 0.62 : 0.35,
              ),
            ),
          ),
          if (unlocked) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.check_circle_rounded, size: 13, color: color),
                const SizedBox(width: 4),
                Text(
                  DateUtilsX.formatShortDate(unlockedAt!),
                  style: theme.textTheme.labelSmall?.copyWith(color: color),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
