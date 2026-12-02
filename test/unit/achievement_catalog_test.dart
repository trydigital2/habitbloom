import 'package:flutter_test/flutter_test.dart';
import 'package:hibitbloom/data/models/achievement.dart';
import 'package:hibitbloom/data/models/enums.dart';

void main() {
  test('catalog defines exactly one entry for every achievement type', () {
    final types = Achievement.catalog
        .map((definition) => definition.type)
        .toList();

    expect(types.toSet(), AchievementType.values.toSet());
    expect(types, hasLength(AchievementType.values.length));
  });

  test('catalog entries expose non-empty content and colors', () {
    for (final definition in Achievement.catalog) {
      expect(definition.title, isNotEmpty);
      expect(definition.description, isNotEmpty);
      expect(definition.icon, isNotEmpty);
      expect(definition.colorValue, isNot(0));
    }
  });

  test('definition lookup resolves every type to its own entry', () {
    for (final type in AchievementType.values) {
      expect(Achievement.definition(type).type, type);
    }
  });
}
