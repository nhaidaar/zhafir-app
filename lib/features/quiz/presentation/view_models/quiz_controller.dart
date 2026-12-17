import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zhafir/shared/models/study_path.dart';

import '../../domain/quiz.dart';
import '../../domain/quiz_attempt.dart';
import '../../domain/quiz_history.dart';
import 'quiz_state.dart';

part 'quiz_controller.g.dart';

final syncedScoresProvider =
    NotifierProvider<SyncedScoresController, LevelScores>(
      SyncedScoresController.new,
    );

class SyncedScoresController extends Notifier<LevelScores> {
  @override
  LevelScores build() => const {};
  void restore(LevelScores scores) => state = Map.unmodifiable(scores);
  void removeChild(Object id) =>
      state = {...state}..removeWhere((key, _) => key.child == id);
}

final levelScoresProvider = Provider(
  (ref) => ref
      .watch(quizResultsControllerProvider)
      .bestScores(ref.watch(syncedScoresProvider)),
);

final quizClockProvider = Provider<Stopwatch Function()>((_) => Stopwatch.new);

// Snapshot the result once per visit so a new attempt can still celebrate.
final quizReviewOnEntryProvider = Provider.autoDispose
    .family<QuizAttempt?, LevelKey>((ref, key) {
      final saved = ref.read(quizControllerProvider(key));
      return saved?.phase == QuizPhase.review ? saved?.attempt : null;
    });

@Riverpod(keepAlive: true)
class QuizController extends _$QuizController {
  late Stopwatch _clock;
  late Duration _budget;
  Duration get remaining => _budget - _clock.elapsed;
  late StudyPath _path;
  late int _level;
  Timer? _tick;
  AppLifecycleListener? _lifecycle;

  @override
  QuizState? build(LevelKey key) {
    _clock = ref.read(quizClockProvider)();
    ref.onDispose(_stop);
    return null;
  }

  void start(Quiz quiz, StudyPath path, int level) {
    if (state != null) return;
    restore(
      QuizState(QuizAttempt.start(quiz), secondsLeft: quiz.seconds ?? 0),
      path,
      level,
      Duration(seconds: quiz.seconds ?? 0),
    );
  }

  void restore(
    QuizState saved,
    StudyPath path,
    int level,
    Duration remainingTime,
  ) {
    _path = path;
    _level = level;
    _budget = remainingTime;
    _clock.reset();
    state = saved;
    if (saved.timedRound &&
        saved.secondsLeft > 0 &&
        saved.phase != QuizPhase.review) {
      _lifecycle = AppLifecycleListener(
        onStateChange: (status) {
          if (status == AppLifecycleState.resumed) {
            _run();
          } else if (_clock.isRunning) {
            _freeze();
            // Persist the fractional second left when the app leaves the foreground.
            state = state!.copyWith();
          }
        },
      );
      _run();
    }
  }

  void _freeze() {
    _clock.stop();
    _tick?.cancel();
  }

  void _stop() {
    _freeze();
    _lifecycle?.dispose();
    _lifecycle = null;
  }

  void _run() {
    if (state!.paused ||
        state!.phase != QuizPhase.question ||
        state!.secondsLeft == 0) {
      return;
    }
    _clock.start();
    _updateTime();
  }

  // Use elapsed foreground time, including fractions of a second across pauses.
  void _updateTime() {
    if (!_clock.isRunning) return;
    _tick?.cancel();
    final current = state!;
    final left = remaining;
    if (left <= Duration.zero) {
      _stop();
      state = current.copyWith(phase: QuizPhase.timeout, secondsLeft: 0);
      return;
    }
    final display =
        (left.inMicroseconds - 1) ~/ Duration.microsecondsPerSecond + 1;
    if (display != current.secondsLeft) {
      state = current.copyWith(secondsLeft: display);
    }
    _tick = Timer(left - Duration(seconds: display - 1), _updateTime);
  }

  void pause() {
    _updateTime();
    if (state!.phase == QuizPhase.timeout) return;
    _freeze();
    state = state!.copyWith(paused: true);
  }

  void resume() {
    state = state!.copyWith(paused: false);
    _run();
  }

  void hint() {
    _updateTime();
    if (state!.phase != QuizPhase.question || !state!.attempt.quiz.hints) {
      return;
    }
    _freeze();
    state = state!.copyWith(phase: QuizPhase.hint, usedHint: true);
  }

  void closeHint() {
    state = state!.copyWith(phase: QuizPhase.question);
    _run();
  }

  void finishUntimed() {
    if (state!.phase == QuizPhase.timeout) {
      state = state!.copyWith(phase: QuizPhase.question);
    }
  }

  void change(List<String> value) {
    final current = state!;
    if (current.paused || current.phase != QuizPhase.question) return;
    state = current.copyWith(draft: List.unmodifiable(value));
  }

  int? _elapsedMs(QuizState current) {
    final seconds = current.attempt.quiz.seconds;
    if (seconds == null) return null;
    if (!current.timedRound) return current.attempt.answers.last.elapsedMs;
    final deadline = Duration(seconds: seconds);
    if (current.secondsLeft == 0) return deadline.inMilliseconds;
    return (deadline - remaining).inMilliseconds.clamp(
      0,
      deadline.inMilliseconds - 1,
    );
  }

  void submit() {
    _updateTime();
    final current = state!;
    if (current.paused || current.phase != QuizPhase.question) return;
    final attempt = current.attempt.submit(
      current.draft,
      usedHint: current.usedHint,
      onTime: !current.timedRound || current.secondsLeft > 0,
      elapsedMs: _elapsedMs(current),
    );
    if (attempt == current.attempt) return;
    if (attempt.passed) {
      ref
          .read(quizResultsControllerProvider.notifier)
          .record(key, attempt, _path, _level);
    }
    if (current.timedRound) {
      if (attempt.pending.isEmpty) _stop();
      state = QuizState(
        attempt,
        secondsLeft: current.secondsLeft,
        phase: attempt.pending.isEmpty ? QuizPhase.review : QuizPhase.question,
      );
    } else {
      state = QuizState(attempt, phase: QuizPhase.feedback);
    }
  }

  void retry() {
    final current = state!;
    if (current.phase == QuizPhase.review && !current.attempt.passed) {
      state = QuizState(current.attempt.retry());
    }
  }

  void replay() {
    if (state?.phase == QuizPhase.review && state!.attempt.passed) state = null;
  }

  void next() {
    final attempt = state!.attempt;
    state = QuizState(
      attempt,
      phase: attempt.pending.isEmpty ? QuizPhase.review : QuizPhase.question,
    );
  }
}

@Riverpod(keepAlive: true)
class QuizResultsController extends _$QuizResultsController {
  @override
  QuizHistory build() => const [];

  void restore(QuizHistory history) => state = history;

  void removeChild(Object id) {
    state = state.where((entry) => entry.key.child != id).toList();
  }

  void keepLocal(CompletedQuiz entry) {
    final index = state.indexOf(entry);
    if (index < 0 || entry.pendingId == null) return;
    final updated = [...state];
    final synced = ref.read(syncedScoresProvider)[entry.key];
    QuizResult? previous;
    for (final (i, item) in state.indexed) {
      if (item.key != entry.key || item.localOnly) continue;
      if (i < index) {
        previous = item.result;
        continue;
      }
      // Replays may have earned less because this provisional score existed.
      final result = i == index
          ? item.result
          : item.result.attempt.finish(
              item.path.levels[item.level - 1].xp,
              previous: previous,
              synced: synced,
            );
      updated[i] = (
        key: item.key,
        completedDay: item.completedDay,
        path: item.path,
        level: item.level,
        attemptNumber: item.attemptNumber,
        pendingId: i == index ? null : item.pendingId,
        receiptId: item.receiptId,
        localOnly: i == index,
        result: result,
      );
      if (i != index) previous = result;
    }
    final quiz = quizControllerProvider(entry.key);
    if (ref.read(quiz)?.attempt == entry.result.attempt) ref.invalidate(quiz);
    state = updated;
  }

  void confirm(CompletedQuiz entry, QuizReceipt receipt) {
    final index = state.indexOf(entry);
    if (index < 0 || entry.pendingId == null) return;
    final updated = [...state];
    var best = receipt.levelXp;
    // A different device may already have earned some of the provisional XP.
    for (var i = index; i < updated.length; i++) {
      final item = updated[i];
      if (item.key != entry.key || item.localOnly) continue;
      final result = item.result;
      final earned = i == index
          ? receipt.earnedXp
          : max(0, result.bestXp - best);
      best = max(best, result.bestXp);
      updated[i] = (
        key: item.key,
        completedDay: item.completedDay,
        path: item.path,
        level: item.level,
        attemptNumber: item.attemptNumber,
        pendingId: i == index ? null : item.pendingId,
        receiptId: i == index ? entry.pendingId : item.receiptId,
        localOnly: false,
        result: (
          attempt: result.attempt,
          stars: result.stars,
          bestStars: result.bestStars,
          earned: min(earned, result.earned),
          bestXp: best,
        ),
      );
    }
    state = updated;
  }

  void record(LevelKey key, QuizAttempt attempt, StudyPath path, int level) {
    final history = state.where((entry) => entry.key == key);
    if (history.any((entry) => entry.result.attempt == attempt)) return;
    final result = attempt.finish(
      path.levels[level - 1].xp,
      previous: history.where((entry) => !entry.localOnly).lastOrNull?.result,
      synced: ref.read(syncedScoresProvider)[key],
    );
    state = [
      ...state,
      (
        key: key,
        path: path,
        level: level,
        attemptNumber: history.length + 1,
        completedDay: quizDay(DateTime.now()),
        localOnly: false,
        pendingId: path.revision > 0 ? newAttemptId() : null,
        receiptId: null,
        result: result,
      ),
    ];
  }
}
