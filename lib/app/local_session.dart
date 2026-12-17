import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zhafir/features/downloads/data/curriculum_codec.dart';
import 'package:zhafir/features/downloads/presentation/view_models/curriculum_controller.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_controller.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_state.dart';
import 'package:zhafir/features/family/data/family_database.dart';
import 'package:zhafir/features/family/domain/family_repository.dart';
import 'package:zhafir/features/family/presentation/view_models/family_access.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_controller.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_state.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_controller.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_state.dart';
import 'package:zhafir/features/parent/presentation/view_models/family_settings_controller.dart';
import 'package:zhafir/features/progress/data/rewards_codec.dart';
import 'package:zhafir/features/progress/presentation/view_models/rewards_controller.dart';
import 'package:zhafir/features/progress/presentation/view_models/rewards_state.dart';
import 'package:zhafir/features/quiz/data/quiz_catalog.dart';
import 'package:zhafir/features/quiz/data/saved_attempt.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_controller.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_state.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';

typedef _Json = Map<String, dynamic>;

final _history = Provider(
  (ref) => [
    for (final entry in ref.watch(quizResultsControllerProvider))
      {
        ..._key(entry.key),
        'revision': entry.path.revision,
        'pendingId': entry.pendingId,
        'completedDay': ?entry.completedDay,
        'receiptId': ?entry.receiptId,
        if (entry.localOnly) 'localOnly': true,
        'attempt': saveAttempt(entry.result.attempt),
        'earned': entry.result.earned,
        'bestXp': entry.result.bestXp,
        'bestStars': entry.result.bestStars,
      },
  ],
);

_Json? _quiz(Ref ref, LevelKey key) {
  final provider = quizControllerProvider(key);
  final state = ref.watch(provider);
  if (state == null) return null;
  return {
    if (!state.attempt.passed) 'attempt': saveAttempt(state.attempt),
    'phase': state.phase.name,
    'hint': state.usedHint,
    'draft': state.draft,
    'remaining': state.secondsLeft == 0
        ? 0
        : ref.read(provider.notifier).remaining.inMicroseconds,
  };
}

final _snapshot = Provider<_Json>((ref) {
  final family = ref.watch(profilesControllerProvider);
  final downloads = ref.watch(downloadsProvider);
  final visits = ref.watch(lessonVisitsProvider);
  final preferences = ref.watch(familySettingsControllerProvider);
  final rewards = ref.watch(rewardsControllerProvider);
  final current = ref.watch(curriculumControllerProvider);
  // Keep map metadata for older attempts even after the download is removed.
  final maps = <String, StudyPath>{
    for (final p in [
      ...current,
      for (final item in downloads.saved) item.path,
      for (final visit in visits) visit.path,
      for (final item in ref.watch(quizResultsControllerProvider)) item.path,
    ])
      if (p.revision > 0) _mapId(p): p,
  };
  return {
    'version': 1,
    if (maps.isNotEmpty) ...{
      'maps': {for (final e in maps.entries) e.key: savePath(e.value)},
      'current': current.where((p) => p.revision > 0).map(_mapId).toList(),
    },
    'downloads': [
      for (final item in downloads.saved)
        {
          ..._key((
            child: item.childId,
            grade: item.grade,
            path: item.path.id,
            level: item.path.levels[item.number - 1].id,
          )),
          'revision': item.path.revision,
          if (item.quiz case final quiz?) ...{
            'lesson': saveLesson(item.path.levels[item.number - 1].lesson!),
            'bank': saveQuiz(quiz),
          },
        },
    ],
    'pending': downloads.pending.toList(),
    'offline': downloads.offline,
    'history': ref.watch(_history),
    'visits': [
      for (final visit in visits)
        {
          ..._key(visit.key),
          'revision': visit.path.revision,
          'quiz': _quiz(ref, visit.key),
          ..._lesson(ref.watch(lessonsProvider(visit.key))),
        },
    ],
    'signedIn': family.signedIn,
    'profiles': [
      for (final child in family.profiles)
        {
          'id': child.id,
          'name': child.name,
          'avatar': child.avatar.name,
          'grade': child.grade,
          'companion': child.companion.name,
          'path': child.pathId,
          if (rewards[child.id] case final saved?)
            'rewards': {
              'balance': saved.rewards.balance,
              'days': saved.rewards.days.toList(),
              'prices': saved.rewards.prices,
              'owned': saved.rewards.owned.toList(),
              'equipped': ?saved.equipped,
            },
        },
    ],
    'sound': preferences.sound,
    'vibration': preferences.vibration,
    'reduceMotion': preferences.reduceMotion,
  };
});

String _mapId(StudyPath p) => '${p.grades.single}/${p.id}/${p.revision}';

_Json _key(LevelKey key) => {
  'child': key.child,
  'grade': key.grade,
  'path': key.path,
  'level': key.level,
};
_Json _lesson(LessonState state) => {
  'stage': state.stage.name,
  'example': state.example,
  'counted': state.counted.toList(),
  'choosing': state.choosing,
  'step': state.step,
  'retry': state.retry,
  'success': state.success,
  'practiceMoves': state.practiceMoves,
  'materialMoves': state.materialMoves,
};

class LocalSession {
  LocalSession._(this.container, this._persist);
  final ProviderContainer container;
  final Future<void> Function(_Json) _persist;
  final saveFailed = ValueNotifier(false);
  Future<void>? _writing;
  late final ProviderSubscription<_Json> _changes;
  _Json? _pending;

  static Future<LocalSession> open(File file, List<StudyPath> paths) async {
    final session = LocalSession._(ProviderContainer(), (snapshot) async {
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(jsonEncode(snapshot), flush: true);
      await tmp.rename(file.path);
    });
    try {
      if (await file.exists()) {
        session._restore(jsonDecode(await file.readAsString()) as _Json, paths);
      }
      session._listen();
      return session;
    } catch (_) {
      session.container.dispose();
      rethrow;
    }
  }

  void _listen() {
    _changes = container.listen(_snapshot, (_, next) {
      _pending = next;
      _save();
    });
  }

  static Future<LocalSession> connected(
    FamilyDatabase db,
    String owner,
    Family? fresh, {
    ProviderContainer? scope,
  }) async {
    final container = scope ?? ProviderContainer();
    final access = container.read(familyAccessProvider);
    LevelScores? written;
    final session = LocalSession._(container, (snapshot) async {
      final scores = container.read(syncedScoresProvider);
      await db.save(owner, {
        ...snapshot,
        if (access != null) 'hasParentPin': access.pinSet,
      }, identical(scores, written) ? null : scores);
      written = scores;
    });
    try {
      final cached = await db.read(owner);
      if (cached != null) {
        final data = cached.data;
        // Pre-download builds saved only bundled level IDs in visits and history.
        final legacy = ['history', 'visits'].any(
          (field) => (data[field] as List? ?? []).any(
            (row) => (row['revision'] ?? 0) == 0,
          ),
        );
        session._restore(
          data,
          legacy ? await loadSubjectCatalog(rootBundle) : const [],
          connected: true,
        );
      }
      final profiles = container.read(profilesControllerProvider.notifier);
      if (fresh == null) {
        if (cached == null) throw FamilyError.offline;
        if (!container.read(profilesControllerProvider).signedIn) {
          throw FamilyError.expired;
        }
        access?.pinSet =
            cached.data['hasParentPin'] ??
            container.read(profilesControllerProvider).profiles.isNotEmpty;
        container.read(syncedScoresProvider.notifier).restore(cached.scores);
        written = container.read(syncedScoresProvider);
        // Give pre-sync results a durable ID before the first upload.
        if ((cached.data['history'] as List).cast<_Json>().any(
          (row) => (row['revision'] ?? 0) > 0 && !row.containsKey('pendingId'),
        )) {
          await session._persist(container.read(_snapshot));
        }
      } else {
        final local = cached == null
            ? ProfilesState([])
            : container.read(profilesControllerProvider);
        for (final child in local.profiles) {
          if (!fresh.children.any((p) => p.id == child.id)) {
            container
                .read(familySettingsControllerProvider.notifier)
                .removeChild(child.id);
          }
        }
        final children = <ChildProfile>[];
        for (final child in fresh.children) {
          final previous = local.find(child.id);
          final path = previous?.grade == child.grade ? previous?.pathId : null;
          children.add(
            ChildProfile(
              child.name,
              child.avatar,
              child.grade,
              child.companion,
              path,
              child.id,
            ),
          );
        }
        profiles.restore(ProfilesState(children, signedIn: true));
        container.read(syncedScoresProvider.notifier).restore(fresh.scores);
        await session._persist(container.read(_snapshot));
      }
      session._listen();
      return session;
    } catch (_) {
      container.dispose();
      rethrow;
    }
  }

  void _restore(_Json data, List<StudyPath> paths, {bool connected = false}) {
    if (data['version'] != 1) {
      throw const FormatException('Unknown save version');
    }
    final profiles = [
      for (final row in data['profiles'] as List)
        ChildProfile(
          row['name'],
          Avatar.values.byName(row['avatar']),
          row['grade'],
          Companion.values.byName(row['companion']),
          row['path'],
          row['id'] as String,
        ),
    ];
    if (profiles.map((p) => p.id).toSet().length != profiles.length) {
      throw const FormatException('Duplicate profile');
    }
    container
        .read(profilesControllerProvider.notifier)
        .restore(ProfilesState(profiles, signedIn: data['signedIn']));
    final rewards = <Object, SavedRewards>{};
    for (final row in data['profiles']) {
      if (row.containsKey('rewards')) {
        final saved = row['rewards'];
        if (saved is! _Json) throw const FormatException('Invalid rewards');
        final items = readRewards(saved);
        final String? equipped = saved['equipped'];
        if (equipped != null && !items.owned.contains(equipped)) {
          throw const FormatException('Unknown equipped item');
        }
        rewards[row['id']] = (rewards: items, equipped: equipped);
      }
    }
    container.read(rewardsControllerProvider.notifier).restore(rewards);
    final maps = <String, StudyPath>{};
    for (final entry in (data['maps'] as _Json? ?? {}).entries) {
      final _Json json = entry.value;
      final path = readPath(json, json['grade']);
      if (_mapId(path) != entry.key) throw const FormatException('Invalid map');
      maps[entry.key] = path;
    }
    container.read(curriculumControllerProvider.notifier).restore([
      for (final id in data['current'] ?? const []) maps[id]!,
    ]);
    LessonVisit visit(_Json row) {
      final child = profiles.singleWhere((p) => p.id == row['child']);
      final int grade = row['grade'];
      final int revision = row['revision'] ?? 0;
      final path = revision > 0
          ? maps['$grade/${row['path']}/$revision']!
          : paths.singleWhere(
              (p) => p.id == row['path'] && p.grades.contains(grade),
            );
      final index = path.levels.indexWhere((level) => level.id == row['level']);
      if (index < 0) throw const FormatException('Unknown level');
      return (
        path: path,
        number: index + 1,
        key: (
          child: child.id,
          grade: grade,
          path: path.id,
          level: path.levels[index].id,
        ),
      );
    }

    final saved = <LevelKey, SavedLevel>{};
    for (final row in (data['downloads'] as List).cast<_Json>()) {
      if (connected && (row['revision'] ?? 0) == 0) {
        continue;
      }
      final v = visit(row);
      final remote = v.path.revision > 0;
      if (saved.containsKey(v.key)) {
        throw const FormatException('Duplicate download');
      }
      saved[v.key] = (
        childId: v.key.child,
        grade: v.key.grade,
        number: v.number,
        path: remote
            ? withLesson(v.path, v.number, readDownloadedLesson(row['lesson']))
            : v.path,
        quiz: remote ? parseQuiz(row['bank']) : null,
      );
    }
    final pending = Set<Object>.from(data['pending']);
    if (!pending.every((id) => profiles.any((p) => p.id == id))) {
      throw const FormatException('Unknown child');
    }
    container
        .read(downloadsProvider.notifier)
        .restore(
          DownloadsState(
            saved.values.toList(),
            pending: pending,
            offline: data['offline'],
          ),
        );
    final history = <CompletedQuiz>[];
    for (final row in (data['history'] as List).cast<_Json>()) {
      final v = visit(row);
      final attempt = loadAttempt(row['attempt']);
      final previous = history.where((item) => item.key == v.key);
      final prior = previous
          .where((item) => !item.localOnly)
          .lastOrNull
          ?.result;
      final bool localOnly = row['localOnly'] ?? false;
      final int? day = row['completedDay'];
      if (day != null && day < 0) {
        throw const FormatException('Invalid quiz day');
      }
      final String? receiptId = row['receiptId'];
      if (receiptId != null &&
          (!connected ||
              localOnly ||
              v.path.revision == 0 ||
              !row.containsKey('pendingId') ||
              row['pendingId'] != null ||
              !RegExp(r'^[a-zA-Z0-9_-]{1,64}$').hasMatch(receiptId))) {
        throw const FormatException('Invalid quiz receipt');
      }
      if (localOnly &&
          (!connected || v.path.revision == 0 || row['pendingId'] != null)) {
        throw const FormatException('Invalid local quiz');
      }
      final int earned = row['earned'];
      if (earned < 0) throw const FormatException('Invalid reward');
      final result = attempt.finish(
        v.path.levels[v.number - 1].xp,
        previous: prior,
      );
      final int bestXp = row['bestXp'] ?? (prior?.bestXp ?? 0) + earned;
      final int bestStars = row['bestStars'] ?? result.bestStars;
      if (bestXp < (prior?.bestXp ?? 0) + earned ||
          bestStars < result.bestStars ||
          bestStars > 3) {
        throw const FormatException('Invalid best score');
      }
      history.add((
        key: v.key,
        path: v.path,
        level: v.number,
        attemptNumber: previous.length + 1,
        localOnly: localOnly,
        completedDay: day,
        receiptId: receiptId,
        pendingId: connected && !localOnly && v.path.revision > 0
            ? (row.containsKey('pendingId') ? row['pendingId'] : newAttemptId())
            : null,
        result: (
          attempt: attempt,
          stars: result.stars,
          bestStars: bestStars,
          earned: earned,
          bestXp: bestXp,
        ),
      ));
    }
    container.read(quizResultsControllerProvider.notifier).restore(history);
    final visits = <LessonVisit>[];
    for (final row in (data['visits'] as List).cast<_Json>()) {
      final v = visit(row);
      visits.add(v);
      if (row['quiz'] case final _Json quiz) {
        final attempt = quiz['attempt'] == null
            ? history.forLevel(v.key).last.attempt
            : loadAttempt(quiz['attempt']);
        final phase = QuizPhase.values.byName(quiz['phase']);
        final int micros = quiz['remaining'];
        final remaining = Duration(microseconds: micros);
        final paused = phase != QuizPhase.review && phase != QuizPhase.timeout;
        if ((phase == QuizPhase.question || phase == QuizPhase.hint) &&
                attempt.pending.isEmpty ||
            (phase == QuizPhase.review && attempt.pending.isNotEmpty) ||
            (phase == QuizPhase.feedback && attempt.answers.isEmpty)) {
          throw const FormatException('Invalid quiz phase');
        }
        final state = QuizState(
          attempt,
          phase: phase,
          draft: List<String>.from(quiz['draft']),
          usedHint: quiz['hint'],
          paused: paused,
          secondsLeft: (micros / Duration.microsecondsPerSecond).ceil(),
        );
        container
            .read(quizControllerProvider(v.key).notifier)
            .restore(state, v.path, v.number, remaining);
      }
      final package = saved[v.key];
      final path = package != null && package.path.revision == v.path.revision
          ? package.path
          : v.path;
      final lesson = path.levels[v.number - 1].lesson;
      final int step = row['step'];
      if (step < 0 || (lesson != null && step >= lesson.practice.length)) {
        throw const FormatException('Unknown step');
      }
      container
          .read(lessonsProvider(v.key).notifier)
          .save(
            stage: LessonStage.values.byName(row['stage']),
            example: row['example'],
            counted: Set<int>.from(row['counted']),
            choosing: row['choosing'],
            step: step,
            retry: row['retry'],
            success: row['success'],
            practiceMoves: row['practiceMoves'],
            materialMoves: row['materialMoves'],
          );
    }
    container.read(lessonVisitsProvider.notifier).restore(visits);
    container.read(familySettingsControllerProvider.notifier).restore((
      sound: data['sound'] as bool,
      vibration: data['vibration'] as bool? ?? true,
      reduceMotion: data['reduceMotion'] as bool,
    ));
  }

  // Stop late changes from recreating a family after a successful erase.
  Future<void> finish() async {
    if (!_changes.closed) {
      await container.pump();
      _changes.close();
    }
    await _save();
  }

  Future<void> flush() async {
    await container.pump();
    await _save();
  }

  Future<void> _save() =>
      _writing ??= _write().whenComplete(() => _writing = null);

  Future<void> _write() async {
    while (_pending != null) {
      final snapshot = _pending!;
      _pending = null;
      try {
        await _persist(snapshot);
        saveFailed.value = false;
      } on Exception {
        _pending ??= snapshot;
        saveFailed.value = true;
        return;
      }
    }
  }
}
