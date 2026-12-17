import 'package:zhafir/features/progress/domain/rewards.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';

enum FamilyError implements Exception {
  offline,
  expired,
  invalidCode,
  forbidden,
  limited,
  locked,
  gradeChanged,
  tooManyAnswers,
  rejectedAnswers,
  conflict,
  unsupported,
  storage,
  unavailable,
  invalidData,
  missing,
}

typedef Family = ({
  bool pinSet,
  List<ChildProfile> children,
  LevelScores scores,
});

abstract interface class FamilyRepository {
  Future<Rewards> rewards(String child, {Purchase? purchase});
  Future<List<QuizSummary>> history(String child);
  Future<QuizReceipt> submitQuiz(CompletedQuiz entry);
  Future<void> requestCode(String email);
  Future<Family> signIn(String email, String code);
  Future<void> verifyPin(String pin);
  Future<void> setPin(String pin, {String? code});
  Future<void> confirmationCode();
  Future<ChildProfile> add(ChildProfile profile, String pin);
  Future<void> edit(ChildProfile original, ChildProfile updated, String pin);
  Future<void> withdraw(String id, String code);
  Future<void> deleteAccount(String code);
  Future<void> signOut();
}
