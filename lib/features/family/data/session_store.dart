import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'family_api.dart';

class SessionStore {
  SessionStore(String origin) : _key = 'family.session.$origin';

  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
  );
  final String _key;

  Future<void> write(FamilySession session) => _storage.write(
    key: _key,
    value: jsonEncode({
      'parentId': session.parentId,
      'token': session.token,
      'expiresAt': session.expiresAt.toUtc().toIso8601String(),
    }),
  );

  Future<FamilySession?> read() async {
    final value = await _storage.read(key: _key);
    if (value == null) return null;
    try {
      if (jsonDecode(value) case {
        'parentId': final String id,
        'token': final String token,
        'expiresAt': final String expiry,
      }) {
        final until = DateTime.tryParse(expiry);
        if (id.isNotEmpty &&
            token.isNotEmpty &&
            until != null &&
            until.isAfter(DateTime.now())) {
          return FamilySession(id, token, until);
        }
      }
    } on FormatException {
      // An unreadable credential requires fresh sign-in. Leave progress intact.
    }
    await clear();
    return null;
  }

  Future<void> clear() => _storage.delete(key: _key);
}
