import 'package:flutter_test/flutter_test.dart';
import 'package:hibitbloom/data/models/habit_log.dart';
import 'package:hibitbloom/data/repositories/habit_log_repository.dart';
import 'package:hibitbloom/data/services/local_data_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('completion lookup ignores logs that are not completed', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final source = LocalDataSource();
    final repository = HabitLogRepository(source);
    final day = DateTime(2026, 11, 27);

    await source.setCompletion(
      HabitLog(
        id: 'user-1_habit-1_2026-11-27',
        habitId: 'habit-1',
        userId: 'user-1',
        completionDate: '2026-11-27',
        isCompleted: false,
        completedAt: DateTime(2026, 11, 27, 8),
      ),
    );

    expect(
      await repository.getCompletion(
        userId: 'user-1',
        habitId: 'habit-1',
        day: day,
      ),
      isNull,
    );

    await repository.complete(userId: 'user-1', habitId: 'habit-1', day: day);

    final completion = await repository.getCompletion(
      userId: 'user-1',
      habitId: 'habit-1',
      day: day,
    );
    expect(completion, isNotNull);
    expect(completion?.isCompleted, isTrue);

    await repository.undo(userId: 'user-1', habitId: 'habit-1', day: day);
    expect(
      await repository.getCompletion(
        userId: 'user-1',
        habitId: 'habit-1',
        day: day,
      ),
      isNull,
    );
  });
}
