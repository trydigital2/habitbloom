import 'package:flutter_test/flutter_test.dart';
import 'package:hibitbloom/core/utils/name_utils.dart';
import 'package:hibitbloom/data/models/app_user.dart';

void main() {
  test('initials handle empty, single, and multi-part names', () {
    expect(NameX.initials(''), 'HB');
    expect(NameX.initials('   '), 'HB');
    expect(NameX.initials('A'), 'A');
    expect(NameX.initials('Ada'), 'AD');
    expect(NameX.initials('Ada Lovelace'), 'AL');
    expect(NameX.initials('  Ada   Lovelace  '), 'AL');
    expect(NameX.initials('Ada B Lovelace'), 'AL');
  });

  test('AppUser exposes the same initials', () {
    final user = AppUser(
      id: 'user-1',
      name: 'Ada Lovelace',
      email: 'ada@example.com',
      createdAt: DateTime(2026),
    );

    expect(user.initials, 'AL');
  });
}
