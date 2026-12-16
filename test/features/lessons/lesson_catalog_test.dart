import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'a follow-up must have distinct answers and a valid answer key',
    () async {
      for (final change in [
        {
          'choices': ['6 jeruk', '8 jeruk', '6 jeruk'],
        },
        {'correctIndex': 2},
      ]) {
        await expectLater(
          loadSubjectCatalog(_InvalidStep(change)),
          throwsFormatException,
        );
      }
    },
  );

  test(
    'every level has illustrated material and a valid practice answer',
    () async {
      final catalog = await loadSubjectCatalog(rootBundle);
      final assets = await AssetManifest.loadFromAssetBundle(rootBundle);
      final levels = catalog.expand((path) => path.levels);
      expect(levels.map((level) => level.id).toSet(), hasLength(33));
      for (final level in levels) {
        final lesson = level.lesson!;
        for (final text in [
          lesson.material,
          lesson.example,
          for (final step in lesson.practice) ...[
            step.prompt,
            step.explanation,
            step.hint,
          ],
        ]) {
          expect(text.trim(), isNotEmpty, reason: level.id);
        }
        expect(lesson.artwork, isNotEmpty);
        for (final key in lesson.artwork) {
          expect(assets.listAssets(), contains('assets/$key.svg'));
        }
        for (final step in lesson.practice) {
          expect(step.choices.toSet(), hasLength(2));
          expect(step.choices[step.correctIndex], isNotEmpty);
        }
      }
      final oranges = levels
          .firstWhere((level) => level.id == 'b-mtk-1')
          .lesson!;
      expect((oranges.groups, oranges.perGroup), (3, 2));
      expect(
        oranges.practice.first.choices[oranges.practice.first.correctIndex],
        '6 jeruk',
      );
    },
  );
}

class _InvalidStep extends CachingAssetBundle {
  _InvalidStep(this.change);
  final Map<String, Object> change;
  @override
  Future<ByteData> load(String key) async {
    final paths = jsonDecode(await rootBundle.loadString(key)) as List;
    final math = paths.firstWhere((row) => row['levels'][0]['id'] == 'b-mtk-1');
    math['levels'][0]['lesson']['followUps'][0].addAll(change);
    return ByteData.sublistView(utf8.encode(jsonEncode(paths)));
  }
}
