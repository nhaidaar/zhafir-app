import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/features/lessons/presentation/views/lesson_view.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late StudyPath path;
  late List<StudyPath> paths;
  setUpAll(() async {
    paths = await loadSubjectCatalog(rootBundle);
    path = paths.firstWhere((item) => item.id == '4-mtk');
  });

  testWidgets('sharing in the lesson can be skipped or explored', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: LessonView(
            game: (child: ChildProfile('Dara', Avatar.bird, 4), path: path),
            number: 2,
            onExit: () {},
            onPractice: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Lihat contoh'), findsOneWidget);
    await tester.tap(find.text('Bagikan ke 4 teman'));
    await tester.pumpAndSettle();
    expect(find.text('Sisa 4 jeruk'), findsOneWidget);
  });

  for (final (id, action, before, after, undo) in [
    ('c-alam-1', 'Putar Bumi', 'Siang', 'Malam', 'Putar Bumi'),
    (
      'c-mtk-1',
      'Ambil 1/4 kue',
      '1 kue utuh',
      'Tersisa 3/4 kue',
      'Kembalikan potongan',
    ),
  ]) {
    testWidgets('$id exploration is reversible and optional', (tester) async {
      final subject = paths.firstWhere((p) => p.levels.first.id == id);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      var started = false;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            home: LessonView(
              game: (
                child: ChildProfile('Dara', Avatar.bird, 5),
                path: subject,
              ),
              number: 1,
              onExit: () {},
              onPractice: () => started = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> tap(String label) async {
        final target = find.text(label);
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      expect(find.text(before), findsOneWidget);
      expect(find.text('Lihat contoh'), findsOneWidget);
      await tap(action);
      expect(find.text(after), findsOneWidget);
      await tap(undo);
      expect(find.text(before), findsOneWidget);
      await tap('Lihat contoh');
      await tap('Coba latihan');
      expect(started, isTrue);
    });
  }
  testWidgets(
    'read both pages before practice and resume only for this child',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final child = ChildProfile('Dara', Avatar.bird, 4);
      var exits = 0;
      var attempts = 0;
      Future<void> open(ChildProfile profile) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.light,
              home: LessonView(
                key: UniqueKey(),
                game: (child: profile, path: path),
                number: 1,
                onPractice: () => attempts++,
                onExit: () => exits++,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await open(child);
      expect(find.text('Kebun jeruk'), findsOneWidget);
      expect(find.text('Coba latihan'), findsNothing);
      final pause = tester.getRect(find.byTooltip('Jeda'));
      await tester.tap(find.text('Lihat contoh'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final next = find.text('Materi 2 dari 2');
      final moving = tester.getCenter(next);
      await tester.pumpAndSettle();
      expect(moving.dy - tester.getCenter(next).dy, inExclusiveRange(0, 12));
      expect(tester.getRect(find.byTooltip('Jeda')), pause);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lanjut belajar'));
      await tester.pumpAndSettle();
      expect(exits, 0);
      await tester.tap(find.byTooltip('Jeda'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan dan keluar'));
      await tester.pumpAndSettle();
      expect(exits, 1);
      await open(ChildProfile('Dara', Avatar.bird, 4));
      expect(find.text('Materi 1 dari 2'), findsOneWidget);
      await open(child);
      await tester.tap(find.text('Coba latihan'));
      await tester.pumpAndSettle();
      expect(attempts, 1);
    },
  );
  testWidgets(
    'material stays readable after tablet rotation and split screen',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.padding = const FakeViewPadding(top: 32, bottom: 20);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            home: LessonView(
              game: (child: ChildProfile('Dara', Avatar.orange, 4), path: path),
              number: 3,
              onPractice: () {},
              onExit: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pola buah'), findsOneWidget);
      tester.view.physicalSize = const Size(1080, 768);
      await tester.pumpAndSettle();
      final next = find.text('Lihat contoh');
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
      tester.view.physicalSize = const Size(552, 768);
      await tester.pumpAndSettle();
      expect(find.text('Materi 2 dari 2'), findsOneWidget);
      final practice = find.text('Coba latihan');
      await tester.ensureVisible(practice);
      expect(practice.hitTestable(), findsOneWidget);
    },
  );
}
