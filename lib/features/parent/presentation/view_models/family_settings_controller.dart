import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'family_settings_state.dart';

part 'family_settings_controller.g.dart';

@Riverpod(keepAlive: true)
class FamilySettingsController extends _$FamilySettingsController {
  @override
  FamilySettingsState build() => (sound: true, reduceMotion: false);

  void toggleSound() =>
      state = (sound: !state.sound, reduceMotion: state.reduceMotion);

  void toggleMotion() =>
      state = (sound: state.sound, reduceMotion: !state.reduceMotion);
}
