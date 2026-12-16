import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zhafir/features/family/data/family_api.dart';
import 'package:zhafir/features/family/domain/family_repository.dart';
import 'package:zhafir/shared/models/child_profile.dart';

void main() {
  test('Dio restores two sessions, timed results and parent actions against the local Worker', () async {
    final origin =
        Platform.environment['ZHAFIR_TEST_SERVER'] ?? 'http://127.0.0.1:8787';
    if (Uri.parse(origin).host != '127.0.0.1') {
      throw ArgumentError('This test requires a loopback Worker');
    }
    final api = FamilyApi(origin);
    addTearDown(api.close);
    final mail = File(Platform.environment['ZHAFIR_TEST_LOG']!);
    final email =
        'parent-${DateTime.now().microsecondsSinceEpoch}@example.test';
    Future<String> code(String kind, Future<void> Function() send) async {
      final old = (await mail.readAsString()).length;
      await send();
      for (var i = 0; i < 60; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        final match = RegExp('${RegExp.escape(email)} $kind ([0-9]{6})')
            .firstMatch((await mail.readAsString()).substring(old));
        if (match != null) return match[1]!;
      }
      throw StateError('Local code did not arrive.');
    }

    Future<FamilySession> login() async =>
        api.signIn(email, await code('sign-in', () => api.requestCode(email)));
    final first = await login();
    final token = first.token;
    final second = await login();
    expect(second.parentId, first.parentId);
    expect((await api.family(token)).children, isEmpty);
    const pin = '005621';
    await api.setPin(token, pin);
    await api.verifyPin(token, pin);
    await expectLater(
      api.verifyPin(token, '999999'),
      throwsA(FamilyError.forbidden),
    );
    final childId = await api.add(
      token,
      ChildProfile('Tari', Avatar.bird, 3, Companion.rubi),
      pin,
    );
    final sibling = await api.add(
      token,
      ChildProfile('Tari', Avatar.earth, 1, Companion.luna),
      pin,
    );
    final maps = await api.paths(3);
    final map = maps.singleWhere((path) => path.id == 'b-bhs');
    expect(map.revision, 1);
    expect(map.levels.first.lesson, isNull);
    final package = await api.download(token, childId, map, 1);
    expect(package.path.levels.first.lesson!.practice, isNotEmpty);
    expect(package.quiz.questions.first.id, 'bike');
    await expectLater(
      api.download(token, childId, map, 2),
      throwsA(FamilyError.locked),
    );
    await expectLater(
      api.download(token, sibling, map, 1),
      throwsA(FamilyError.missing),
    );
    final dio = Dio(
      BaseOptions(
        baseUrl: api.origin,
        followRedirects: false,
        headers: {'Authorization': 'Bearer $token', 'X-Child-Id': childId},
      ),
    );
    addTearDown(() => dio.close(force: true));
    Future<void> quiz(String attempt, List<int> times, int xp) async {
      final response = await dio.post(
        '/quiz/submissions',
        data: {
          'attemptId': attempt,
          'pathId': 'b-bhs',
          'levelId': 'b-bhs-1',
          'expectedGrade': 3,
          'revision': 1,
          'answers': [
            {
              'questionId': 'bike',
              'input': ['Sepeda'],
              'elapsedMs': times[0],
            },
            {
              'questionId': 'care',
              'input': ['Memeriksa rem', 'Memompa ban'],
              'elapsedMs': times[1],
            },
            {
              'questionId': 'part',
              'input': ['Ban'],
              'elapsedMs': times[2],
            },
          ],
        },
      );
      expect(response.data['earnedXp'], xp);
    }

    final key = (child: childId, grade: 3, path: 'b-bhs', level: 'b-bhs-1');
    await quiz('late', [90000, 91000, 92000], 0);
    expect((await api.family(second.token)).scores, {key: (xp: 0, stars: 1)});
    final next = await api.download(token, childId, map, 2);
    expect(next.path.levels[1].lesson, isNotNull);
    await quiz('correct', [1000, 1200, 90000], 23);
    expect((await api.family(second.token)).scores, {key: (xp: 23, stars: 1)});
    await quiz('improved', [1000, 1200, 1234], 12);
    await quiz('again', [1000, 1200, 1234], 0);
    await api.edit(token, childId, pin, name: 'Dewi', grade: 4);
    expect((await api.family(second.token)).scores, {key: (xp: 35, stars: 3)});
    final kids = (await api.family(second.token)).children;
    expect(kids.map((c) => c.name), ['Dewi', 'Tari']);
    expect(kids.map((c) => c.grade), [4, 1]);
    expect(kids.map((c) => c.id), [childId, sibling]);
    Future<String> fresh() =>
        code('email-verification', () => api.confirmationCode(token));
    await api.setPin(token, '051273', code: await fresh());
    await api.verifyPin(token, '051273');
    await api.withdraw(token, sibling, await fresh());
    expect((await api.family(token)).children.single.id, childId);
    await api.signOut(second.token);
    await expectLater(api.session(second.token), throwsA(FamilyError.expired));
    await api.deleteAccount(token, await fresh());
    await expectLater(api.session(token), throwsA(FamilyError.expired));
  });
}
