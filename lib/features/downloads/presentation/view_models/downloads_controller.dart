import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zhafir/features/family/presentation/view_models/family_access.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/shared/models/study_path.dart';

import 'downloads_state.dart';

final downloadsProvider = NotifierProvider<DownloadsController, DownloadsState>(
  DownloadsController.new,
);

class DownloadsController extends Notifier<DownloadsState> {
  @override
  DownloadsState build() {
    ref.onDispose(() => _sync?.cancel());
    return const DownloadsState([]);
  }

  Timer? _sync;

  void restore(DownloadsState saved) {
    if (ref.read(familyAccessProvider) != null) {
      state = DownloadsState(saved.saved, offline: saved.offline);
      return;
    }
    state = saved;
    if (!saved.offline && saved.pending.isNotEmpty) _syncPending();
  }

  void markProgress(Object child) {
    if (ref.read(familyAccessProvider) != null ||
        !state.offline ||
        state.pending.contains(child)) {
      return;
    }
    state = DownloadsState(
      state.saved,
      offline: true,
      pending: {...state.pending, child},
    );
  }

  void toggleConnection() {
    _sync?.cancel();
    if (state.offline && ref.read(familyAccessProvider) != null) {
      state = DownloadsState(state.saved);
    } else if (state.offline) {
      _syncPending();
    } else {
      state = DownloadsState(
        state.saved,
        pending: state.pending,
        offline: true,
      );
    }
  }

  void _syncPending() {
    state = DownloadsState(state.saved, pending: state.pending, syncing: true);
    _sync = Timer(
      const Duration(seconds: 2),
      () => state = DownloadsState(state.saved),
    );
  }

  void clear() {
    _sync?.cancel();
    state = DownloadsState(const [], offline: state.offline);
  }

  void removeChild(Object id) {
    state = DownloadsState(
      state.saved.where((level) => level.childId != id).toList(),
      pending: {...state.pending}..remove(id),
      offline: state.offline,
      syncing: state.syncing,
    );
  }

  void remove(SavedLevel item) {
    state = DownloadsState(
      [...state.saved]..remove(item),
      pending: state.pending,
      offline: state.offline,
      syncing: state.syncing,
    );
  }

  void save(Adventure game, int number, {Quiz? quiz}) {
    if (state.offline ||
        state.containsLevel(game, number) ||
        (quiz == null && state.freeMB(game.child) < 4)) {
      return;
    }
    state = DownloadsState(
      [
        ...state.saved,
        (
          childId: game.child.id,
          grade: game.child.grade,
          path: game.path,
          number: number,
          quiz: quiz,
        ),
      ],
      syncing: state.syncing,
      pending: state.pending,
    );
  }
}
