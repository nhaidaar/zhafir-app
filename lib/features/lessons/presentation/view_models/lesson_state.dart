import 'package:zhafir/shared/models/study_path.dart';

typedef LessonVisit = ({LevelKey key, StudyPath path, int number});

enum LessonStage {
  material('Materi'),
  practice('Latihan'),
  quiz('Kuis');

  const LessonStage(this.label);
  final String label;
}

class LessonState {
  const LessonState({
    this.example = false,
    this.stage = LessonStage.material,
    this.counted = const {},
    this.choosing = false,
    this.retry = false,
    this.success = false,
  });

  final bool example;
  final LessonStage stage;
  final Set<int> counted;
  final bool choosing;
  final bool retry;
  final bool success;
}
