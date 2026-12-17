import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zhafir/features/downloads/data/curriculum_codec.dart';
import 'package:zhafir/features/family/domain/family_repository.dart';
import 'package:zhafir/features/quiz/data/quiz_catalog.dart';
import 'package:zhafir/features/quiz/data/saved_attempt.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a package cannot depend on artwork missing from the app', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    requireArtwork(manifest, ['levels/kebun-jeruk', 'subjects/sempoa']);
    expect(
      () => requireArtwork(manifest, ['subjects/not-installed']),
      throwsA(FamilyError.unsupported),
    );
  });

  test('download rejects a stale revision, missing lesson, invalid practice and unknown schema', () async {
    final original = (await loadSubjectCatalog(rootBundle)).first.levels.first;
    final row = {
      'id': original.id,
      'title': original.title,
      'position': 1,
      'art': original.art,
      'xp': original.xp,
    };
    final map = {
      'pathId': 'math',
      'grade': 1,
      'revision': 2,
      'subject': {'name': 'Matematika', 'art': 'sempoa'},
      'levels': [row],
    };
    final path = readPath(map, 1);
    final lesson = saveLesson(original.lesson!);
    final bank = saveQuiz((await loadQuizCatalog(rootBundle))[original.id]!);
    final data = {
      ...map,
      ...row,
      'schemaVersion': 1,
      'lesson': lesson,
      'quiz': bank,
    };
    expect(
      readPackage(data, path, 1).path.levels.single.lesson!.material,
      original.lesson!.material,
    );
    for (final change in [
      {'coins': 0},
      {'grade': 2},
      {'revision': 1},
      {'id': 'other'},
      {'lesson': null},
      {
        'lesson': {...lesson, 'correctIndex': -1},
      },
      {
        'lesson': {
          ...lesson,
          'pattern': [-1],
        },
      },
      {
        'quiz': {...bank, 'questions': []},
      },
    ]) {
      expect(
        () => readPackage({...data, ...change}, path, 1),
        throwsA(FamilyError.invalidData),
        reason: change.keys.single,
      );
    }
    expect(
      () => readPackage({...data, 'schemaVersion': 2}, path, 1),
      throwsA(FamilyError.unsupported),
    );
  });
}
