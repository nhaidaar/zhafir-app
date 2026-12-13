import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/app/zhafir_app.dart';
import 'package:zhafir/main.dart' as entry;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final font = FontLoader('DM Sans')
      ..addFont(rootBundle.load('assets/fonts/DMSans.ttf'));
    await font.load();
  });

  testWidgets('Zhafir welcomes the family in Indonesian', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    entry.main();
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

    for (final (label, notice) in [
      ('Mulai bersama', 'Pembuatan profil belum tersedia.'),
      ('Sudah punya akun', 'Fitur masuk belum tersedia.'),
    ]) {
      final button = find.text(label);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text(notice), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text(notice), findsNothing);
    }
  });
}
