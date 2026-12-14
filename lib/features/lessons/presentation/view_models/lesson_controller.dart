import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zhafir/shared/models/study_path.dart';

import 'lesson_state.dart';

final _lessons =
    NotifierProvider.family<LessonController, LessonState, LevelKey>(
      (_) => LessonController(),
    );

NotifierProvider<LessonController, LessonState> lessonProvider(
  Adventure game,
  int number,
) => _lessons(levelKey(game, number));

class LessonController extends Notifier<LessonState> {
  @override
  LessonState build() => const LessonState();

  void save({
    bool? example,
    LessonStage? stage,
    Set<int>? counted,
    bool? choosing,
    bool? retry,
    bool? success,
  }) {
    state = LessonState(
      example: example ?? state.example,
      stage: stage ?? state.stage,
      counted: counted == null ? state.counted : Set.unmodifiable(counted),
      choosing: choosing ?? state.choosing,
      retry: retry ?? state.retry,
      success: success ?? state.success,
    );
  }
}
