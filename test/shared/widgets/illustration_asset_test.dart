import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';

void main() {
  testWidgets('offline artwork renders from the saved PNG with its label', (
    tester,
  ) async {
    const png =
        'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: IllustrationAsset(png, label: 'Lesson image'),
      ),
    );
    expect(find.bySemanticsLabel('Lesson image'), findsOneWidget);
    expect(tester.widget<Image>(find.byType(Image)).image, isA<MemoryImage>());
  });
}
