import 'package:zhafir/shared/models/child_profile.dart';

class ProfilesState {
  ProfilesState(List<ChildProfile> profiles)
    : profiles = List.unmodifiable(profiles);
  final List<ChildProfile> profiles;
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
}
