import 'package:flutter/services.dart';
import 'package:zhafir/features/downloads/data/curriculum_codec.dart';
import 'package:zhafir/features/downloads/domain/curriculum_repository.dart';
import 'package:zhafir/features/progress/domain/rewards.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';

import '../domain/family_repository.dart';
import 'family_api.dart';
import 'session_store.dart';

class RemoteFamilyRepository implements FamilyRepository, CurriculumRepository {
  RemoteFamilyRepository(this._api) : _store = SessionStore(_api.origin);
  final FamilyApi _api;
  late final _manifest = AssetManifest.loadFromAssetBundle(rootBundle);
  final SessionStore _store;
  FamilySession? _active;
  String get origin => _api.origin;
  String? get parentId => _active?.parentId;
  DateTime? get expiresAt => _active?.expiresAt;

  Future<void> forget() async {
    _active = null;
    await _store.clear();
  }

  Future<({String parentId, Family? family})?> restore() async {
    final saved = await _store.read();
    if (saved == null) return null;
    try {
      final current = await _api.session(saved.token);
      if (current.parentId != saved.parentId) throw FamilyError.expired;
      final family = await _open(current);
      return (parentId: current.parentId, family: family);
    } on FamilyError catch (error) {
      if (error == FamilyError.offline &&
          saved.expiresAt.isAfter(DateTime.now())) {
        _active = saved;
        return (parentId: saved.parentId, family: null);
      }
      if (error != FamilyError.expired) rethrow;
      await forget();
      return null;
    }
  }

  Future<Family> _open(FamilySession session) async {
    if (!session.expiresAt.isAfter(DateTime.now())) throw FamilyError.expired;
    final family = await _api.family(session.token);
    await _store.write(session);
    _active = session;
    return family;
  }

  Future<T> _authorized<T>(Future<T> Function(String) action) async {
    try {
      final session = _active;
      if (session == null || !session.expiresAt.isAfter(DateTime.now())) {
        throw FamilyError.expired;
      }
      return await action(session.token);
    } on FamilyError catch (error) {
      if (error == FamilyError.expired) await forget();
      rethrow;
    }
  }

  @override
  Future<List<StudyPath>> paths(int grade) async {
    final maps = await _api.paths(grade);
    requireArtwork(await _manifest, [
      for (final path in maps) ...[
        'subjects/${path.art}',
        if (path.topic case final topic?) ...[
          'subjects/${topic.left}',
          'subjects/${topic.right}',
        ],
        for (final level in path.levels) 'levels/${level.art}',
      ],
    ]);
    return maps;
  }

  @override
  Future<LevelPackage> download(
    String child,
    StudyPath path,
    int number,
  ) async {
    final package = await _authorized(
      (token) => _api.download(token, child, path, number),
    );
    await requireLessonArtwork(
      await _manifest,
      package.path.levels[number - 1].lesson!,
    );
    requireArtwork(await _manifest, [
      for (final question in package.quiz.questions) ...question.images.values,
    ]);
    return package;
  }

  @override
  Future<Rewards> rewards(String child, {Purchase? purchase}) =>
      _authorized((token) => _api.rewards(token, child, purchase: purchase));

  @override
  Future<List<QuizSummary>> history(String child) =>
      _authorized((token) => _api.history(token, child));

  @override
  Future<QuizReceipt> submitQuiz(CompletedQuiz entry) =>
      _authorized((token) => _api.submitQuiz(token, entry));

  @override
  Future<void> requestCode(String email) => _api.requestCode(email);
  @override
  Future<Family> signIn(String email, String code) async =>
      _open(await _api.signIn(email, code));
  @override
  Future<void> verifyPin(String pin) =>
      _authorized((token) => _api.verifyPin(token, pin));
  @override
  Future<void> setPin(String pin, {String? code}) =>
      _authorized((token) => _api.setPin(token, pin, code: code));
  @override
  Future<void> confirmationCode() => _authorized(_api.confirmationCode);

  @override
  Future<ChildProfile> add(ChildProfile profile, String pin) async {
    final id = await _authorized((token) => _api.add(token, profile, pin));
    return ChildProfile(
      profile.name,
      profile.avatar,
      profile.grade,
      profile.companion,
      null,
      id,
    );
  }

  @override
  Future<void> edit(ChildProfile original, ChildProfile updated, String pin) =>
      _authorized(
        (token) => _api.edit(
          token,
          original.id as String,
          pin,
          name: original.name != updated.name ? updated.name : null,
          avatar: original.avatar != updated.avatar ? updated.avatar : null,
          grade: original.grade != updated.grade ? updated.grade : null,
          companion: original.companion != updated.companion
              ? updated.companion
              : null,
        ),
      );

  @override
  Future<void> withdraw(String id, String code) =>
      _authorized((token) => _api.withdraw(token, id, code));
  @override
  Future<void> deleteAccount(String code) async {
    await _authorized((token) => _api.deleteAccount(token, code));
    await forget();
  }

  @override
  Future<void> signOut() async {
    await _authorized(_api.signOut);
    await forget();
  }
}
