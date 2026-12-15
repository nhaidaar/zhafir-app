import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_controller.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_controller.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_state.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';
import 'package:zhafir/shared/models/child_profile.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'interrupted sync protects each sibling until their changes are sent',
    (tester) async {
      final scope = ProviderContainer.test();
      final controller = scope.read(downloadsProvider.notifier);
      final children = scope.read(profilesControllerProvider).profiles;
      controller.toggleConnection();
      controller.markProgress(children.first.id);
      controller.markProgress(children.last.id);
      controller.toggleConnection();
      await tester.pump(const Duration(seconds: 1));
      controller.toggleConnection();
      controller.removeChild(children.first.id);
      await tester.pump(const Duration(seconds: 3));
      expect(scope.read(downloadsProvider).pending.single, children.last.id);
      controller.toggleConnection();
      expect(scope.read(downloadsProvider).pending, isNotEmpty);
      await tester.pump(const Duration(seconds: 2));
      expect(scope.read(downloadsProvider).pending, isEmpty);
    },
  );
  test('a saved level follows profile edits but stays separate by child, grade, path and number', () async {
    final catalog = await loadSubjectCatalog(rootBundle);
    final scope = ProviderContainer.test();
    final child = scope.read(profilesControllerProvider).profiles.last;
    final draft = ProfileDraft(child)..companion = Companion.luna;
    scope.read(downloadsProvider.notifier).save((
      child: child,
      path: catalog.first,
    ), 1);
    scope.read(profilesControllerProvider.notifier).save(draft);
    final state = scope.read(downloadsProvider);
    final game = (child: draft.saved!, path: catalog.first);
    expect(state.containsLevel(game, 1), isTrue);
    expect(state.containsLevel(game, 2), isFalse);
    expect(state.containsLevel((child: child, path: catalog[1]), 1), isFalse);
    expect(
      state.containsLevel((
        child: ChildProfile(child.name, child.avatar, child.grade),
        path: catalog.first,
      ), 1),
      isFalse,
    );
    draft.grade = 2;
    scope.read(profilesControllerProvider.notifier).save(draft);
    expect(
      state.containsLevel((child: draft.saved!, path: catalog.first), 1),
      isFalse,
    );
  });
}
