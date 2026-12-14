enum Avatar { bird, orange, sprout, earth }

enum Companion { rubi, bilu, luna }

class ChildProfile {
  ChildProfile(
    this.name,
    this.avatar,
    this.grade, [
    this.companion = Companion.rubi,
    this.pathId,
  ]);
  final String name;
  final Avatar avatar;
  final int grade;
  final Companion companion;
  final String? pathId;
}
