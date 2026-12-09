import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../core/constants/app_strings.dart';
import '../../core/constants/habit_catalog.dart';
import '../../core/utils/date_utils.dart';
import '../models/enums.dart';
import '../models/habit.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const String _channelId = 'habitbloom_reminders';
  static const String _channelName = 'Habit reminders';
  static const String _channelDescription = 'Gentle reminders for your habits';

  Future<void> initialize() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      ),
    );
    await _plugin.initialize(settings: settings);
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    _initialized = true;
  }

  Future<void> syncReminders(
    List<Habit> habits, {
    required bool enabled,
  }) async {
    await initialize();
    for (final habit in habits) {
      if (enabled &&
          habit.isActive &&
          habit.reminderEnabled &&
          habit.reminderTime != null) {
        await scheduleHabitReminder(habit);
      } else {
        await cancelHabitReminder(habit.id);
      }
    }
  }

  Future<void> scheduleHabitReminder(Habit habit) async {
    await initialize();
    await cancelHabitReminder(habit.id);
    if (!habit.isActive ||
        !habit.reminderEnabled ||
        habit.reminderTime == null) {
      return;
    }
    final time = DateUtilsX.timeFromString(habit.reminderTime!);
    final days = habit.frequency == HabitFrequency.daily
        ? HabitCatalog.allWeekdays
        : habit.selectedDays;

    for (final weekday in days) {
      final scheduled = _nextOccurrence(weekday, time);
      await _plugin.zonedSchedule(
        id: _notificationId(habit.id, weekday),
        title: 'Time for ${habit.title}',
        body: AppStrings.motivationalQuotes.first,
        scheduledDate: tz.TZDateTime.from(scheduled, tz.UTC),
        notificationDetails: _details(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  Future<void> cancelHabitReminder(String habitId) async {
    await initialize();
    for (final weekday in HabitCatalog.allWeekdays) {
      await _plugin.cancel(id: _notificationId(habitId, weekday));
    }
  }

  Future<void> cancelAll() async {
    await initialize();
    await _plugin.cancelAll();
  }

  Future<void> showInstantNotification({
    required String title,
    required String body,
  }) async {
    await initialize();
    await _plugin.show(
      id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title: title,
      body: body,
      notificationDetails: _details(),
    );
  }

  Future<List<PendingNotificationRequest>> pendingNotifications() {
    return _plugin.pendingNotificationRequests();
  }

  NotificationDetails _details() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(),
    );
  }

  DateTime _nextOccurrence(int weekday, TimeOfDay time) {
    final now = DateTime.now();
    var delta = (weekday - now.weekday + 7) % 7;
    var date = DateTime(
      now.year,
      now.month,
      now.day + delta,
      time.hour,
      time.minute,
    );
    if (date.isBefore(now)) {
      delta += 7;
      date = DateTime(
        now.year,
        now.month,
        now.day + delta,
        time.hour,
        time.minute,
      );
    }
    return date;
  }

  int _notificationId(String habitId, int weekday) {
    final hash = habitId.codeUnits.fold<int>(
      0,
      (value, code) => (value * 31 + code) & 0x7fffffff,
    );
    return (hash + weekday * 1009) % 1000000000;
  }
}
