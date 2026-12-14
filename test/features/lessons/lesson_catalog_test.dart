import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'every level has illustrated material and a valid practice answer',
    () async {
      final catalog = await loadSubjectCatalog(rootBundle);
      final assets = await AssetManifest.loadFromAssetBundle(rootBundle);
      final levels = catalog.expand((path) => path.levels);
      expect(levels.map((level) => level.id).toSet(), hasLength(33));
      for (final level in levels) {
        final lesson = level.lesson;
        for (final text in [
          lesson.material,
          lesson.example,
          lesson.prompt,
          lesson.explanation,
        ]) {
          expect(text.trim(), isNotEmpty, reason: level.id);
        }
        expect(lesson.artwork, isNotEmpty);
        for (final key in lesson.artwork) {
          expect(assets.listAssets(), contains('assets/$key.svg'));
        }
        expect(lesson.choices.toSet(), hasLength(2));
        expect(lesson.choices[lesson.correctIndex], isNotEmpty);
      }
      final oranges = levels
          .firstWhere((level) => level.id == 'b-mtk-1')
          .lesson;
      expect((oranges.groups, oranges.perGroup), (3, 2));
      expect(oranges.choices[oranges.correctIndex], '6 jeruk');
    },
  );
}
