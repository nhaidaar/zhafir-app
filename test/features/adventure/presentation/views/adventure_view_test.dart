import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/features/adventure/presentation/views/adventure_view.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';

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

  testWidgets(
    'compact map keeps the current level reachable before switching to large text',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 800);
      tester.view.padding = const FakeViewPadding(top: 32, bottom: 20);
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(app(3));
      await tester.pumpAndSettle();
      final level = find.bySemanticsLabel(RegExp(r'^Level 3,'));
      expect(level.hitTestable(), findsOneWidget);
      expect(
        tester.getSemantics(level),
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(find.text('Lanjutkan').hitTestable(), findsOneWidget);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await tester.pumpAndSettle();
      expect(find.text('Daftar level'), findsOneWidget);
      final title = find.text(adventure.path.levels[2].title);
      await tester.ensureVisible(title);
      await tester.pumpAndSettle();
      expect(title.hitTestable(), findsOneWidget);
    },
  );

  testWidgets('map and list keep the same pinned controls under the notch', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    tester.view.padding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(3));
    await tester.pumpAndSettle();

    final back = find.byTooltip('Perjalananku');
    final subject = find.text('Matematika');
    final toggle = find.byTooltip('Daftar level');
    final before = [back, subject, toggle].map(tester.getRect).toList();
    expect(before.first.top, greaterThanOrEqualTo(62));
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    final list = [back, subject, find.byTooltip('Lihat peta')];
    expect(list.map(tester.getRect), before);
    await tester.drag(find.text('Kebun jeruk'), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(list.map(tester.getRect), before);
  });

  testWidgets(
    'the map fills the status bar and stops at each boundary on iOS',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      tester.view.padding = const FakeViewPadding(top: 62, bottom: 34);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(1));
      await tester.pumpAndSettle();
      final map = find.byType(ListView);
      expect(tester.getTopLeft(map), Offset.zero);

      Future<void> pull(Finder marker, double dy) async {
        final start = tester.getTopLeft(marker);
        final touch = await tester.startGesture(tester.getCenter(map));
        await touch.moveBy(Offset(0, dy));
        await tester.pump();
        expect(tester.getTopLeft(marker), start);
        await touch.up();
        await tester.pumpAndSettle();
      }

      await pull(find.bySemanticsLabel('Level 1, Kebun jeruk, aktif'), -240);
      await tester.drag(map, const Offset(0, 1800));
      await tester.pumpAndSettle();
      final cloud = find.text('Sampai level 5');
      expect(
        tester.getTopLeft(cloud).dy,
        greaterThan(tester.getBottomLeft(find.byTooltip('Daftar level')).dy),
      );
      await pull(cloud, 240);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('switching back mid-transition keeps a single focused map', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(3));
    await tester.pumpAndSettle();
    final toggle = tester.getCenter(find.byTooltip('Daftar level'));
    final level = find.bySemanticsLabel('Level 3, Pola buah, aktif');
    final start = tester.getRect(level);
    final title = find.descendant(
      of: find.byType(ListView),
      matching: find.text('Pola buah'),
    );
    final position = tester.getCenter(title);
    await tester.tapAt(toggle);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    expect(find.text('Daftar level'), findsOneWidget);
    expect(find.byType(ListView), findsOneWidget);
    expect(tester.getCenter(title), position);
    await tester.tapAt(toggle);
    await tester.pumpAndSettle();
    expect(find.byType(ListView), findsOneWidget);
    expect(tester.getRect(level), start);
    expect(level.hitTestable(), findsOneWidget);
  });

  testWidgets('tablet map and summary share the width after rotation', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final size in [const Size(768, 1024), const Size(1024, 768)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(app(3));
      await tester.pumpAndSettle();
      final map = tester.getRect(find.byType(ListView));
      final action = find.widgetWithText(FilledButton, 'Lanjutkan');
      expect(map.right, lessThan(tester.getTopLeft(action).dx));
      expect(action.hitTestable(), findsOneWidget);
      expect(
        find.bySemanticsLabel('Level 3, Pola buah, aktif').hitTestable(),
        findsOneWidget,
      );
      final toggle = tester.getRect(find.byTooltip('Daftar level'));
      await tester.tap(find.byTooltip('Daftar level'));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byTooltip('Lihat peta')), toggle);
      await tester.tap(find.byTooltip('Lihat peta'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('the level summary aligns the badges, stages and action', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(3));
    await tester.pumpAndSettle();
    final level = tester.getRect(find.text('Level 3 dari 9'));
    final points = tester.getRect(find.text('25 XP'));
    final action = tester.getRect(
      find.widgetWithText(FilledButton, 'Lanjutkan'),
    );
    expect(level.center.dy, points.center.dy);
    expect(level.left, 40);
    expect(390 - points.right, 40);
    expect(action.left, 24);
    expect(390 - action.right, 24);
    expect(844 - action.bottom, 32);
    expect(action.top - tester.getBottomLeft(find.text('Materi')).dy, 20);
    expect(tester.getTopRight(find.text('Kuis')).dx, action.right);
  });

  testWidgets('each badge centers the status icon and number above its title', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(2));
    await tester.pumpAndSettle();
    for (final (number, icon) in [(1, 'done'), (2, 'play'), (3, 'locked')]) {
      final mark = tester.getRect(
        find
            .byWidgetPredicate(
              (widget) => widget is AppIcon && widget.name == icon,
            )
            .first,
      );
      final digit = tester.getRect(find.text('$number'));
      expect(mark.size, const Size.square(16));
      expect(mark.center.dy, digit.center.dy);
      expect(digit.left - mark.right, 4);
      expect(digit.height, 24);
    }
  });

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
