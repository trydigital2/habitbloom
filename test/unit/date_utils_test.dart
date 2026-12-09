import 'package:flutter/material.dart';
import 'package:hibitbloom/core/constants/habit_catalog.dart';
import 'package:hibitbloom/core/utils/date_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('date keys round-trip and day boundaries are normalized', () {
    final date = DateTime(2026, 11, 27, 16, 42, 18);

    expect(DateUtilsX.dateKey(date), '2026-11-27');
    expect(DateUtilsX.dateFromKey('2026-11-27'), DateTime(2026, 11, 27));
    expect(DateUtilsX.startOfDay(date), DateTime(2026, 11, 27));
    expect(DateUtilsX.endOfDay(date), DateTime(2026, 11, 27, 23, 59, 59, 999));
  });

  test('day comparisons ignore time-of-day', () {
    final morning = DateTime(2026, 11, 27, 8);
    final evening = DateTime(2026, 11, 27, 21);
    final later = DateTime(2026, 11, 28);

    expect(DateUtilsX.isSameDay(morning, evening), isTrue);
    expect(DateUtilsX.isSameMonth(morning, later), isTrue);
    expect(DateUtilsX.isBeforeDay(morning, later), isTrue);
    expect(DateUtilsX.isAfterDay(later, evening), isTrue);
    expect(DateUtilsX.isBeforeDay(morning, evening), isFalse);
  });

  test('addDays crosses month and year boundaries', () {
    expect(DateUtilsX.addDays(DateTime(2026, 12, 31), 1), DateTime(2027, 1, 1));
    expect(DateUtilsX.addDays(DateTime(2026, 3, 1), -1), DateTime(2026, 2, 28));
  });

  test('startOfWeek respects the configured first weekday', () {
    final wednesday = DateTime(2026, 11, 25);

    expect(DateUtilsX.startOfWeek(wednesday), DateTime(2026, 11, 23));
    expect(
      DateUtilsX.startOfWeek(wednesday, DateTime.sunday),
      DateTime(2026, 11, 22),
    );
  });

  test('lastNDays and daysInRange are inclusive and ordered', () {
    final end = DateTime(2026, 11, 27);

    expect(DateUtilsX.lastNDays(3, end: end), <DateTime>[
      DateTime(2026, 11, 25),
      DateTime(2026, 11, 26),
      DateTime(2026, 11, 27),
    ]);
    expect(DateUtilsX.daysInRange(end, DateTime(2026, 11, 25)), isEmpty);
    expect(DateUtilsX.daysInRange(DateTime(2026, 11, 25), end), hasLength(3));
  });

  test(
    'weekday normalization filters invalid values and supplies defaults',
    () {
      expect(DateUtilsX.normalizedWeekdays(<int>[7, 3, 3, 0, 9]), <int>[3, 7]);
      expect(
        DateUtilsX.normalizedWeekdays(const <int>[]),
        HabitCatalog.allWeekdays,
      );
    },
  );

  test('reminder time strings round-trip', () {
    expect(
      DateUtilsX.timeToString(const TimeOfDay(hour: 9, minute: 5)),
      '09:05',
    );
    expect(DateUtilsX.timeFromString('22:30').hour, 22);
    expect(DateUtilsX.timeFromString('22:30').minute, 30);
    expect(DateUtilsX.timeFromString('bad').hour, 8);
  });

  test('month length accounts for leap years', () {
    expect(DateUtilsX.daysInMonth(2024, DateTime.february), 29);
    expect(DateUtilsX.daysInMonth(2026, DateTime.february), 28);
  });

  test('reminder time parsing clamps out-of-range values', () {
    final clamped = DateUtilsX.timeFromString('99:99');

    expect(clamped.hour, 23);
    expect(clamped.minute, 59);
    expect(DateUtilsX.timeFromString('bad:30').hour, 8);
    expect(DateUtilsX.timeFromString('12:bad').minute, 0);
  });

  test('daysBetween counts calendar days in both directions', () {
    final start = DateTime(2026, 11, 25, 23, 30);
    final end = DateTime(2026, 11, 28, 1, 15);

    expect(DateUtilsX.daysBetween(start, end), 3);
    expect(DateUtilsX.daysBetween(end, start), -3);
    expect(DateUtilsX.daysBetween(start, start), 0);
  });

  test('isToday and isWeekend inspect the reference date', () {
    final now = DateTime.now();

    expect(DateUtilsX.isToday(now), isTrue);
    expect(DateUtilsX.isToday(DateTime(2000)), isFalse);
    expect(DateUtilsX.isWeekend(DateTime(2026, 11, 28)), isTrue);
    expect(DateUtilsX.isWeekend(DateTime(2026, 11, 27)), isFalse);
  });

  test('tryDateFromKey returns null for malformed keys', () {
    expect(DateUtilsX.tryDateFromKey('2026-11-27'), DateTime(2026, 11, 27));
    expect(DateUtilsX.tryDateFromKey('not-a-date'), isNull);
    expect(DateUtilsX.tryDateFromKey(''), isNull);
  });
}
