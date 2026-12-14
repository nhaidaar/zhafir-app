import 'child_profile.dart';

typedef Level = ({String id, String title, String art, int xp});
typedef Adventure = ({ChildProfile child, StudyPath path});

typedef StudyPath = ({
  String id,
  List<int> grades,
  String subject,
  String art,
  List<Level> levels,
  ({String name, String description, String left, String right})? topic,
});
