import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_controller.dart';
import 'package:zhafir/features/family/domain/family_repository.dart';
import 'package:zhafir/features/family/presentation/view_models/family_access.dart';
import 'package:zhafir/features/progress/presentation/view_models/rewards_controller.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/shared/models/study_path.dart';

import 'quiz_controller.dart';
import 'quiz_sync_state.dart';

final pendingQuizzesProvider = Provider(
  (ref) => ref
      .watch(quizResultsControllerProvider)
      .where((entry) => entry.pendingId != null)
      .toList(),
);

final quizSyncProvider = NotifierProvider<QuizSyncController, QuizSyncState>(
  QuizSyncController.new,
);

class QuizSyncController extends Notifier<QuizSyncState> {
  Timer? _retry;
  Future<void>? _running;

  @override
  QuizSyncState build() {
    ref.onDispose(() => _retry?.cancel());
    return const QuizSyncState();
  }

  Future<void> onReconnect() async {
    // The old connection may still be timing out when a new one appears.
    await _running;
    if (!ref.mounted || ref.read(downloadsProvider).offline) return;
    if (state.issues.containsValue(FamilyError.offline) ||
        state.issues.containsValue(FamilyError.unavailable)) {
      await sync();
    }
  }

  Future<void> sync() {
    if (_retry?.isActive == true &&
        state.issues.containsValue(FamilyError.limited)) {
      return Future.value();
    }
    return _running ??= _upload().whenComplete(() => _running = null);
  }

  Future<void> keepLocal(CompletedQuiz entry) async {
    if (!state.canKeepLocal(entry.pendingId) ||
        !ref.read(pendingQuizzesProvider).contains(entry)) {
      return;
    }
    ref.read(quizResultsControllerProvider.notifier).keepLocal(entry);
    await sync();
  }

  Future<void> _upload() async {
    _retry?.cancel();
    final family = ref.read(familyAccessProvider);
    if (family == null || ref.read(pendingQuizzesProvider).isEmpty) {
      state = const QuizSyncState();
      return;
    }
    final flush = ref.read(flushSessionProvider)!;
    final skipped = <LevelKey>{};
    var retry = false;
    final issues = <String, FamilyError>{};
    state = const QuizSyncState(sending: true);
    while (ref.mounted && !ref.read(downloadsProvider).offline) {
      final entry = ref
          .read(pendingQuizzesProvider)
          .where((item) => !skipped.contains(item.key))
          .firstOrNull;
      if (entry == null) break;
      try {
        // A retry after a crash must send the same attempt ID and answers.
        await flush();
        if (!ref.mounted || ref.read(downloadsProvider).offline) break;
        if (!ref.read(pendingQuizzesProvider).contains(entry)) continue;
        final receipt = await family.repository.submitQuiz(entry);
        if (!ref.mounted) return;
        ref
            .read(quizResultsControllerProvider.notifier)
            .confirm(entry, receipt);
        await flush();
        if (!ref.mounted) return;
        // Refresh independently so a failed balance read never retries a confirmed quiz.
        ref.invalidate(rewardSyncProvider(entry.key.child));
        ref.read(rewardSyncProvider(entry.key.child));
      } on FamilyError catch (error) {
        if (!ref.mounted) return;
        if (error == FamilyError.expired) {
          await family.leave(FamilyExit.expired);
          return;
        }
        issues[entry.pendingId!] = error;
        if (error == FamilyError.offline ||
            error == FamilyError.unavailable ||
            error == FamilyError.storage ||
            error == FamilyError.limited) {
          retry = true;
          break;
        }
        // Keep a rejected result intact, but let other children sync.
        skipped.add(entry.key);
        if (error == FamilyError.locked || error == FamilyError.invalidData) {
          retry = true;
        }
      }
    }
    if (!ref.mounted) return;
    state = QuizSyncState(issues: issues);
    if (retry &&
        ref.read(pendingQuizzesProvider).isNotEmpty &&
        !ref.read(downloadsProvider).offline) {
      _retry = Timer(const Duration(seconds: 30), sync);
    }
  }
}
