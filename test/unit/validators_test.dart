import 'package:hibitbloom/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('validates required text and names', () {
    expect(Validators.required(''), isNotNull);
    expect(Validators.required('  '), isNotNull);
    expect(Validators.required('value'), isNull);
    expect(Validators.name('A'), isNotNull);
    expect(Validators.name('Ada Lovelace'), isNull);
  });

  test('validates email and password strength', () {
    expect(Validators.email('not-an-email'), isNotNull);
    expect(Validators.email('ada@example.com'), isNull);
    expect(Validators.email('ada@example.technology'), isNull);
    expect(Validators.email('ada@localhost'), isNotNull);
    expect(Validators.password('short'), isNotNull);
    expect(Validators.password('StrongPass1'), isNull);
    expect(Validators.confirmPassword('StrongPass1', 'StrongPass1'), isNull);
    expect(Validators.confirmPassword('weak', 'StrongPass1'), isNotNull);
  });

  test('validates habit title and description limits', () {
    expect(Validators.habitTitle(''), isNotNull);
    expect(Validators.habitTitle('Drink water'), isNull);
    expect(Validators.habitDescription('x' * 301), isNotNull);
    expect(Validators.habitDescription('A short note'), isNull);
  });

  test('validates habit goal and generic length limits', () {
    expect(Validators.habitGoal('x' * 121), isNotNull);
    expect(Validators.habitGoal('Run 5k without stopping'), isNull);
    expect(Validators.maxLength('abcdef', 5, 'Field'), isNotNull);
    expect(Validators.maxLength('abc', 5, 'Field'), isNull);
    expect(Validators.maxLength(null, 5, 'Field'), isNull);
  });
}
