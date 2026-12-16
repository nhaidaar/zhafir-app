import 'package:zhafir/shared/models/child_profile.dart';

class ProfilesState {
  ProfilesState(List<ChildProfile> profiles, {this.signedIn = false})
    : profiles = List.unmodifiable(profiles);
  final List<ChildProfile> profiles;
  final bool signedIn;

  ChildProfile? find(Object id) =>
      profiles.where((profile) => profile.id == id).firstOrNull;
}

class ProfileDraft {
  ProfileDraft([this.saved])
    : name = saved?.name ?? '',
      avatar = saved?.avatar ?? Avatar.bird,
      grade = saved?.grade ?? 1,
      companion = saved?.companion ?? Companion.rubi;

  ChildProfile? saved;
  String name;
  Avatar avatar;
  int grade;
  Companion companion;

  ChildProfile toProfile({String? pathId}) => ChildProfile(
    name,
    avatar,
    grade,
    companion,
    pathId ?? (grade == saved?.grade ? saved?.pathId : null),
    saved?.id,
  );
}
