import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zhafir/features/family/data/family_database.dart';

void main() {
  test('Drift keeps family saves and zero-XP completions isolated across launches and deletion', () async {
    final dir = await Directory.systemTemp.createTemp('account-test');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/test.sqlite');
    final original = FamilyDatabase(file);
    const child = (child: 'same', grade: 3, path: 'b-bhs', level: 'b-bhs-1');
    await original.save('one', {'name': 'Rani'}, {child: (xp: 0, stars: 1)});
    await original.save('two', {'name': 'Rani'}, {child: (xp: 35, stars: 3)});
    await original.close();
    final reopened = FamilyDatabase(file);
    addTearDown(reopened.close);
    expect((await reopened.read('one'))?.scores[child]?.xp, 0);
    expect((await reopened.read('two'))?.scores[child]?.xp, 35);
    await reopened.save('one', {'name': 'Cika'}, {});
    final first = await reopened.read('one');
    expect(first?.data, {'name': 'Cika'});
    expect(first?.scores, isEmpty);
    await reopened.erase('one');
    expect(await reopened.read('one'), isNull);
    expect((await reopened.read('two'))?.scores[child]?.xp, 35);
  });
}
