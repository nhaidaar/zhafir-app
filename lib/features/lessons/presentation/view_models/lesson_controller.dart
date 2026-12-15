import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zhafir/shared/models/study_path.dart';

import 'lesson_state.dart';

final lessonsProvider =
    NotifierProvider.family<LessonController, LessonState, LevelKey>(
      (_) => LessonController(),
    );

NotifierProvider<LessonController, LessonState> lessonProvider(
  Adventure game,
  int number,
) => lessonsProvider(levelKey(game, number));

class LessonController extends Notifier<LessonState> {
  @override
  LessonState build() => const LessonState();

  void save({
    bool? example,
    LessonStage? stage,
    Set<int>? counted,
    bool? choosing,
    int? step,
    int? practiceMoves,
    int? materialMoves,
    bool? retry,
    bool? success,
  }) {
    state = LessonState(
      example: example ?? state.example,
      stage: stage ?? state.stage,
      counted: counted == null ? state.counted : Set.unmodifiable(counted),
      choosing: choosing ?? state.choosing,
      step: step ?? state.step,
      practiceMoves: practiceMoves ?? state.practiceMoves,
      materialMoves: materialMoves ?? state.materialMoves,
      retry: retry ?? state.retry,
      success: success ?? state.success,
    );
  }
}

final lessonVisitsProvider =
    NotifierProvider<LessonVisitsController, List<LessonVisit>>(
      LessonVisitsController.new,
    );

class LessonVisitsController extends Notifier<List<LessonVisit>> {
  @override
  List<LessonVisit> build() => const [];

  void restore(List<LessonVisit> visits) => state = visits;

  void removeChild(Object id) {
    state = state.where((visit) => visit.key.child != id).toList();
  }

  void open(Adventure game, int number) {
    final key = levelKey(game, number);
    state = [
      (key: key, path: game.path, number: number),
      for (final visit in state)
        if (visit.key != key) visit,
    ];
  }
}
