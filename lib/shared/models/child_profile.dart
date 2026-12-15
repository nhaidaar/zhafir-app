import 'dart:convert';
import 'dart:math';

enum Avatar { bird, orange, sprout, earth }

enum Companion { rubi, bilu, luna }

class ChildProfile {
  ChildProfile(
    this.name,
    this.avatar,
    this.grade, [
    this.companion = Companion.rubi,
    this.pathId,
    Object? id,
  ]) : id = id ?? _newId();
  static String _newId() {
    final random = Random.secure();
    return base64Url.encode(List.generate(16, (_) => random.nextInt(256)));
  }

  final Object id;
  final String name;
  final Avatar avatar;
  final int grade;
  final Companion companion;
  final String? pathId;
}
