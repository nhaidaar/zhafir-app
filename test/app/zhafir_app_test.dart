import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/app/zhafir_app.dart';

void main() {
  testWidgets('unknown links return to the welcome route', (tester) async {
    await tester.pumpWidget(const ZhafirApp());
    await tester.pumpAndSettle();
    final router = GoRouter.of(tester.element(find.text('Mulai bersama')));
    router.go('/missing');
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/');
    expect(find.text('Mulai bersama'), findsOneWidget);
  });

  testWidgets('routes share the app Riverpod container', (tester) async {
    await tester.pumpWidget(const ZhafirApp());
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    final container = ProviderScope.containerOf(
      navigator.context,
      listen: false,
    );
    navigator.push(MaterialPageRoute<void>(builder: (_) => const Text('Next')));
    await tester.pumpAndSettle();
    expect(
      ProviderScope.containerOf(
        tester.element(find.text('Next')),
        listen: false,
      ),
      same(container),
    );
  });
}
