import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/features/adventure/presentation/views/adventure_view.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Adventure adventure;

  setUpAll(() async {
    final paths = await loadSubjectCatalog(rootBundle);
    adventure = (
      child: ChildProfile('Nara', Avatar.earth, 4),
      path: paths.singleWhere(
        (p) => p.subject == 'Matematika' && p.grades.contains(4),
      ),
    );
    await (FontLoader(
      'DM Sans',
    )..addFont(rootBundle.load('assets/fonts/DMSans.ttf'))).load();
  });

  Widget app(int active) => MaterialApp(
    theme: AppTheme.light,
    home: AdventureView(
      adventure: adventure,
      completed: active - 1,
      earned: active == 3 ? 50 : 35,
    ),
  );

  testWidgets('advancing focuses the new level and reveals one more stop', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(2));
    await tester.pumpAndSettle();
    await tester.pumpWidget(app(3));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Level 3, Pola buah, aktif').hitTestable(),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Level 4, Hasil kebun, terkunci').hitTestable(),
      findsOneWidget,
    );
    await tester.drag(find.byType(ListView), const Offset(0, 1500));
    await tester.pumpAndSettle();
    expect(find.text('Sampai level 7').hitTestable(), findsOneWidget);
    await tester.tap(find.byTooltip('Daftar level'));
    await tester.pumpAndSettle();
    expect(find.text('50 / 225 XP'), findsOneWidget);
    expect(find.text('Selesai'), findsNWidgets(2));
    expect(find.text('Aktif'), findsOneWidget);
    expect(find.text('Terkunci'), findsNWidgets(4));
    expect(find.text('Bekal piknik'), findsNothing);
  });

  testWidgets(
    'the final level stays reachable through rotation and enlarged text',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(app(9));
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel('Level 9, Pesta panen, aktif').hitTestable(),
        findsOneWidget,
      );
      expect(find.textContaining('Sampai level'), findsNothing);
      tester.view.physicalSize = const Size(640, 320);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await tester.pumpAndSettle();
      expect(find.text('Daftar level'), findsOneWidget);
      await tester.ensureVisible(find.text('Pesta panen'));
      await tester.pumpAndSettle();
      expect(find.text('Pesta panen').hitTestable(), findsOneWidget);
    },
  );
}
