import 'package:zhafir/features/family/domain/family_repository.dart';

class QuizSyncState {
  const QuizSyncState({this.sending = false, this.issues = const {}});
  final bool sending;
  final Map<String, FamilyError> issues;

  // Never offer to stop retries after an ambiguous response or a temporary lock.
  bool canKeepLocal(String? id) =>
      !sending &&
      switch (issues[id]) {
        FamilyError.gradeChanged ||
        FamilyError.missing ||
        FamilyError.conflict ||
        FamilyError.tooManyAnswers ||
        FamilyError.rejectedAnswers => true,
        _ => false,
      };
}
