import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zhafir/features/family/data/family_api.dart';
import 'package:zhafir/features/family/domain/family_repository.dart';
import 'package:zhafir/features/quiz/domain/quiz_attempt.dart';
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
    expect(map.levels.first.coins, 10);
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
    final key = (child: childId, grade: 3, path: 'b-bhs', level: 'b-bhs-1');
    Future<void> quiz(
      String id,
      List<int> times,
      int xp, {
      bool correctLast = true,
      int extraRounds = 0,
    }) async {
      final bank = package.quiz;
      var attempt = QuizAttempt.fromDraw(bank, [
        for (final q in bank.questions) (question: q, choices: q.options),
      ]);
      for (final (i, q) in bank.questions.indexed) {
        attempt = attempt.submit(
          i == 2 && !correctLast ? ['roda'] : q.answers,
          usedHint: false,
          onTime: times[i] < 90000,
          elapsedMs: times[i],
        );
      }
      if (!correctLast) {
        for (var i = 0; i < extraRounds; i++) {
          attempt = attempt.retry().submit(
            ['roda'],
            usedHint: false,
            onTime: false,
            elapsedMs: 90000,
          );
        }
        attempt = attempt.retry().submit(
          ['Ban'],
          usedHint: false,
          onTime: false,
          elapsedMs: 90000,
        );
      }
      final entry = (
        key: key,
        path: map,
        level: 1,
        attemptNumber: 1,
        completedDay: id == 'late' ? 20000 : 20001,
        pendingId: id,
        receiptId: null,
        localOnly: false,
        result: attempt.finish(35),
      );
      final receipt = await api.submitQuiz(token, entry);
      expect(receipt.earnedXp, xp);
      expect(await api.submitQuiz(token, entry), receipt);
      expect(attempt.answers, hasLength(correctLast ? 3 : 4 + extraRounds));
    }

    await quiz('late', [90000, 91000, 92000], 0);
    expect((await api.family(second.token)).scores, {key: (xp: 0, stars: 1)});
    final earned = await api.rewards(second.token, childId);
    expect(earned.balance, 10);
    expect(earned.days, {20000});
    final bought = await api.rewards(
      token,
      childId,
      purchase: (item: 'bow', price: 10),
    );
    expect(bought.balance, 0);
    expect(bought.owned, {'bow'});
    final next = await api.download(token, childId, map, 2);
    expect(next.path.levels[1].lesson, isNotNull);
    await quiz('correct', [1000, 1200, 90000], 23, correctLast: false);
    await expectLater(
      quiz('correct', [1000, 1200, 1234], 0),
      throwsA(FamilyError.conflict),
    );
    expect((await api.family(second.token)).scores, {key: (xp: 23, stars: 1)});
    await quiz(
      'long',
      [1000, 1200, 90000],
      0,
      correctLast: false,
      extraRounds: 100,
    );
    await quiz('improved', [1000, 1200, 1234], 12);
    await quiz('again', [1000, 1200, 1234], 0);
    await api.edit(token, childId, pin, name: 'Dewi', grade: 4);
    final restored = await api.rewards(second.token, childId);
    expect(restored.days, {20000, 20001});
    expect(restored.owned, {'bow'});
    expect(restored.balance, 0);
    expect((await api.rewards(second.token, sibling)).owned, isEmpty);
    final history = await api.history(second.token, childId);
    expect(history.map((row) => row.attemptId), [
      'again',
      'improved',
      'long',
      'correct',
      'late',
    ]);
    expect(history.map((row) => row.earnedXp), [0, 12, 0, 23, 0]);
    expect(
      history.every((row) => row.key == key && row.revision == map.revision),
      isTrue,
    );
    expect(await api.history(second.token, sibling), isEmpty);
    expect((await api.family(second.token)).scores, {key: (xp: 35, stars: 3)});
    await expectLater(
      quiz('new-grade', [1000, 1200, 1234], 0),
      throwsA(FamilyError.gradeChanged),
    );
    await api.edit(second.token, childId, pin, grade: 1);
    await expectLater(
      quiz('other-map', [1000, 1200, 1234], 0),
      throwsA(FamilyError.gradeChanged),
    );
    await api.edit(second.token, childId, pin, grade: 4);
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
