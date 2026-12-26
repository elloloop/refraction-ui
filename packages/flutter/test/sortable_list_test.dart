import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('RefractionSortableList renders list items correctly', (
    WidgetTester tester,
  ) async {
    final items = ['Apple', 'Banana', 'Orange'];

    await tester.pumpWidget(
      buildTestApp(
        RefractionSortableList<String>(
          items: items,
          getKey: (item, index) => item,
          renderItem: (item, {required index, required dragHandle}) {
            return Text(item);
          },
        ),
      ),
    );

    expect(find.text('Apple'), findsOneWidget);
    expect(find.text('Banana'), findsOneWidget);
    expect(find.text('Orange'), findsOneWidget);
  });

  testWidgets('RefractionSortableList calls onReorder when items are dragged', (
    WidgetTester tester,
  ) async {
    final items = ['Apple', 'Banana', 'Orange'];
    List<String>? updatedItems;

    await tester.pumpWidget(
      buildTestApp(
        RefractionSortableList<String>(
          items: items,
          getKey: (item, index) => item,
          onReorder: (newList) {
            updatedItems = newList;
          },
          renderItem: (item, {required index, required dragHandle}) {
            return Text(item);
          },
        ),
      ),
    );

    // Start drag at the center of the first item's drag handle (grip icon)
    final dragHandleFinder = find.byType(ReorderableDragStartListener).first;
    expect(dragHandleFinder, findsOneWidget);
    final dragHandleLocation = tester.getCenter(dragHandleFinder);

    final thirdItemLocation = tester.getCenter(find.text('Orange'));

    final TestGesture gesture = await tester.startGesture(dragHandleLocation);
    await tester.pump(const Duration(milliseconds: 100));
    // Drag down to the third item
    await gesture.moveTo(thirdItemLocation);
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(updatedItems, isNotNull);
  });

  Widget list({
    RefractionSortableListStyle? style,
    bool disabled = false,
    void Function(List<String>)? onReorder,
  }) => RefractionSortableList<String>(
    items: const ['One', 'Two', 'Three'],
    getKey: (item, _) => item,
    renderItem: (item, {required index, required dragHandle}) => Text(item),
    onReorder: onReorder,
    disabled: disabled,
    style: style,
  );

  BoxDecoration row(WidgetTester tester, String text) =>
      tester
              .widget<Container>(
                find
                    .ancestor(
                      of: find.text(text),
                      matching: find.byType(Container),
                    )
                    .first,
              )
              .decoration!
          as BoxDecoration;

  testWidgets('a dragged row keeps its corners and gets a shadow', (
    tester,
  ) async {
    List<String>? order;
    await tester.pumpWidget(
      buildTestApp(list(onReorder: (items) => order = items)),
    );
    final colors = RefractionThemeData.minimalLight().colors;
    final corners = row(tester, 'One').borderRadius;
    expect(row(tester, 'One').boxShadow, isNull);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(ReorderableDragStartListener).first),
    );
    await tester.pump(const Duration(milliseconds: 100));
    for (var step = 0; step < 6; step++) {
      await gesture.moveBy(const Offset(0, 10));
      await tester.pump(const Duration(milliseconds: 300));
    }
    final dragged = row(tester, 'One');
    expect(dragged.borderRadius, corners);
    expect(dragged.boxShadow, isNotEmpty);
    expect((dragged.border! as Border).top.color, colors.ring);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(order, ['Two', 'One', 'Three']);
  });

  testWidgets('a disabled list has no grip to drag', (tester) async {
    await tester.pumpWidget(buildTestApp(list(disabled: true)));
    expect(find.byType(ReorderableDragStartListener), findsNothing);
  });

  testWidgets('its own style wins over the theme\'s, and that over the '
      'tokens', (tester) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final theme = RefractionThemeData.minimalLight();
    Future<void> pump(
      RefractionThemeData data, [
      RefractionSortableListStyle? style,
    ]) => tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: Scaffold(body: list(style: style)),
        ),
      ),
    );
    Color? border() => (row(tester, 'One').border! as Border).top.color;

    await pump(theme);
    expect(row(tester, 'One').color, theme.colors.card);
    final data = theme.copyWith(
      componentStyles: const [
        RefractionSortableListStyle(background: themed, borderColor: themed),
      ],
    );
    await pump(data);
    expect(row(tester, 'One').color, themed);
    await pump(data, const RefractionSortableListStyle(borderColor: own));
    expect(border(), own);
    expect(row(tester, 'One').color, themed);
  });

  expectReadableInEveryTheme('a sortable list', list);
}
