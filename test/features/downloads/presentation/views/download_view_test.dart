import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_controller.dart';
import 'package:zhafir/features/downloads/presentation/views/download_view.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<StudyPath> paths;
  setUpAll(() async => paths = await loadSubjectCatalog(rootBundle));
  final child = ChildProfile('Bima', Avatar.bird, 1);
  late ProviderContainer scope;
  late Adventure game;
  late int opened;
  setUp(() {
    opened = 0;
    scope = ProviderContainer.test();
    game = (child: child, path: paths[1]);
  });

  Future<void> launch(WidgetTester tester) => tester.pumpWidget(
    UncontrolledProviderScope(
      container: scope,
      child: MaterialApp(
        theme: AppTheme.light,
        home: DownloadView(game: game, number: 1, onReady: () => opened++),
      ),
    ),
  );

  testWidgets(
    'first download waits, pauses without losing progress and resumes automatically',
    (tester) async {
      final controller = scope.read(downloadsProvider.notifier);
      controller.toggleConnection();
      await launch(tester);
      expect(find.text('Level belum tersimpan'), findsOneWidget);
      await tester.tap(find.byTooltip('Simulasikan internet kembali'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      expect(find.text('45%'), findsOneWidget);
      await tester.tap(find.byTooltip('Simulasikan tanpa internet'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Menunggu internet…'), findsOneWidget);
      expect(find.text('45%'), findsOneWidget);
      expect(opened, 0);
      controller.toggleConnection();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 2));
      expect(opened, 1);
      expect(scope.read(downloadsProvider).containsLevel(game, 1), isTrue);
      expect(scope.read(downloadsProvider).syncing, isFalse);
    },
  );

  testWidgets('making space and retrying saves only the requested level', (
    tester,
  ) async {
    final controller = scope.read(downloadsProvider.notifier);
    final math = (child: child, path: paths.first);
    controller.save(math, 1);
    controller.save(math, 2);
    await launch(tester);
    await tester.pumpAndSettle();
    expect(find.text('Sisa ruang 2 MB'), findsOneWidget);
    expect(opened, 0);
    controller.remove(scope.read(downloadsProvider).levelsFor(child).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Coba lagi'));
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(opened, 1);
    final state = scope.read(downloadsProvider);
    expect(state.containsLevel(math, 1), isFalse);
    expect(state.containsLevel(math, 2), isTrue);
    expect(state.containsLevel(game, 1), isTrue);
  });
}
