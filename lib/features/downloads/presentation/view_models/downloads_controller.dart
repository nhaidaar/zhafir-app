import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  void toggleConnection() {
    _sync?.cancel();
    state = DownloadsState(
      state.saved,
      offline: !state.offline,
      syncing: state.offline,
    );
    if (state.syncing) {
      _sync = Timer(
        const Duration(seconds: 2),
        () => state = DownloadsState(state.saved),
      );
    }
  }

  void clear() {
    _sync?.cancel();
    state = DownloadsState(const [], offline: state.offline);
  }

  void removeChild(Object id) {
    state = DownloadsState(
      state.saved.where((level) => level.childId != id).toList(),
      offline: state.offline,
      syncing: state.syncing,
    );
  }

  void remove(SavedLevel item) {
    state = DownloadsState(
      [...state.saved]..remove(item),
      offline: state.offline,
      syncing: state.syncing,
    );
  }

  void save(Adventure game, int number) {
    if (state.offline ||
        state.containsLevel(game, number) ||
        state.freeMB(game.child) < 4) {
      return;
    }
    state = DownloadsState([
      ...state.saved,
      (
        childId: game.child.id,
        grade: game.child.grade,
        path: game.path,
        number: number,
      ),
    ], syncing: state.syncing);
  }
}
