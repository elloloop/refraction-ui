import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'widget_test_helper.dart';

const _items = [
  RefractionAdaptiveTabItem(value: 1, label: 'Home', icon: Icon(Icons.home)),
  RefractionAdaptiveTabItem(value: 2, label: 'Search'),
];

void main() {
  void window(WidgetTester tester, double width) {
    tester.view
      ..physicalSize = Size(width, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('it is a row of pills in a wide window', (tester) async {
    window(tester, 768);
    await tester.pumpWidget(
      themed(
        RefractionAdaptiveTabNav(items: _items, active: 1, onSelected: (_) {}),
      ),
    );
    expect(
      tester.getCenter(find.byIcon(Icons.home)).dy,
      closeTo(tester.getCenter(find.text('Home')).dy, 1),
    );
    expect(
      tester.getSize(find.byType(RefractionAdaptiveTabNav<int>)).width,
      lessThan(400),
    );
    expect(
      tester.getSemantics(find.text('Home')),
      isSemantics(isButton: true, isSelected: true, label: 'Home'),
    );
    expect(
      tester.getSemantics(find.text('Search')),
      isSemantics(isButton: true, isSelected: false),
    );
  });

  testWidgets('it is a bar at the bottom in a narrow one', (tester) async {
    window(tester, 767);
    await tester.pumpWidget(
      themed(
        RefractionAdaptiveTabNav<int>(
          items: _items,
          active: null,
          onSelected: (_) {},
          semanticLabel: 'Main',
        ),
      ),
    );
    expect(
      tester.getCenter(find.byIcon(Icons.home)).dy,
      lessThan(tester.getTopLeft(find.text('Home')).dy),
    );
    expect(
      tester.getSize(find.byType(RefractionAdaptiveTabNav<int>)).width,
      767,
    );
    expect(find.bySemanticsLabel('Main'), findsOneWidget);
  });

  testWidgets('a press and the keyboard choose a section', (tester) async {
    window(tester, 1000);
    final chosen = <int>[];
    await tester.pumpWidget(
      themed(
        RefractionAdaptiveTabNav(
          items: _items,
          active: 1,
          onSelected: chosen.add,
        ),
      ),
    );
    await tester.tap(find.text('Search'));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(chosen, [2, 1]);
  });

  testWidgets('a crowded bar shortens the names', (tester) async {
    await tester.pumpWidget(
      themed(
        width: 200,
        RefractionAdaptiveTabNav(
          docked: false,
          items: [
            for (var i = 0; i < 3; i++)
              RefractionAdaptiveTabItem(value: i, label: 'A long name $i'),
          ],
          active: 0,
          onSelected: (_) {},
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  test('two sections cannot have the same value', () {
    expect(
      () => RefractionAdaptiveTabNav(
        items: const [
          RefractionAdaptiveTabItem(value: 1, label: 'a'),
          RefractionAdaptiveTabItem(value: 1, label: 'b'),
        ],
        active: 1,
        onSelected: (_) {},
      ),
      throwsAssertionError,
    );
  });
}
