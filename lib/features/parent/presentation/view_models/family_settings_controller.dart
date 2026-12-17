import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_controller.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_controller.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_controller.dart';
import 'package:zhafir/features/progress/presentation/view_models/rewards_controller.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_controller.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_sync_controller.dart';

import 'family_settings_state.dart';

part 'family_settings_controller.g.dart';

@Riverpod(keepAlive: true)
class FamilySettingsController extends _$FamilySettingsController {
  static const _defaults = (sound: true, vibration: true, reduceMotion: false);

  @override
  FamilySettingsState build() => _defaults;

  void restore(FamilySettingsState saved) => state = saved;

  void signOut() {
    if (ref.read(downloadsProvider).pending.isNotEmpty ||
        ref.read(pendingQuizzesProvider).isNotEmpty) {
      return;
    }
    ref.read(downloadsProvider.notifier).clear();
    ref.read(profilesControllerProvider.notifier).setSignedIn(false);
  }

  void toggleSound() => state = (
    sound: !state.sound,
    vibration: state.vibration,
    reduceMotion: state.reduceMotion,
  );

  void toggleVibration() => state = (
    sound: state.sound,
    vibration: !state.vibration,
    reduceMotion: state.reduceMotion,
  );

  void toggleMotion() => state = (
    sound: state.sound,
    vibration: state.vibration,
    reduceMotion: !state.reduceMotion,
  );

  void removeChild(Object id) {
    for (final visit in ref.read(lessonVisitsProvider)) {
      if (visit.key.child != id) continue;
      ref.invalidate(lessonsProvider(visit.key));
      ref.invalidate(quizControllerProvider(visit.key));
    }
    ref.read(lessonVisitsProvider.notifier).removeChild(id);
    ref.read(quizResultsControllerProvider.notifier).removeChild(id);
    ref.read(syncedScoresProvider.notifier).removeChild(id);
    ref.invalidate(rewardSyncProvider(id));
    ref.read(rewardsControllerProvider.notifier).removeChild(id);
    ref.read(downloadsProvider.notifier).removeChild(id);
    ref.read(profilesControllerProvider.notifier).removeChild(id);
  }

  void deleteAccount() {
    for (final child in ref.read(profilesControllerProvider).profiles) {
      removeChild(child.id);
    }
    ref.read(downloadsProvider.notifier).clear();
    ref.read(profilesControllerProvider.notifier).setSignedIn(false);
    state = _defaults;
  }
}
