import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_controller.dart';
import 'package:zhafir/features/family/domain/family_repository.dart';
import 'package:zhafir/features/family/presentation/view_models/family_access.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';

final quizSummariesProvider = FutureProvider.autoDispose
    .family<List<QuizSummary>, Object>((ref, child) async {
      final family = ref.watch(familyAccessProvider);
      if (family == null) return const [];
      if (ref.watch(downloadsProvider.select((state) => state.offline))) {
        throw FamilyError.offline;
      }
      try {
        return await family.repository.history(child as String);
      } on FamilyError catch (error) {
        if (error == FamilyError.expired && ref.mounted) {
          await family.leave(FamilyExit.expired);
        }
        rethrow;
      }
    }, retry: (_, _) => null);
