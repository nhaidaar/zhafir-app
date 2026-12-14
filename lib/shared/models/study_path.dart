import 'child_profile.dart';

class Lesson {
  const Lesson({
    required this.material,
    required this.example,
    required this.artwork,
    required this.prompt,
    required this.choices,
    required this.correctIndex,
    required this.explanation,
    this.pattern = const [],
    this.groups = 0,
    this.perGroup = 0,
  });

  final String material;
  final String example;
  final List<String> artwork;
  final String prompt;
  final List<String> choices;
  final int correctIndex;
  final String explanation;
  final List<int> pattern;
  final int groups;
  final int perGroup;
}

typedef Level = ({String id, String title, String art, int xp, Lesson lesson});
typedef Adventure = ({ChildProfile child, StudyPath path});

typedef StudyPath = ({
  String id,
  List<int> grades,
  String subject,
  String art,
  List<Level> levels,
  ({String name, String description, String left, String right})? topic,
});
