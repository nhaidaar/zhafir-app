import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/app/connected_app.dart';
import 'package:zhafir/app/zhafir_app.dart';
import 'package:zhafir/main.dart' as entry;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final font = FontLoader('DM Sans')
      ..addFont(rootBundle.load('assets/fonts/DMSans.ttf'));
    await font.load();
  });

  testWidgets('normal startup never imports the standalone sample save', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    FlutterSecureStorage.setMockInitialValues({});
    tester.binding.defaultBinaryMessenger.setMockStreamHandler(
      const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
      MockStreamHandler.inline(
        onListen: (_, events) => events.success(['wifi']),
      ),
    );
    await tester.runAsync(() async {
      final directory = await Directory.systemTemp.createTemp(
        'zhafir-connected',
      );
      addTearDown(() => directory.delete(recursive: true));
      await File('${directory.path}/family.json')
          .writeAsString('an incompatible preview');
      await entry.openFamily(() => Future.value(directory));
    });
    await tester.pumpAndSettle();
    final app = tester.widget<ConnectedApp>(find.byType(ConnectedApp));
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).title,
      appFlavor == 'staging' ? 'Zhafir (Staging)' : 'Zhafir',
    );
    expect(
      app.repository.origin,
      appFlavor == 'staging'
          ? 'https://api.zhafir-staging.naufal.work'
          : 'http://127.0.0.1:8787',
    );
    await tester.tap(find.text('Sudah punya akun'));
    await tester.pumpAndSettle();
    expect(find.text('Email orang tua'), findsOneWidget);
    expect(find.text('Lanjutkan masuk'), findsNothing);
    await tester.dragFrom(const Offset(1, 410), const Offset(330, 0));
    await tester.pumpAndSettle();
    expect(find.text('Mulai bersama').hitTestable(), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  testWidgets('the iPhone welcome stays edge to edge while dragging', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    tester.view.padding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ZhafirApp());
    await tester.pumpAndSettle();

    final greeting = find.text('Halo, aku Beru!');
    final start = tester.getTopLeft(greeting);
    for (final dy in [160.0, -160.0]) {
      final touch = await tester.startGesture(const Offset(200, 360));
      await touch.moveBy(Offset(0, dy));
      await tester.pump();
      expect(tester.getTopLeft(greeting), start);
      await touch.up();
      await tester.pumpAndSettle();
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('Zhafir welcomes the family in Indonesian', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      final directory = await Directory.systemTemp.createTemp('zhafir-welcome');
      addTearDown(() => directory.delete(recursive: true));
      await entry.openFamily(() async => directory, preview: true);
    });
    await tester.pumpAndSettle();

    expect(find.text('Zhafir'), findsOneWidget);
    expect(find.text('Halo, aku Beru!'), findsOneWidget);
    expect(find.textContaining('Ayo jelajahi'), findsOneWidget);
    expect(find.text('Mulai bersama').hitTestable(), findsOneWidget);
    expect(find.text('Sudah punya akun').hitTestable(), findsOneWidget);
    final context = tester.element(find.text('Zhafir'));
    expect(Localizations.localeOf(context), const Locale('id', 'ID'));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });

  testWidgets('each page keeps its Beru pose and size during iOS navigation', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ZhafirApp());
    await tester.pumpAndSettle();
    Finder pose(String name) => find.byWidgetPredicate(
      (widget) =>
          widget is SvgPicture &&
          widget.bytesLoader ==
              SvgAssetLoader('assets/characters/beru-$name.svg'),
    );
    final wave = pose('wave');
    final ready = pose('ready');
    final start = tester.getRect(wave);
    await tester.tap(find.text('Mulai bersama'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 110));
    expect(tester.getSize(wave), start.size);
    final parentSize = tester.getSize(ready);
    await tester.pumpAndSettle();
    expect(tester.getSize(ready), parentSize);
    expect(wave, findsNothing);
    await tester.dragFrom(const Offset(1, 410), const Offset(330, 0));
    await tester.pumpAndSettle();
    expect(find.text('Mulai bersama').hitTestable(), findsOneWidget);
    expect(tester.getRect(wave), start);
    expect(ready, findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets(
    'reduced motion opens parent access in place on the first frame',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(const ZhafirApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mulai bersama'));
      await tester.pump();
      await tester.pump();
      final heading = find.text('Masuk sebagai orang tua');
      final first = tester.getRect(heading);
      await tester.pumpAndSettle();
      expect(tester.getRect(heading), first);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'keyboard users can see focus and touch users get the pressed colors',
    (tester) async {
      await tester.pumpWidget(const ZhafirApp());
      await tester.pumpAndSettle();
      for (final (label, background) in [
        ('Mulai bersama', const Color(0xFF923700)),
        ('Sudah punya akun', const Color(0xFFFFE6CF)),
      ]) {
        final text = find.text(label);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(Focus.of(tester.element(text)).hasFocus, isTrue);
        final ring = find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration is ShapeDecoration &&
              (widget.decoration as ShapeDecoration).shape ==
                  const StadiumBorder(
                    side: BorderSide(color: Color(0xFF6442CD), width: 3),
                  ),
        );
        expect(ring, findsOneWidget);
        final button = find.ancestor(
          of: text,
          matching: find.bySubtype<ButtonStyleButton>(),
        );
        expect(tester.getRect(ring), tester.getRect(button).inflate(7));
        final gesture = await tester.startGesture(tester.getCenter(text));
        await tester.pumpAndSettle();
        final surface = find.descendant(
          of: button,
          matching: find.byType(Material),
        );
        expect(tester.widget<Material>(surface.first).color, background);
        await gesture.cancel();
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets(
    'both 56 px actions fit above the bottom inset on a short phone',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 16);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const ZhafirApp());
      await tester.pumpAndSettle();
      final start = tester.getRect(find.byType(FilledButton));
      final signIn = tester.getRect(find.byType(OutlinedButton));
      expect(signIn.bottom, lessThanOrEqualTo(552));
      expect(start.height, greaterThanOrEqualTo(56));
      expect(signIn.height, greaterThanOrEqualTo(56));
      expect(signIn.top - start.bottom, greaterThanOrEqualTo(12));
      final globe = find.byWidgetPredicate(
        (widget) =>
            widget is SvgPicture &&
            widget.bytesLoader ==
                const SvgAssetLoader('assets/subjects/globe.svg'),
      );
      final greeting = tester.getRect(find.text('Halo, aku Beru!'));
      expect(tester.getTopLeft(globe).dy, greaterThan(greeting.bottom + 8));
    },
  );

  testWidgets(
    'both landscape buttons clear the system bars on a short Android phone',
    (tester) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(1136, 640);
      tester.view.padding = const FakeViewPadding(top: 56, bottom: 48);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const ZhafirApp());
      await tester.pumpAndSettle();
      final start = tester.getRect(find.byType(FilledButton));
      final signIn = tester.getRect(find.byType(OutlinedButton));
      expect(signIn.bottom, lessThanOrEqualTo(320 - 24 - 8));
      expect(start.height, greaterThanOrEqualTo(56));
      expect(signIn.height, greaterThanOrEqualTo(56));
      expect(signIn.top - start.bottom, greaterThanOrEqualTo(12));
    },
  );

  testWidgets(
    'Beru keeps his proportions below the greeting on phones and tablets',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final size in const [
        Size(320, 568),
        Size(568, 320),
        Size(390, 844),
        Size(844, 390),
        Size(768, 1024),
        Size(1024, 768),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(const ZhafirApp());
        await tester.pumpAndSettle();
        final bear = find.bySemanticsLabel('Beru melambaikan tangan');
        expect(bear, findsOneWidget, reason: '$size');
        for (final button in ['Mulai bersama', 'Sudah punya akun']) {
          expect(
            find.text(button).hitTestable(),
            findsOneWidget,
            reason: '$size',
          );
        }
        final bounds = Rect.fromPoints(
          tester.getTopLeft(bear),
          tester.getBottomRight(bear),
        );
        expect(bounds.width, closeTo(bounds.height, 1), reason: '$size');
        expect(
          bounds.top,
          greaterThan(tester.getBottomLeft(find.text('Halo, aku Beru!')).dy),
          reason: '$size',
        );
      }
    },
  );

  testWidgets('families can scroll to both actions at double text size', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const ZhafirApp());
    await tester.pumpAndSettle();

    for (final label in ['Mulai bersama', 'Sudah punya akun']) {
      final button = find.text(label);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text('Masuk sebagai orang tua'), findsOneWidget);
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
      expect(button.hitTestable(), findsOneWidget);
    }
  });
}
