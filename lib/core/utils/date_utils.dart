import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateUtilsX {
  static final DateFormat _dateKeyFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _monthYearFormat = DateFormat('MMMM yyyy');
  static final DateFormat _fullDateFormat = DateFormat('EEEE, d MMMM y');
  static final DateFormat _shortDateFormat = DateFormat('d MMM');
  static final DateFormat _timeFormat = DateFormat('HH:mm');
  static final DateFormat _timeDisplayFormat = DateFormat('h:mm a');

  static String dateKey(DateTime date) => _dateKeyFormat.format(date);

  static DateTime dateFromKey(String key) => _dateKeyFormat.parse(key);

  static DateTime startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
  }

  static DateTime today() => startOfDay(DateTime.now());

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static bool isSameMonth(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month;
  }

  static bool isBeforeDay(DateTime a, DateTime b) {
    return startOfDay(a).isBefore(startOfDay(b));
  }

  static bool isAfterDay(DateTime a, DateTime b) {
    return startOfDay(a).isAfter(startOfDay(b));
  }

  static DateTime addDays(DateTime date, int days) {
    return startOfDay(date).add(Duration(days: days));
  }

  static DateTime startOfWeek(DateTime date, [int firstWeekday = 1]) {
    final start = startOfDay(date);
    final delta = (start.weekday - firstWeekday + 7) % 7;
    return start.subtract(Duration(days: delta));
  }

  static List<DateTime> lastNDays(int count, {DateTime? end}) {
    final last = startOfDay(end ?? DateTime.now());
    return List<DateTime>.generate(
      count,
      (index) => last.subtract(Duration(days: count - 1 - index)),
    );
  }

  static List<DateTime> daysInRange(DateTime start, DateTime end) {
    final first = startOfDay(start);
    final last = startOfDay(end);
    final days = last.difference(first).inDays;
    if (days < 0) return const <DateTime>[];
    return List<DateTime>.generate(days + 1, (index) => addDays(first, index));
  }

  static int daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  static String formatFullDate(DateTime date) => _fullDateFormat.format(date);

  static String formatShortDate(DateTime date) => _shortDateFormat.format(date);

  static String formatMonthYear(DateTime date) => _monthYearFormat.format(date);

  static String formatTime(DateTime date) => _timeFormat.format(date);

  static String formatDisplayTime(DateTime date) =>
      _timeDisplayFormat.format(date);

  static String formatTimeOfDay(TimeOfDay time) {
    final now = DateTime.now();
    return _timeDisplayFormat.format(
      DateTime(now.year, now.month, now.day, time.hour, time.minute),
    );
  }

  static TimeOfDay timeFromString(String value) {
    final parts = value.split(':');
    if (parts.length != 2) return const TimeOfDay(hour: 8, minute: 0);
    return TimeOfDay(
      hour: int.tryParse(parts.first) ?? 8,
      minute: int.tryParse(parts.last) ?? 0,
    );
  }

  static String timeToString(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  static List<int> normalizedWeekdays(Iterable<int> days) {
    final set = days.where((day) => day >= 1 && day <= 7).toSet();
    final sorted = set.toList()..sort();
    return sorted.isEmpty ? const <int>[1, 2, 3, 4, 5, 6, 7] : sorted;
  }
}
