import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zhafir/features/family/data/family_api.dart';
import 'package:zhafir/features/family/data/session_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('a session survives restart only on its issuing API and is removed after sign-out', () async {
    const url = 'https://example.test';
    final saved = SessionStore(url);
    final session = FamilySession(
      'family-01',
      'signed.token',
      DateTime.utc(2099),
    );
    expect(await saved.read(), isNull);
    await saved.write(session);
    final restored = await SessionStore(url).read();
    expect(restored?.parentId, 'family-01');
    expect(restored?.token, session.token);
    expect(restored?.expiresAt, session.expiresAt);
    expect(await SessionStore('https://other.test').read(), isNull);
    await saved.clear();
    expect(await SessionStore(url).read(), isNull);
  });

  test('an expired session cannot reopen a family', () async {
    final vault = SessionStore('https://example.test');
    await vault.write(
      FamilySession('family-01', 'signed.token', DateTime.utc(2001)),
    );
    expect(await vault.read(), isNull);
  });
}
