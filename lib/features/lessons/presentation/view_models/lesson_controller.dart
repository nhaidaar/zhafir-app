import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zhafir/shared/models/study_path.dart';

import 'lesson_state.dart';

typedef _LessonKey = (Object, int, String, String);

final _lessons =
    NotifierProvider.family<LessonController, LessonState, _LessonKey>(
      (_) => LessonController(),
    );

NotifierProvider<LessonController, LessonState> lessonProvider(
  Adventure game,
  int number,
) => _lessons((
  game.child.id,
  game.child.grade,
  game.path.id,
  game.path.levels[number - 1].id,
));

class LessonController extends Notifier<LessonState> {
  @override
  LessonState build() => const LessonState();

  void save({
    bool? example,
    bool? practice,
    Set<int>? counted,
    bool? choosing,
    bool? retry,
    bool? success,
  }) {
    state = LessonState(
      example: example ?? state.example,
      practice: practice ?? state.practice,
      counted: counted == null ? state.counted : Set.unmodifiable(counted),
      choosing: choosing ?? state.choosing,
      retry: retry ?? state.retry,
      success: success ?? state.success,
    );
  }
}
