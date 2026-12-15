import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_controller.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_state.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_controller.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_state.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_controller.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_state.dart';
import 'package:zhafir/features/parent/presentation/view_models/family_settings_controller.dart';
import 'package:zhafir/features/quiz/data/saved_attempt.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_controller.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_state.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';

typedef _Json = Map<String, dynamic>;

final _history = Provider(
  (ref) => [
    for (final entry in ref.watch(quizResultsControllerProvider))
      {
        ..._key(entry.key),
        'attempt': saveAttempt(entry.result.attempt),
        'earned': entry.result.earned,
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
  return {
    'version': 1,
    'downloads': [
      for (final item in downloads.saved)
        _key((
          child: item.childId,
          grade: item.grade,
          path: item.path.id,
          level: item.path.levels[item.number - 1].id,
        )),
    ],
    'pending': downloads.pending.toList(),
    'offline': downloads.offline,
    'history': ref.watch(_history),
    'visits': [
      for (final visit in visits)
        {
          ..._key(visit.key),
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
        },
    ],
    'sound': preferences.sound,
    'reduceMotion': preferences.reduceMotion,
  };
});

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
  LocalSession._(this._file);
  final File _file;
  final container = ProviderContainer();
  final saveFailed = ValueNotifier(false);
  Future<void>? _writing;
  _Json? _pending;

  static Future<LocalSession> open(File file, List<StudyPath> paths) async {
    final session = LocalSession._(file);
    try {
      if (await file.exists()) {
        session._restore(jsonDecode(await file.readAsString()) as _Json, paths);
      }
      session.container.listen(_snapshot, (_, next) {
        session._pending = next;
        session._save();
      });
      return session;
    } catch (_) {
      session.container.dispose();
      rethrow;
    }
  }

  void _restore(_Json data, List<StudyPath> paths) {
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
    LessonVisit visit(_Json row) {
      final child = profiles.singleWhere((p) => p.id == row['child']);
      final int grade = row['grade'];
      final path = paths.singleWhere(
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

    final saved = [for (final row in data['downloads'] as List) visit(row)];
    final pending = Set<Object>.from(data['pending']);
    if (!pending.every((id) => profiles.any((p) => p.id == id))) {
      throw const FormatException('Unknown child');
    }
    container
        .read(downloadsProvider.notifier)
        .restore(
          DownloadsState(
            [
              for (final v in saved)
                (
                  childId: v.key.child,
                  grade: v.key.grade,
                  path: v.path,
                  number: v.number,
                ),
            ],
            pending: pending,
            offline: data['offline'],
          ),
        );
    final history = <CompletedQuiz>[];
    for (final row in (data['history'] as List).cast<_Json>()) {
      final v = visit(row);
      final attempt = loadAttempt(row['attempt']);
      final previous = history.forLevel(v.key);
      final prior = previous.lastOrNull;
      final int earned = row['earned'];
      if (earned < 0) throw const FormatException('Invalid reward');
      final result = attempt.finish(
        v.path.levels[v.number - 1].xp,
        previous: prior,
      );
      history.add((
        key: v.key,
        path: v.path,
        level: v.number,
        attemptNumber: previous.length + 1,
        result: (
          attempt: attempt,
          stars: result.stars,
          bestStars: result.bestStars,
          earned: earned,
          bestXp: (prior?.bestXp ?? 0) + earned,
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
      final lesson = v.path.levels[v.number - 1].lesson;
      final int step = row['step'];
      if (step < 0 || step >= lesson.practice.length) {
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
      reduceMotion: data['reduceMotion'] as bool,
    ));
  }

  Future<void> flush() async {
    await container.pump();
    await _save();
  }

  Future<void> _save() =>
      _writing ??= _write().whenComplete(() => _writing = null);

  Future<void> _write() async {
    final tmp = File('${_file.path}.tmp');
    while (_pending != null) {
      final snapshot = _pending!;
      _pending = null;
      try {
        await tmp.writeAsString(jsonEncode(snapshot), flush: true);
        await tmp.rename(_file.path);
        saveFailed.value = false;
      } on FileSystemException {
        _pending ??= snapshot;
        saveFailed.value = true;
        return;
      }
    }
  }
}
