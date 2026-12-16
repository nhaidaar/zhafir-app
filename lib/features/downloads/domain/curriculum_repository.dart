import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/shared/models/study_path.dart';

typedef LevelPackage = ({StudyPath path, Quiz quiz});

abstract interface class CurriculumRepository {
  Future<List<StudyPath>> paths(int grade);
  Future<LevelPackage> download(String child, StudyPath path, int number);
}
