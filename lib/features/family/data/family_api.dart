import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:zhafir/features/downloads/data/curriculum_codec.dart';
import 'package:zhafir/features/downloads/domain/curriculum_repository.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/features/quiz/domain/quiz_attempt.dart';
import 'package:zhafir/features/progress/data/rewards_codec.dart';
import 'package:zhafir/features/progress/domain/rewards.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';

import '../domain/family_repository.dart';

typedef _Json = Map<String, dynamic>;

class FamilySession {
  const FamilySession(this.parentId, this.token, this.expiresAt);
  final String parentId;
  final String token;
  final DateTime expiresAt;
}

class FamilyApi {
  FamilyApi(String origin)
    : _dio = Dio(
        BaseOptions(
          baseUrl: _origin(origin),
          connectTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 10),
          followRedirects: false,
        ),
      );

  static final _id = RegExp(r'^[a-zA-Z0-9_-]{1,64}$');

  static String _origin(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path.isNotEmpty && uri.path != '/')) {
      throw ArgumentError('Expected a server origin');
    }
    final local =
        kDebugMode &&
        uri.scheme == 'http' &&
        const {'localhost', '127.0.0.1', '10.0.2.2', '::1'}.contains(uri.host);
    if (uri.scheme != 'https' && !local) throw ArgumentError('HTTPS required');
    return uri.origin;
  }

  final Dio _dio;
  String get origin => _dio.options.baseUrl;
  void close() => _dio.close(force: true);

  Future<_Json> _request(
    String path, {
    String? token,
    _Json? body,
    String? method,
    String? child,
  }) async {
    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        options: Options(
          method: method ?? (body == null ? 'GET' : 'POST'),
          headers: {
            'X-Child-Id': ?child,
            if (token != null) 'Authorization': 'Bearer $token',
          },
        ),
      );
      if (response.statusCode == 204) return const {};
      if (response.data case final _Json data) return data;
      throw FamilyError.invalidData;
    } on DioException catch (error) {
      throw switch (error.response?.statusCode) {
        401 => token == null ? FamilyError.invalidCode : FamilyError.expired,
        403 => FamilyError.forbidden,
        409 when child != null => switch (error.response?.data) {
          {'code': 'LevelLocked'} => FamilyError.locked,
          {'code': 'GradeChanged'} => FamilyError.gradeChanged,
          {'code': 'AttemptIdReused'} => FamilyError.conflict,
          _ => FamilyError.invalidData,
        },
        409 when path.endsWith('/purchases') => FamilyError.conflict,
        404 => FamilyError.missing,
        429 => FamilyError.limited,
        400 ||
        422 when path == '/quiz/submissions' => FamilyError.rejectedAnswers,
        400 || 422 => FamilyError.invalidData,
        null
            when const {
              DioExceptionType.connectionError,
              DioExceptionType.connectionTimeout,
              DioExceptionType.receiveTimeout,
              DioExceptionType.sendTimeout,
            }.contains(error.type) =>
          FamilyError.offline,
        _ => FamilyError.unavailable,
      };
    }
  }

  Future<List<StudyPath>> paths(int grade) async {
    final index = await _request('/subjects?grade=$grade');
    final entries = readSubjects(index, grade);
    final paths = await Future.wait([
      for (final entry in entries)
        _request('/paths/${entry.id}?grade=$grade')
            .then((data) => readPath(data, grade, entry)),
    ]);
    if (paths.map((p) => p.revision).toSet().length > 1) {
      throw FamilyError.invalidData;
    }
    return paths;
  }

  Future<LevelPackage> download(
    String token,
    String child,
    StudyPath path,
    int number,
  ) async {
    final id = path.levels[number - 1].id;
    final data = await _request(
      '/paths/${path.id}/levels/$id?revision=${path.revision}',
      token: token,
      child: child,
    );
    return readPackage(data, path, number);
  }

  // The Worker expects a complete first round and then only missed questions.
  // A correction round with no new solves leaves that queue unchanged.
  List<Submission> _submissionAnswers(QuizAttempt attempt) {
    final answers = attempt.answers;
    if (answers.length <= 100) return answers;
    final kept = <Submission>[];
    var width = attempt.items.length;
    var start = 0;
    while (start < answers.length) {
      final end = (start + width).clamp(0, answers.length);
      final round = answers.getRange(start, end);
      final solved = round.where((a) => a.verdict == Judgement.correct).length;
      if (start == 0 || solved > 0) kept.addAll(round);
      width -= solved;
      start = end;
    }
    if (kept.length > 100) throw FamilyError.tooManyAnswers;
    return kept;
  }

  Future<QuizReceipt> submitQuiz(String token, CompletedQuiz entry) async {
    final attempt = entry.result.attempt;
    final id = entry.pendingId;
    if (id == null ||
        entry.path.revision < 1 ||
        attempt.answers.any(
          (a) =>
              a.input.length > 30 ||
              a.input.any((v) => v.length > Question.maxAnswerLength),
        )) {
      throw FamilyError.invalidData;
    }
    final _Json data;
    try {
      data = await _request(
        '/quiz/submissions',
        token: token,
        child: entry.key.child as String,
        body: {
          'attemptId': id,
          'pathId': entry.key.path,
          'levelId': entry.key.level,
          'revision': entry.path.revision,
          'expectedGrade': entry.key.grade,
          'completedDay': ?entry.completedDay,
          'answers': [
            for (final answer in _submissionAnswers(attempt))
              {
                'questionId': attempt.items[answer.index].question.id,
                'input': answer.input,
                'elapsedMs': ?answer.elapsedMs,
              },
          ],
        },
      );
    } on FamilyError catch (error) {
      // The Worker checks map membership and prerequisites before expectedGrade.
      if (error != FamilyError.missing && error != FamilyError.locked) rethrow;
      final profiles = await _profiles(token);
      final child = profiles.children
          .where((c) => c.id == entry.key.child)
          .firstOrNull;
      if (child == null) throw FamilyError.forbidden;
      if (child.grade != entry.key.grade) throw FamilyError.gradeChanged;
      rethrow;
    }
    final earned = data['earnedXp'];
    final best = data['levelXp'];
    final target = attempt.additionalXp(
      entry.path.levels[entry.level - 1].xp,
      0,
    );
    if (data['attemptId'] != id ||
        data['total'] != attempt.items.length ||
        data['firstCorrect'] != attempt.firstCorrect ||
        data['stars'] != entry.result.stars ||
        earned is! int ||
        best is! int ||
        earned < 0 ||
        earned > best ||
        earned > target ||
        best < target ||
        (earned > 0 && best != target)) {
      throw FamilyError.invalidData;
    }
    return (earnedXp: earned, levelXp: best);
  }

  Future<void> requestCode(String email) async {
    await _request('/auth/code', body: {'email': email});
  }

  Future<FamilySession> signIn(String email, String code) async {
    final data = await _request(
      '/auth/sign-in',
      body: {'email': email, 'code': code},
    );
    final token = data['token'];
    if (token is! String || token.isEmpty) throw FamilyError.invalidData;
    return session(token);
  }

  Future<FamilySession> session(String token) async {
    final data = await _request('/auth/session', token: token);
    if (data case {
      'parentId': final String id,
      'expiresAt': final String expiry,
    }) {
      final time = DateTime.tryParse(expiry);
      if (id.isNotEmpty && time != null) return FamilySession(id, token, time);
    }
    throw FamilyError.invalidData;
  }

  Future<Family> family(String token) async {
    final profiles = await _profiles(token);
    final progress = await Future.wait([
      for (final child in profiles.children)
        _progress(token, child.id as String),
    ]);
    return (
      pinSet: profiles.pinSet,
      children: profiles.children,
      scores: {for (final levels in progress) ...levels},
    );
  }

  Future<({bool pinSet, List<ChildProfile> children})> _profiles(
    String token,
  ) async {
    final data = await _request('/family', token: token);
    if (data case {'pinSet': final bool pinSet, 'children': final List rows}) {
      final children = <ChildProfile>[];
      final ids = <String>{};
      for (final row in rows) {
        if (row case {
          'id': final String id,
          'name': final String name,
          'avatar': final String avatar,
          'companion': final String companion,
          'grade': final int grade,
        }) {
          final picture = Avatar.values.asNameMap()[avatar];
          final friend = Companion.values.asNameMap()[companion];
          if (_id.hasMatch(id) &&
              ids.add(id) &&
              name.isNotEmpty &&
              grade >= 1 &&
              grade <= 6 &&
              picture != null &&
              friend != null) {
            children.add(ChildProfile(name, picture, grade, friend, null, id));
            continue;
          }
        }
        throw FamilyError.invalidData;
      }
      return (pinSet: pinSet, children: children);
    }
    throw FamilyError.invalidData;
  }

  Future<LevelScores> _progress(String token, String child) async {
    final result = await _request(
      '/family/children/$child/progress',
      token: token,
    );
    final levels = result['levels'];
    if (levels is! List) throw FamilyError.invalidData;
    final scores = <LevelKey, LevelScore>{};
    for (final row in levels) {
      if (row
          case {
            'grade': final int grade,
            'pathId': final String path,
            'levelId': final String level,
            'bestXp': final int xp,
            'bestStars': final int stars,
          }
          when grade >= 1 &&
              grade <= 6 &&
              _id.hasMatch(path) &&
              _id.hasMatch(level) &&
              xp >= 0 &&
              stars >= 1 &&
              stars <= 3) {
        final key = (child: child, grade: grade, path: path, level: level);
        if (scores.containsKey(key)) throw FamilyError.invalidData;
        scores[key] = (xp: xp, stars: stars);
      } else {
        throw FamilyError.invalidData;
      }
    }
    return scores;
  }

  Future<Rewards> rewards(
    String token,
    String child, {
    Purchase? purchase,
  }) async {
    if (!_id.hasMatch(child)) throw FamilyError.invalidData;
    final action = purchase == null ? 'rewards' : 'purchases';
    final data = await _request(
      '/family/children/$child/$action',
      token: token,
      body: purchase == null
          ? null
          : {'item': purchase.item, 'price': purchase.price},
    );
    try {
      final result = readRewards(data);
      if (purchase != null && !result.owned.contains(purchase.item)) {
        throw FamilyError.invalidData;
      }
      return result;
    } on FormatException {
      throw FamilyError.invalidData;
    }
  }

  Future<List<QuizSummary>> history(String token, String child) async {
    if (!_id.hasMatch(child)) throw FamilyError.invalidData;
    final data = await _request(
      '/family/children/$child/history',
      token: token,
    );
    final rows = data['attempts'];
    if (rows is! List) throw FamilyError.invalidData;
    final ids = <String>{};
    final results = <QuizSummary>[];
    for (final row in rows) {
      if (row
          case {
            'attemptId': final String id,
            'pathId': final String path,
            'levelId': final String levelId,
            'revision': final int revision,
            'grade': final int grade,
            'subject': final String subject,
            'level': final int level,
            'title': final String title,
            'firstCorrect': final int correct,
            'total': final int total,
            'stars': final int stars,
            'earnedXp': final int xp,
          }
          when _id.hasMatch(id) &&
              ids.add(id) &&
              _id.hasMatch(path) &&
              _id.hasMatch(levelId) &&
              revision > 0 &&
              grade >= 1 &&
              grade <= 6 &&
              level > 0 &&
              subject.trim().isNotEmpty &&
              title.trim().isNotEmpty &&
              total > 0 &&
              total <= 100 &&
              correct >= 0 &&
              correct <= total &&
              stars >= 1 &&
              stars <= 3 &&
              xp >= 0) {
        results.add((
          attemptId: id,
          key: (child: child, grade: grade, path: path, level: levelId),
          revision: revision,
          subject: subject,
          level: level,
          title: title,
          firstCorrect: correct,
          total: total,
          stars: stars,
          earnedXp: xp,
        ));
      } else {
        throw FamilyError.invalidData;
      }
    }
    return results;
  }

  Future<void> setPin(String token, String pin, {String? code}) =>
      _request('/family/pin', token: token, body: {'pin': pin, 'code': ?code});
  Future<void> verifyPin(String token, String pin) =>
      _request('/family/pin/verify', token: token, body: {'pin': pin});
  Future<void> confirmationCode(String token) =>
      _request('/auth/confirmation-code', token: token, body: {});
  Future<void> signOut(String token) =>
      _request('/auth/sign-out', token: token, body: {});

  Future<String> add(String token, ChildProfile child, String pin) async {
    final data = await _request(
      '/family/children',
      token: token,
      body: {
        'consent': true,
        'pin': pin,
        'name': child.name,
        'grade': child.grade,
        'avatar': child.avatar.name,
        'companion': child.companion.name,
      },
    );
    final id = data['id'];
    if (id is String && _id.hasMatch(id)) return id;
    throw FamilyError.invalidData;
  }

  Future<void> edit(
    String token,
    String id,
    String pin, {
    String? name,
    int? grade,
    Avatar? avatar,
    Companion? companion,
  }) => _request(
    '/family/children/${Uri.encodeComponent(id)}',
    method: 'PATCH',
    token: token,
    body: {
      'pin': pin,
      'name': ?name,
      'grade': ?grade,
      if (avatar != null) 'avatar': avatar.name,
      if (companion != null) 'companion': companion.name,
    },
  );
  Future<void> withdraw(String token, String id, String code) => _request(
    '/family/children/${Uri.encodeComponent(id)}/withdraw-consent',
    token: token,
    body: {'confirm': true, 'code': code},
  );
  Future<void> deleteAccount(String token, String code) => _request(
    '/family/delete',
    token: token,
    body: {'confirm': true, 'code': code},
  );
}
