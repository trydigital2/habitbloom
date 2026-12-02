import 'package:flutter_test/flutter_test.dart';
import 'package:hibitbloom/core/utils/app_result.dart';

void main() {
  test('success exposes data and hides the error', () {
    const AppResult<int> result = AppResult<int>.success(21);

    expect(result.isSuccess, isTrue);
    expect(result.isFailure, isFalse);
    expect(result.dataOrNull, 21);
    expect(result.errorOrNull, isNull);
  });

  test('failure exposes the message and hides the data', () {
    const AppResult<int> result = AppResult<int>.failure('boom');

    expect(result.isSuccess, isFalse);
    expect(result.isFailure, isTrue);
    expect(result.dataOrNull, isNull);
    expect(result.errorOrNull, 'boom');
  });

  test('fold runs the matching branch only', () {
    const success = AppResult<int>.success(2);
    const failure = AppResult<int>.failure('nope');

    expect(
      success.fold(onSuccess: (data) => data * 2, onFailure: (_) => -1),
      4,
    );
    expect(
      failure.fold(
        onSuccess: (data) => data * 2,
        onFailure: (message) => message,
      ),
      'nope',
    );
  });

  test('map transforms data but preserves failures', () {
    final mapped = const AppResult<int>.success(3).map((data) => 'value=$data');
    final preserved = const AppResult<int>.failure(
      'missing',
    ).map((data) => 'value=$data');

    expect(mapped.dataOrNull, 'value=3');
    expect(preserved.errorOrNull, 'missing');
  });

  test('onFailure invokes the callback only for failures', () {
    String? captured;
    const success = AppResult<int>.success(1);
    const failure = AppResult<int>.failure('bad');

    expect(success.onFailure((message) => captured = message), same(success));
    expect(captured, isNull);

    failure.onFailure((message) => captured = message);
    expect(captured, 'bad');
  });
}
