import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/habit_catalog.dart';
import '../../../core/config/app_config.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/habit.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/habits_provider.dart';
import '../../../shared/widgets/app_error.dart';
import '../../../shared/widgets/app_loading.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/habit_icon_badge.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/section_header.dart';

class HabitFormScreen extends ConsumerWidget {
  const HabitFormScreen({super.key, this.habitId});

  final String? habitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsProvider);
    final user = ref.watch(currentUserProvider);
    final id = habitId;
    final isEdit = id != null && id.isNotEmpty;
    final editing = isEdit ? ref.watch(habitByIdProvider(id)) : null;

    if (habitsAsync.isLoading ||
        (isEdit && editing == null && habitsAsync.isLoading)) {
      return const Scaffold(body: AppLoading(message: 'Loading habit...'));
    }
    if (habitsAsync.hasError) {
      return Scaffold(
        body: AppError(
          message: habitsAsync.error?.toString() ?? AppStrings.somethingWrong,
          onRetry: () => ref.invalidate(habitsProvider),
        ),
      );
    }
    if (isEdit && editing == null) {
      return Scaffold(
        body: AppError(
          message: 'This habit no longer exists.',
          onRetry: () => context.go('/habits'),
        ),
      );
    }
    if (user == null) {
      return const Scaffold(body: AppLoading(message: 'Signing in...'));
    }

    return _HabitForm(
      key: ValueKey<String>(editing?.id ?? 'new'),
      habit: editing,
      userId: user.id,
    );
  }
}

class _HabitForm extends ConsumerStatefulWidget {
  const _HabitForm({super.key, required this.habit, required this.userId});

  final Habit? habit;
  final String userId;

  @override
  ConsumerState<_HabitForm> createState() => _HabitFormState();
}

class _HabitFormState extends ConsumerState<_HabitForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _goal;
  late HabitFrequency _frequency;
  late List<int> _days;
  late String _category;
  late String _icon;
  late int _color;
  late bool _reminderEnabled;
  late TimeOfDay _reminderTime;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _title = TextEditingController(text: habit?.title ?? '');
    _description = TextEditingController(text: habit?.description ?? '');
    _goal = TextEditingController(text: habit?.goal ?? '');
    _frequency = habit?.frequency ?? HabitFrequency.daily;
    _days = List<int>.from(habit?.selectedDays ?? HabitCatalog.allWeekdays);
    _category = habit?.category ?? HabitCatalog.defaultCategory;
    _icon = habit?.icon ?? HabitCatalog.defaultIcon;
    _color = habit?.colorValue ?? 0;
    _reminderEnabled = habit?.reminderEnabled ?? false;
    _reminderTime =
        _parseTime(habit?.reminderTime) ?? const TimeOfDay(hour: 9, minute: 0);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _goal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(habitControllerProvider);
    final isEdit = widget.habit != null;

    ref.listen(habitControllerProvider, (previous, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.error!)));
      } else if (next.message != null && mounted) {
        context.go('/habits');
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit habit' : AppStrings.addHabit),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/habits'),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding,
            AppSpacing.md,
            AppSpacing.pagePadding,
            120,
          ),
          children: <Widget>[
            Center(
              child: HabitIconBadge(
                habit: Habit.create(
                  userId: widget.userId,
                  title: 'Preview',
                  icon: _icon,
                  colorValue: _color,
                ),
                size: 72,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            SectionHeader(
              title: 'The basics',
              subtitle: 'What do you want to do?',
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _title,
              label: AppStrings.habitName,
              hint: 'e.g. Drink 8 glasses of water',
              prefixIcon: Icons.edit_rounded,
              validator: Validators.habitTitle,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _description,
              label: AppStrings.habitDescription,
              hint: 'Why does this habit matter to you?',
              prefixIcon: Icons.notes_rounded,
              maxLines: 3,
              maxLength: AppConfig.maxDescriptionLength,
              validator: Validators.habitDescription,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _goal,
              label: 'Goal (optional)',
              hint: 'e.g. 30 minutes or 2 liters',
              prefixIcon: Icons.track_changes_rounded,
              maxLength: AppConfig.maxGoalLength,
              validator: Validators.habitGoal,
            ),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: 'Category',
              subtitle: 'Group similar habits together',
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: HabitCatalog.categories.map((category) {
                final selected = category.key == _category;
                return ChoiceChip(
                  label: Text(category.label),
                  avatar: Icon(
                    category.icon,
                    size: 16,
                    color: selected ? null : category.color,
                  ),
                  selected: selected,
                  onSelected: (_) => setState(() => _category = category.key),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: 'Schedule',
              subtitle: 'How often should you do it?',
            ),
            const SizedBox(height: AppSpacing.md),
            SegmentedButton<HabitFrequency>(
              segments: HabitFrequency.values
                  .map(
                    (frequency) => ButtonSegment<HabitFrequency>(
                      value: frequency,
                      label: Text(frequency.label),
                    ),
                  )
                  .toList(),
              selected: <HabitFrequency>{_frequency},
              onSelectionChanged: (selection) =>
                  setState(() => _frequency = selection.first),
            ),
            if (_frequency != HabitFrequency.daily) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Choose days',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: HabitCatalog.allWeekdays.map((day) {
                  final selected = _days.contains(day);
                  return FilterChip(
                    label: Text(HabitCatalog.weekdayLabel(day)),
                    selected: selected,
                    onSelected: (_) => setState(() {
                      if (selected) {
                        _days.remove(day);
                      } else {
                        _days.add(day);
                      }
                      final unique = _days.toSet().toList()..sort();
                      _days = unique;
                    }),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: 'Appearance',
              subtitle: 'Pick an icon and color',
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 58,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: HabitCatalog.icons.map((option) {
                  final selected = option.key == _icon;
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: ChoiceChip(
                      label: Text(option.label),
                      avatar: Icon(option.icon, size: 17),
                      selected: selected,
                      onSelected: (_) => setState(() => _icon = option.key),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              children:
                  <int>[
                    0,
                    0xFF4CAF78,
                    0xFF7C9EE8,
                    0xFF9B8CE8,
                    0xFFE78C8C,
                    0xFFF2C879,
                    0xFFE68E5B,
                  ].map((value) {
                    final color = Color(
                      value == 0
                          ? Theme.of(context).colorScheme.primary.toARGB32()
                          : value,
                    );
                    final selected = value == _color;
                    return GestureDetector(
                      onTap: () => setState(() => _color = value),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: selected
                              ? Border.all(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                  width: 3,
                                )
                              : null,
                        ),
                        child: selected
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
            ),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: 'Reminder',
              subtitle: 'A gentle nudge at the right time',
            ),
            SwitchListTile(
              value: _reminderEnabled,
              onChanged: (value) => setState(() => _reminderEnabled = value),
              title: const Text('Enable reminder'),
              secondary: const Icon(Icons.alarm_rounded),
            ),
            if (_reminderEnabled)
              ListTile(
                leading: const Icon(Icons.access_time_rounded),
                title: Text('Remind me at ${_reminderTime.format(context)}'),
                trailing: const Icon(Icons.edit_rounded),
                onTap: _pickTime,
              ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: isEdit ? 'Save changes' : AppStrings.addHabit,
              loading: controller.loading,
              onPressed: _submit,
              icon: isEdit ? Icons.save_rounded : Icons.add_rounded,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) setState(() => _reminderTime = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_frequency != HabitFrequency.daily && _days.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Select at least one day')));
      return;
    }
    final reminder = _reminderEnabled
        ? '${_reminderTime.hour.toString().padLeft(2, '0')}:${_reminderTime.minute.toString().padLeft(2, '0')}'
        : null;
    final existing = widget.habit;
    final habit = existing != null
        ? existing.copyWith(
            title: _title.text,
            description: _description.text,
            goal: _goal.text,
            category: _category,
            frequency: _frequency,
            selectedDays: _days,
            reminderTime: reminder,
            reminderTimeCleared: reminder == null,
            reminderEnabled: _reminderEnabled,
            icon: _icon,
            colorValue: _color,
          )
        : Habit.create(
            userId: widget.userId,
            title: _title.text,
            description: _description.text,
            goal: _goal.text,
            category: _category,
            frequency: _frequency,
            selectedDays: _days,
            reminderTime: reminder,
            reminderEnabled: _reminderEnabled,
            icon: _icon,
            colorValue: _color,
          );
    final saved = existing == null
        ? await ref.read(habitControllerProvider.notifier).createHabit(habit)
        : await ref.read(habitControllerProvider.notifier).updateHabit(habit);
    if (saved && mounted) context.go('/habits');
  }

  TimeOfDay? _parseTime(String? value) {
    if (value == null) return null;
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }
}
