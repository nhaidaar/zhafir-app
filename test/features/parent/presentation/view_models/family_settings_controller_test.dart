import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_controller.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_controller.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_state.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_controller.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_state.dart';
import 'package:zhafir/features/parent/presentation/view_models/family_settings_controller.dart';
import 'package:zhafir/features/quiz/data/quiz_catalog.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_controller.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';
import 'package:zhafir/shared/models/study_path.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'removal clears every grade and leaves a sibling with the same name intact',
    () async {
      final path = (await loadSubjectCatalog(rootBundle))
          .firstWhere((p) => p.id == 'b-bhs');
      final bank = (await loadQuizCatalog(rootBundle))[path.levels.first.id]!;
      final quiz = Quiz(
        questions: bank.questions,
        count: 1,
        shuffle: false,
        seconds: 90,
      );
      final scope = ProviderContainer.test();
      final profiles = scope.read(profilesControllerProvider.notifier);
      final first = scope.read(profilesControllerProvider).profiles.first;
      final sibling = ProfileDraft()
        ..name = first.name
        ..grade = first.grade;
      profiles.save(sibling);
      final nextGrade = ProfileDraft(first)..grade = 4;
      profiles.save(nextGrade);
      final settings = scope.read(familySettingsControllerProvider.notifier);
      settings.toggleSound();

      LevelKey study(Adventure game, {bool finish = true}) {
        final key = levelKey(game, 1);
        scope.read(downloadsProvider.notifier).save(game, 1);
        scope.read(lessonVisitsProvider.notifier).open(game, 1);
        scope.read(lessonsProvider(key).notifier).save(stage: LessonStage.quiz);
        final controller = scope.read(quizControllerProvider(key).notifier)
          ..start(quiz, path, 1)
          ..change(quiz.questions.first.answers);
        if (finish) controller.submit();
        return key;
      }

      final original = study((child: first, path: path));
      final pending = study((
        child: nextGrade.saved!,
        path: path,
      ), finish: false);
      final other = study((child: sibling.saved!, path: path));
      expect(scope.read(quizResultsControllerProvider), hasLength(2));
      expect(scope.read(quizControllerProvider(pending))!.draft, isNotEmpty);
      settings.removeChild(first.id);

      expect(scope.read(profilesControllerProvider).find(first.id), isNull);
      for (final key in [original, pending]) {
        expect(scope.read(quizControllerProvider(key)), isNull);
        expect(scope.read(lessonsProvider(key)).stage, LessonStage.material);
      }
      expect(scope.read(downloadsProvider).saved.single.childId, other.child);
      expect(scope.read(lessonVisitsProvider).single.key, other);
      expect(scope.read(quizResultsControllerProvider).single.key, other);
      expect(scope.read(quizControllerProvider(other))!.attempt.passed, isTrue);
      expect(scope.read(lessonsProvider(other)).stage, LessonStage.quiz);
      expect(scope.read(familySettingsControllerProvider).sound, isFalse);

      settings.deleteAccount();
      expect(scope.read(profilesControllerProvider).profiles, isEmpty);
      expect(scope.read(downloadsProvider).saved, isEmpty);
      expect(scope.read(lessonVisitsProvider), isEmpty);
      expect(scope.read(quizResultsControllerProvider), isEmpty);
      expect(scope.read(quizControllerProvider(other)), isNull);
      expect(scope.read(familySettingsControllerProvider).sound, isTrue);
    },
  );
}
