import 'package:flutter_test/flutter_test.dart';
import 'package:hibitbloom/data/services/local_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('local storage ignores corrupt and non-object entries', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'bad.map': '{not json',
      'list.map': '[1, 2, 3]',
      'good.map': '{"name":"HabitBloom"}',
      'mixed.list': <String>[
        '{"id":"a"}',
        '{oops',
        '42',
        '["nested"]',
        '{"id":"b"}',
      ],
    });
    final store = LocalStorageService.instance;

    expect(await store.readMap('missing.map'), isEmpty);
    expect(await store.readMap('bad.map'), isEmpty);
    expect(await store.readMap('list.map'), isEmpty);
    expect(await store.readMap('good.map'), <String, dynamic>{
      'name': 'HabitBloom',
    });

    expect(await store.readList('mixed.list'), <Map<String, dynamic>>[
      <String, dynamic>{'id': 'a'},
      <String, dynamic>{'id': 'b'},
    ]);
    expect(await store.readList('missing.list'), isEmpty);
  });
}
