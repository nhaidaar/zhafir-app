import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/features/quiz/data/quiz_catalog.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/features/quiz/presentation/widgets/activity_input.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Map<String, Quiz> banks;
  setUpAll(() async {
    banks = await loadQuizCatalog(rootBundle);
    await (FontLoader(
      'DM Sans',
    )..addFont(rootBundle.load('assets/fonts/DMSans.ttf'))).load();
  });

  final draft = <String>[];
  Future<void> show(WidgetTester tester, String bank, String id) async {
    draft.clear();
    final q = banks[bank]!.questions.singleWhere((q) => q.id == id);
    final draw = Quiz(questions: [q], count: 1).draw(Random(3)).single;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) => ActivityInput(
                key: ValueKey(id),
                item: draw,
                value: [...draft],
                onChanged: (value) => setState(() {
                  draft
                    ..clear()
                    ..addAll(value);
                }),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  testWidgets(
    'select one answer, change it or toggle several on a small phone',
    (tester) async {
      await show(tester, 'b-mtk-1', 'four');
      await tester.pick('6 jeruk');
      await tester.pick('8 jeruk');
      expect(draft, ['8 jeruk']);
      await show(tester, 'b-bhs-1', 'bike');
      await tester.pick('Sepeda');
      expect(draft, ['Sepeda']);
      await show(tester, 'a-mtk-1', 'one');
      await tester.pick('Salah');
      expect(draft, ['Salah']);
      await show(tester, 'b-mtk-1', 'equal');
      await tester.pick('3 × 2');
      await tester.pick('2 + 2 + 2');
      await tester.pick('3 × 2');
      expect(draft, ['2 + 2 + 2']);
      await show(tester, 'a-bhs-2', 'tree');
      await tester.pick('pohon');
      expect(draft, ['pohon']);
    },
  );
  testWidgets(
    'match and order by tapping, undo the last step and reuse duplicate tiles',
    (tester) async {
      await show(tester, 'b-mtk-1', 'baskets');
      expect(find.text('2 keranjang'), findsOneWidget);
      await tester.pick('8 jeruk');
      expect(draft, ['8 jeruk']);
      await tester.pick('Batalkan pilihan terakhir');
      expect(draft, isEmpty);
      for (final answer in ['4 jeruk', '6 jeruk', '8 jeruk']) {
        await tester.pick(answer);
      }
      expect(draft, ['4 jeruk', '6 jeruk', '8 jeruk']);
      await show(tester, 'a-bhs-2', 'story');
      await tester.pick('Kiki di meja');
      await tester.pick('Ibu datang');
      expect(draft, ['Kiki di meja', 'Ibu datang']);
      await show(tester, 'a-bhs-1', 'name');
      for (final letter in ['K', 'I', 'K', 'I']) {
        await tester.pick(letter);
      }
      expect(draft.join(), 'KIKI');
      await tester.pick('Batalkan pilihan terakhir');
      expect(draft.join(), 'KIK');
    },
  );
  testWidgets('tap each counted object to select or undo it', (tester) async {
    await show(tester, 'a-mtk-1', 'four');
    for (final index in [1, 2, 1]) {
      final target = find.bySemanticsLabel('Gambar $index');
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }
    expect(
      tester.getSemantics(find.bySemanticsLabel('Gambar 2')),
      isSemantics(
        label: 'Gambar 2',
        isButton: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(draft, ['2']);
    expect(find.text('Terpilih 1'), findsOneWidget);
  });

  testWidgets(
    'a blank answer must fit the Worker limit without cutting the draft',
    (tester) async {
      await show(tester, 'c-alam-1', 'spin');
      final input = '🌍' * 65;
      await tester.enterText(find.byType(TextField), input);
      await tester.pumpAndSettle();
      expect(draft, [input]);
      expect(
        find.text('Jawaban terlalu panjang. Coba persingkat, ya.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('type an answer with a word, whole number or decimal', (
    tester,
  ) async {
    for (final (bank, id, input) in [
      ('c-alam-1', 'spin', 'Rotasi'),
      ('b-mtk-1', 'five', '10'),
      ('c-mtk-1', 'decimal', '0,25'),
    ]) {
      await show(tester, bank, id);
      await tester.enterText(find.byType(TextField), input);
      await tester.pumpAndSettle();
      expect(draft, [input]);
      expect(tester.takeException(), isNull);
    }
  });
}

extension on WidgetTester {
  Future<void> pick(String label) async {
    final target = find.text(label).last;
    await ensureVisible(target);
    await pumpAndSettle();
    await tap(target);
    await pumpAndSettle();
  }
}
