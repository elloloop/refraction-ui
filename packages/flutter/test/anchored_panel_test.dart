import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/anchored_panel.dart';

void main() {
  const extent = 40.0;
  const padding = EdgeInsets.only(top: 6, bottom: 10);

  /// Ten rows in a list that shows three of them.
  Future<ScrollController> pump(WidgetTester tester) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            height: 3 * extent,
            child: ListView.builder(
              controller: scroll,
              padding: padding,
              itemExtent: extent,
              itemCount: 10,
              itemBuilder: (context, index) => Text('Row $index'),
            ),
          ),
        ),
      ),
    );
    return scroll;
  }

  testWidgets('the first and the last row show with the list\'s padding', (
    tester,
  ) async {
    final scroll = await pump(tester);
    revealRow(scroll, 9, extent, padding: padding);
    expect(scroll.offset, scroll.position.maxScrollExtent);
    revealRow(scroll, 0, extent, padding: padding);
    expect(scroll.offset, 0);
  });

  testWidgets('a row in the middle is never cut', (tester) async {
    final scroll = await pump(tester);
    final list = tester.getRect(find.byType(ListView));
    for (final index in [5, 2, 7, 3]) {
      revealRow(scroll, index, extent, padding: padding);
      await tester.pump();
      final row = tester.getRect(find.text('Row $index'));
      expect(row.top, greaterThanOrEqualTo(list.top));
      expect(row.bottom, lessThanOrEqualTo(list.bottom));
    }
  });

  testWidgets('a row that shows does not move the list', (tester) async {
    final scroll = await pump(tester);
    scroll.jumpTo(50);
    revealRow(scroll, 2, extent, padding: padding);
    revealRow(scroll, -1, extent, padding: padding);
    expect(scroll.offset, 50);
  });

  test('a list that is not there is left alone', () {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    revealRow(scroll, 3, extent, padding: padding);
    expect(scroll.hasClients, isFalse);
  });

  testWidgets('a short panel stays below where its most would not fit', (
    tester,
  ) async {
    final panel = OverlayPortalController();
    late PanelSide side;
    var height = 80.0;
    await tester.pumpWidget(
      MaterialApp(
        home: Align(
          // 600 high: 200 below the child, and 380 above it.
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.only(top: 380),
            child: AnchoredPanel(
              controller: panel,
              maxHeight: 300,
              panelBuilder: (context) {
                side = PanelSide.maybeOf(context)!;
                return SizedBox(key: const Key('panel'), height: height);
              },
              child: const SizedBox(key: Key('anchor'), width: 100, height: 20),
            ),
          ),
        ),
      ),
    );
    panel.show();
    await tester.pump();
    final anchor = tester.getRect(find.byKey(const Key('anchor')));
    var box = tester.getRect(find.byKey(const Key('panel')));
    expect((box.top, box.height), (anchor.bottom + 4, 80));
    expect(side.below, isTrue);

    panel.hide();
    await tester.pump();
    height = 500;
    panel.show();
    await tester.pump();
    box = tester.getRect(find.byKey(const Key('panel')));
    expect((box.bottom, box.height), (anchor.top - 4, 300));
    expect(side.below, isFalse);
  });
}
