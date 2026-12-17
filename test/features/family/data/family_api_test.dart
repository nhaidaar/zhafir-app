import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zhafir/features/downloads/data/curriculum_codec.dart';
import 'package:zhafir/features/family/data/family_api.dart';
import 'package:zhafir/features/family/domain/family_repository.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/features/quiz/domain/quiz_attempt.dart';
import 'package:zhafir/shared/models/child_profile.dart';

void main() {
  test(
    'history reads private summaries and rejects duplicate or invalid scores',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final row = {
        'attemptId': 'one',
        'pathId': 'math',
        'levelId': 'level',
        'revision': 5,
        'grade': 3,
        'level': 1,
        'subject': 'Matematika',
        'title': 'Kebun jeruk',
        'firstCorrect': 2,
        'total': 3,
        'stars': 1,
        'earnedXp': 23,
      };
      var attempts = [row];
      server.listen((req) async {
        expect(req.uri.path, '/family/children/kid/history');
        expect(req.headers.value('authorization'), 'Bearer session');
        req.response.headers.contentType = ContentType.json;
        req.response.write(jsonEncode({'attempts': attempts}));
        await req.response.close();
      });
      final api = FamilyApi('http://127.0.0.1:${server.port}');
      addTearDown(api.close);
      final result = (await api.history('session', 'kid')).single;
      expect(result.key, (
        child: 'kid',
        grade: 3,
        path: 'math',
        level: 'level',
      ));
      expect(result.firstCorrect, 2);
      expect(result.total, 3);
      attempts = [row, row];
      await expectLater(
        api.history('session', 'kid'),
        throwsA(FamilyError.invalidData),
      );
      attempts = [
        {...row, 'firstCorrect': 4},
      ];
      await expectLater(
        api.history('session', 'kid'),
        throwsA(FamilyError.invalidData),
      );
    },
  );

  test('an oversized attempt stays intact and only an explicit rejection permits local review', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    var requests = 0;
    server.listen((request) async {
      await request.drain<void>();
      request.response.statusCode = ++requests == 1 ? 422 : 200;
      request.response.headers.contentType = ContentType.json;
      request.response.write('{}');
      await request.response.close();
    });
    final api = FamilyApi('http://127.0.0.1:${server.port}');
    addTearDown(api.close);
    final path = readPath({
      'grade': 3,
      'revision': 1,
      'pathId': 'math',
      'subject': {'name': 'Matematika', 'art': 'sempoa'},
      'levels': [
        {
          'id': 'one',
          'position': 1,
          'title': 'Soal',
          'art': 'kebun-jeruk',
          'xp': 10,
        },
      ],
    }, 3);
    final quiz = Quiz(
      count: 100,
      questions: [
        for (var i = 0; i < 100; i++)
          Question(
            id: 'q$i',
            type: ActivityType.trueFalse,
            prompt: 'Soal $i',
            explanation: '',
            hint: '',
            answers: const ['Benar'],
            options: const ['Benar', 'Salah'],
          ),
      ],
    );
    Future<void> send(QuizAttempt attempt) async {
      await api.submitQuiz('token', (
        key: (child: 'kid', grade: 3, path: 'math', level: 'one'),
        path: path,
        level: 1,
        attemptNumber: 1,
        completedDay: null,
        pendingId: 'retry',
        receiptId: null,
        localOnly: false,
        result: attempt.finish(10),
      ));
    }

    var start = QuizAttempt.start(quiz);
    QuizAttempt answer(QuizAttempt attempt, String value) =>
        attempt.submit([value], usedHint: false, onTime: true);
    for (var i = 0; i < 99; i++) {
      start = answer(start, 'Benar');
    }
    final long = answer(answer(start, 'Salah').retry(), 'Benar');
    await expectLater(send(long), throwsA(FamilyError.tooManyAnswers));
    expect(requests, 0);
    expect(long.answers.length, 101);
    final exact = answer(start, 'Benar');
    await expectLater(send(exact), throwsA(FamilyError.rejectedAnswers));
    await expectLater(send(exact), throwsA(FamilyError.invalidData));
    expect(requests, 2);
  });

  test('Dio signs in with the email code and uses the signed token only for the family', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final expected = [
      ('POST', '/auth/code', {'email': 'ibu@example.test'}, false),
      (
        'POST',
        '/auth/sign-in',
        {'email': 'ibu@example.test', 'code': '019824'},
        false,
      ),
      ('GET', '/auth/session', null, true),
      ('GET', '/family', null, true),
    ];
    final seen = <List<Object?>>[];
    server.listen((request) async {
      final text = await utf8.decoder.bind(request).join();
      seen.add([
        request.method,
        request.uri.path,
        text.isEmpty ? null : jsonDecode(text),
        request.headers.value('authorization') == 'Bearer example.signed',
      ]);
      final body = switch (request.uri.path) {
        '/auth/code' => null,
        '/auth/sign-in' => {
          'token': 'example.signed',
          'expiresAt': '2099-10-01T00:00:00Z',
        },
        '/auth/session' => {
          'parentId': 'family-one',
          'expiresAt': '2099-10-01T00:00:00Z',
        },
        '/family' => {'children': [], 'pinSet': false},
        _ => throw StateError('Unexpected path'),
      };
      request.response.headers.contentType = ContentType.json;
      if (body == null) {
        request.response.statusCode = 204;
      } else {
        request.response.write(jsonEncode(body));
      }
      await request.response.close();
    });
    final api = FamilyApi('http://127.0.0.1:${server.port}');
    addTearDown(api.close);
    await api.requestCode('ibu@example.test');
    final session = await api.signIn('ibu@example.test', '019824');
    expect(session.parentId, 'family-one');
    final family = await api.family(session.token);
    expect(family.children, isEmpty);
    expect(family.pinSet, isFalse);
    expect(seen, [
      for (final (method, path, body, auth) in expected)
        [method, path, body, auth],
    ]);
  });

  test('sends parent actions as JSON with a scoped session and no credentials in URLs', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final seen = <List<Object?>>[];
    server.listen((req) async {
      expect(req.headers.value('authorization'), 'Bearer example.signed');
      final text = await utf8.decoder.bind(req).join();
      seen.add([
        req.method,
        req.uri.toString(),
        text.isEmpty ? null : jsonDecode(text),
      ]);
      req.response.headers.contentType = ContentType.json;
      if (req.uri.path == '/family/children') {
        req.response.statusCode = 201;
        req.response.write('{"id":"child-01"}');
      } else {
        req.response.statusCode = 204;
      }
      await req.response.close();
    });
    final api = FamilyApi('http://127.0.0.1:${server.port}');
    addTearDown(api.close);
    const token = 'example.signed';
    const pin = '001234';
    const code = '168055';
    await api.setPin(token, pin);
    await api.verifyPin(token, pin);
    final profile = ChildProfile('Rani', Avatar.bird, 2, Companion.luna);
    final id = await api.add(token, profile, pin);
    expect(id, 'child-01');
    await api.edit(token, id, pin, name: 'Lani');
    await api.confirmationCode(token);
    await api.setPin(token, pin, code: code);
    await api.withdraw(token, id, code);
    await api.deleteAccount(token, code);
    await api.signOut(token);
    expect(seen, [
      [
        'POST',
        '/family/pin',
        {'pin': pin},
      ],
      [
        'POST',
        '/family/pin/verify',
        {'pin': pin},
      ],
      [
        'POST',
        '/family/children',
        {
          'pin': pin,
          'consent': true,
          'name': 'Rani',
          'grade': 2,
          'avatar': 'bird',
          'companion': 'luna',
        },
      ],
      [
        'PATCH',
        '/family/children/child-01',
        {'pin': pin, 'name': 'Lani'},
      ],
      ['POST', '/auth/confirmation-code', {}],
      [
        'POST',
        '/family/pin',
        {'pin': pin, 'code': code},
      ],
      [
        'POST',
        '/family/children/child-01/withdraw-consent',
        {'confirm': true, 'code': code},
      ],
      [
        'POST',
        '/family/delete',
        {'confirm': true, 'code': code},
      ],
      ['POST', '/auth/sign-out', {}],
    ]);
  });

  test('restricts development HTTP to loopback and avoids sending secrets to a redirected destination', () async {
    for (final invalid in [
      'http://zhafir.test',
      'http://example.test@localhost',
      'https://host.test/path',
      'http://127.0.0.1?token=bad',
      'file:///test',
    ]) {
      expect(() => FamilyApi(invalid), throwsArgumentError);
    }
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final paths = <String>[];
    server.listen((req) async {
      paths.add(req.uri.path);
      req.response.statusCode = 307;
      req.response.headers.set(HttpHeaders.locationHeader, '/other');
      await req.response.close();
    });
    final api = FamilyApi('http://127.0.0.1:${server.port}');
    addTearDown(api.close);
    await expectLater(api.session('test'), throwsA(FamilyError.unavailable));
    expect(paths, ['/auth/session']);
  });

  test('distinguishes a rejected code, a revoked session, a locked PIN and a malformed profile', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((req) async {
      if (req.uri.path == '/family') {
        req.response.headers.contentType = ContentType.json;
        req.response.write(
          jsonEncode({
            'pinSet': true,
            'children': [
              {
                'name': 'Dara',
                'id': 'child',
                'grade': 7,
                'avatar': 'bird',
                'companion': 'rubi',
              },
            ],
          }),
        );
      } else {
        req.response.statusCode = req.uri.path.endsWith('verify') ? 429 : 401;
      }
      await req.response.close();
    });
    final api = FamilyApi('http://127.0.0.1:${server.port}');
    addTearDown(api.close);
    await expectLater(
      api.signIn('parent@example.test', '999999'),
      throwsA(FamilyError.invalidCode),
    );
    await expectLater(api.session('revoked'), throwsA(FamilyError.expired));
    await expectLater(
      api.verifyPin('active', '001111'),
      throwsA(FamilyError.limited),
    );
    await expectLater(api.family('active'), throwsA(FamilyError.invalidData));
  });

  test(
    'rejects invalid IDs on both profile creation and restored maps',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((req) async {
        await req.drain<void>();
        req.response.headers.contentType = ContentType.json;
        req.response.write(
          jsonEncode(switch (req.uri.path) {
            '/family/children' => {'id': '..'},
            '/family' => {
              'pinSet': true,
              'children': [
                {
                  'id': 'one',
                  'name': 'Tari',
                  'grade': 3,
                  'avatar': 'bird',
                  'companion': 'bilu',
                },
              ],
            },
            '/family/children/one/progress' => {
              'levels': [
                {
                  'grade': 3,
                  'pathId': 'b-mtk',
                  'levelId': '..',
                  'bestXp': 0,
                  'bestStars': 1,
                },
              ],
            },
            _ => throw StateError('Unexpected request'),
          }),
        );
        await req.response.close();
      });
      final api = FamilyApi('http://127.0.0.1:${server.port}');
      addTearDown(api.close);
      await expectLater(
        api.add('session', ChildProfile('Tari', Avatar.bird, 3), '001234'),
        throwsA(FamilyError.invalidData),
      );
      await expectLater(
        api.family('session'),
        throwsA(FamilyError.invalidData),
      );
    },
  );
}
