import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_controller.dart';
import 'package:zhafir/features/family/domain/family_repository.dart';
import 'package:zhafir/features/family/presentation/view_models/family_access.dart';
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
    return QuizSyncState.idle;
  }

  Future<void> sync() =>
      _running ??= _upload().whenComplete(() => _running = null);

  Future<void> _upload() async {
    _retry?.cancel();
    final family = ref.read(familyAccessProvider);
    if (family == null || ref.read(pendingQuizzesProvider).isEmpty) return;
    final flush = ref.read(flushSessionProvider)!;
    final skipped = <LevelKey>{};
    var retry = false;
    state = QuizSyncState.sending;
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
      } on FamilyError catch (error) {
        if (!ref.mounted) return;
        if (error == FamilyError.expired) {
          await family.leave(FamilyExit.expired);
          return;
        }
        if (error == FamilyError.offline ||
            error == FamilyError.unavailable ||
            error == FamilyError.storage ||
            error == FamilyError.limited) {
          retry = true;
          break;
        }
        // Keep a rejected result intact, but let other children sync.
        skipped.add(entry.key);
        if (error == FamilyError.locked) retry = true;
      }
    }
    if (!ref.mounted) return;
    if (ref.read(pendingQuizzesProvider).isEmpty) {
      state = QuizSyncState.idle;
    } else if (retry && !ref.read(downloadsProvider).offline) {
      state = QuizSyncState.waiting;
      _retry = Timer(const Duration(seconds: 30), sync);
    } else {
      state = QuizSyncState.blocked;
    }
  }
}
