import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zhafir/features/family/data/family_api.dart';
import 'package:zhafir/features/family/data/remote_family_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  test('staging maps for grades 1–6 load with bundled artwork', () async {
    expect(appFlavor, 'staging');
    final api = FamilyApi('https://api.zhafir-staging.naufal.work');
    addTearDown(api.close);
    final repository = RemoteFamilyRepository(api);
    for (var grade = 1; grade <= 6; grade++) {
      final paths = await repository.paths(grade);
      expect(paths, isNotEmpty, reason: 'Grade $grade');
      for (final path in paths) {
        expect(path.grades, [grade]);
        expect(path.levels, isNotEmpty);
      }
    }
  }, timeout: const Timeout(Duration(minutes: 2)));
}
