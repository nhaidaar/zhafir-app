import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zhafir/shared/models/child_profile.dart';

import 'profiles_state.dart';

part 'profiles_controller.g.dart';

@Riverpod(keepAlive: true)
class ProfilesController extends _$ProfilesController {
  @override
  ProfilesState build() => ProfilesState([
    ChildProfile('Dara', Avatar.bird, 3),
    ChildProfile('Bima', Avatar.orange, 1),
  ]);

  void removeChild(Object id) {
    state = ProfilesState(state.profiles.where((p) => p.id != id).toList());
  }

  void save(ProfileDraft draft, {String? pathId}) {
    final previous = draft.saved;
    final next = ChildProfile(
      draft.name,
      draft.avatar,
      draft.grade,
      draft.companion,
      pathId ?? previous?.pathId,
      previous?.id,
    );
    draft.saved = next;
    state = ProfilesState([
      for (final profile in state.profiles)
        profile == previous ? next : profile,
      if (previous == null) next,
    ]);
  }
}
