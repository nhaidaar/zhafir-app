import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zhafir/features/family/data/family_api.dart';
import 'package:zhafir/features/family/data/remote_family_repository.dart';
import 'package:zhafir/features/family/data/session_store.dart';
import 'package:zhafir/features/family/domain/family_repository.dart';
import 'package:zhafir/shared/models/child_profile.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('reopening checks the session owner and revocation prevents another offline login', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    var revoked = false;
    server.listen((req) async {
      final data = switch (req.uri.path) {
        '/auth/sign-in' => {
          'token': 'opaque',
          'expiresAt': '2099-01-01T00:00:00Z',
        },
        '/family/pin/verify' => <String, Object>{},
        '/auth/session' => {
          'parentId': 'family',
          'expiresAt': '2099-01-01T00:00:00Z',
        },
        '/family/children/child-01/progress' => {
          'levels': [
            {
              'grade': 3,
              'pathId': 'b-bhs',
              'levelId': 'b-bhs-1',
              'bestXp': 0,
              'bestStars': 1,
            },
            {
              'grade': 4,
              'pathId': 'b-bhs',
              'levelId': 'b-bhs-1',
              'bestXp': 23,
              'bestStars': 2,
            },
          ],
        },
        '/family' => {
          'pinSet': true,
          'children': [
            {
              'id': 'child-01',
              'grade': 3,
              'avatar': 'earth',
              'companion': 'bilu',
              'name': 'Ayu',
            },
          ],
        },
        _ => throw StateError('Unexpected request'),
      };
      req.response.headers.contentType = ContentType.json;
      req.response.statusCode = revoked ? 401 : 200;
      req.response.write(jsonEncode(data));
      await req.response.close();
    });
    final api = FamilyApi('http://127.0.0.1:${server.port}');
    addTearDown(api.close);
    RemoteFamilyRepository device() => RemoteFamilyRepository(api);
    final first = device();
    expect(await first.restore(), isNull);
    final family = await first.signIn('ibu@example.test', '001234');
    expect(family.children.single.avatar, Avatar.earth);
    expect(family.children.single.id, 'child-01');
    expect(family.scores, {
      (child: 'child-01', grade: 3, path: 'b-bhs', level: 'b-bhs-1'): (
        xp: 0,
        stars: 1,
      ),
      (child: 'child-01', grade: 4, path: 'b-bhs', level: 'b-bhs-1'): (
        xp: 23,
        stars: 2,
      ),
    });
    final next = device();
    final restored = await next.restore();
    expect(restored?.parentId, 'family');
    expect(restored?.family?.children.single.companion, Companion.bilu);
    revoked = true;
    await expectLater(next.verifyPin('123456'), throwsA(FamilyError.expired));
    await server.close(force: true);
    expect(await device().restore(), isNull);
  });

  test('offline startup reuses a valid session but parent actions require a connection', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final api = FamilyApi('http://127.0.0.1:${server.port}');
    addTearDown(api.close);
    await server.close(force: true);
    await SessionStore(api.origin)
        .write(FamilySession('owner', 'signed.valid', DateTime.utc(2099)));
    final device = RemoteFamilyRepository(api);
    final saved = await device.restore();
    expect(saved?.parentId, 'owner');
    expect(saved?.family, isNull);
    await expectLater(device.verifyPin('001234'), throwsA(FamilyError.offline));
    expect((await SessionStore(api.origin).read())?.parentId, 'owner');
  });
}
