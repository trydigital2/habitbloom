import 'package:flutter_test/flutter_test.dart';
import 'package:hibitbloom/data/models/app_user.dart';
import 'package:hibitbloom/data/models/habit.dart';
import 'package:hibitbloom/data/models/habit_log.dart';
import 'package:hibitbloom/data/services/local_data_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('local data source persists and isolates user data', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final source = LocalDataSource();

    final otherHabit = Habit.create(userId: 'user-2', title: 'Read');
    await source.addHabit(otherHabit);

    final habit = Habit.create(userId: 'user-1', title: 'Walk');
    final habitId = await source.addHabit(habit);
    expect(habitId, isNotEmpty);

    final habits = await source.getHabits('user-1');
    expect(habits, hasLength(1));
    expect(habits.single.id, habitId);
    expect(habits.single.title, 'Walk');
    expect(await source.getHabits('user-2'), hasLength(1));

    final log = HabitLog.completed(
      userId: 'user-1',
      habitId: habitId,
      dateKey: '2026-11-27',
    );
    await source.setCompletion(log);
    final logs = await source.getLogs('user-1');
    expect(logs, hasLength(1));
    expect(logs.single.completionDate, '2026-11-27');

    await source.removeCompletion(log.id);
    expect(await source.getLogs('user-1'), isEmpty);

    final user = AppUser(
      id: 'user-1',
      name: 'Ada Lovelace',
      email: 'ada@example.com',
      createdAt: DateTime(2026),
    );
    await source.upsertUser(user);
    expect((await source.getUser('user-1'))?.name, 'Ada Lovelace');

    await source.deleteAllUserData('user-1');
    expect(await source.getHabits('user-1'), isEmpty);
    expect(await source.getUser('user-1'), isNull);
    expect(await source.getHabits('user-2'), hasLength(1));
  });

  test('generated habit ids are unique', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final source = LocalDataSource();
    final ids = <String>[];
    for (var index = 0; index < 50; index++) {
      ids.add(
        await source.addHabit(
          Habit.create(userId: 'user-1', title: 'Walk $index'),
        ),
      );
    }

    expect(ids.toSet(), hasLength(ids.length));
  });
}
