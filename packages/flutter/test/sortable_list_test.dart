import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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

  group('a grip', () {
    /// A list that keeps the order it is told of.
    Widget kept({
      bool announces = true,
      bool disabled = false,
      String gripLabel = 'Reorder item',
      String Function(int position, int count)? movedLabel,
      RefractionSortableListStyle? style,
      TextDirection direction = TextDirection.ltr,
    }) {
      var items = ['One', 'Two', 'Three'];
      return buildTestApp(
        Directionality(
          textDirection: direction,
          child: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(supportsAnnounce: announces),
              child: StatefulBuilder(
                builder: (context, setState) {
                  Widget content(
                    String item, {
                    required int index,
                    required Widget dragHandle,
                  }) => Text(item);
                  void keep(List<String> next) => setState(() => items = next);
                  return movedLabel == null
                      ? RefractionSortableList<String>(
                          items: items,
                          getKey: (item, _) => item,
                          renderItem: content,
                          onReorder: keep,
                          disabled: disabled,
                          gripLabel: gripLabel,
                          style: style,
                        )
                      : RefractionSortableList<String>(
                          items: items,
                          getKey: (item, _) => item,
                          renderItem: content,
                          onReorder: keep,
                          movedLabel: movedLabel,
                        );
                },
              ),
            ),
          ),
        ),
      );
    }

    List<String> order(WidgetTester tester) {
      final items = ['One', 'Two', 'Three'];
      double top(String item) => tester.getTopLeft(find.text(item)).dy;
      return items..sort((a, b) => top(a).compareTo(top(b)));
    }

    /// The item whose row has the focus.
    String? focused(WidgetTester tester) {
      final focus = FocusManager.instance.primaryFocus!.rect;
      return ['One', 'Two', 'Three']
          .where(
            (item) => tester
                .getRect(find.text(item))
                .overlaps(Rect.fromLTRB(0, focus.top, 800, focus.bottom)),
          )
          .firstOrNull;
    }

    Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    List<String> said(WidgetTester tester) => [
      for (final said in tester.takeAnnouncements()) said.message,
    ];

    testWidgets('moves its row with the keyboard, keeps the focus and says '
        'the place', (tester) async {
      await tester.pumpWidget(kept());
      await press(tester, LogicalKeyboardKey.tab);
      expect(focused(tester), 'One');
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(order(tester), ['Two', 'One', 'Three']);
      expect(focused(tester), 'One');
      expect(said(tester), ['Moved to 2 of 3']);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(order(tester), ['Two', 'Three', 'One']);
      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(order(tester), ['One', 'Two', 'Three']);
      await press(tester, LogicalKeyboardKey.end);
      expect(order(tester), ['Two', 'Three', 'One']);
      await press(tester, LogicalKeyboardKey.home);
      expect(order(tester), ['One', 'Two', 'Three']);
      expect(focused(tester), 'One');
    });

    testWidgets('stays at either end, with its focus', (tester) async {
      await tester.pumpWidget(kept());
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.home);
      expect(order(tester), ['One', 'Two', 'Three']);
      expect(focused(tester), 'One');
      expect(said(tester), isEmpty);
    });

    testWidgets('is not reached in a disabled list', (tester) async {
      await tester.pumpWidget(kept(disabled: true));
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(order(tester), ['One', 'Two', 'Three']);
    });

    testWidgets('has a name, with the text of its row', (tester) async {
      await tester.pumpWidget(kept(gripLabel: 'Zeile verschieben'));
      expect(
        tester.getSemantics(
          find.bySemanticsLabel(RegExp('Zeile.*One', dotAll: true)),
        ),
        isSemantics(isButton: true, isEnabled: true, isFocusable: true),
      );
    });

    testWidgets('says the place in other words, and in a live region where a '
        'platform cannot be told', (tester) async {
      await tester.pumpWidget(
        kept(
          announces: false,
          movedLabel: (position, count) => 'Platz $position von $count',
        ),
      );
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(said(tester), isEmpty);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Platz 2 von 3')),
        isSemantics(isLiveRegion: true),
      );
    });

    testWidgets('is lit under the pointer, in the colours of the style', (
      tester,
    ) async {
      const fill = Color(0xFF112233);
      await tester.pumpWidget(
        kept(
          style: const RefractionSortableListStyle(gripHoverBackground: fill),
        ),
      );
      Color? background() =>
          (tester
                      .widget<AnimatedContainer>(
                        find.byType(AnimatedContainer).first,
                      )
                      .decoration!
                  as BoxDecoration)
              .color;
      expect(background()!.a, 0);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(
        tester.getCenter(find.byType(ReorderableDragStartListener).first),
      );
      await tester.pumpAndSettle();
      expect(background(), fill);
    });

    testWidgets('stands with its icon on the padding of the row', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          kept(
            direction: direction,
            style: const RefractionSortableListStyle(
              padding: EdgeInsets.all(20),
              gripGap: 10,
              borderWidth: 0,
            ),
          ),
        );
        final grip = tester.getRect(
          find.byType(ReorderableDragStartListener).first,
        );
        final text = tester.getRect(find.text('One'));
        expect(grip.size, const Size.square(28));
        if (direction == TextDirection.ltr) {
          expect(grip.left + 6, 20);
          expect(text.left, 20 + 16 + 10);
        } else {
          expect(grip.right - 6, 800 - 20);
        }
      }
    });
  });

  testWidgets('a list has a name for a screen reader', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        RefractionSortableList<String>(
          items: const ['One'],
          getKey: (item, _) => item,
          renderItem: (item, {required index, required dragHandle}) =>
              Text(item),
          semanticLabel: 'Steps',
        ),
      ),
    );
    expect(find.bySemanticsLabel('Steps'), findsOneWidget);
  });

  testWidgets('is a list of items, each with a button named after its row', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(buildTestApp(list(onReorder: (_) {})));
    final two = tester.getSemantics(
      find.bySemanticsLabel(RegExp('Reorder item.*Two', dotAll: true)),
    );
    expect(two, isSemantics(isButton: true));
    expect(two.parent!.role, SemanticsRole.listItem);
    expect(two.parent!.parent!.role, SemanticsRole.list);
    expect(
      two.getSemanticsData().customSemanticsActionIds,
      hasLength(4),
      reason: 'to the start, up, down and to the end',
    );
    semantics.dispose();
  });

  testWidgets('sets its rows as the web does', (tester) async {
    await tester.pumpWidget(buildTestApp(list()));
    final first = find
        .ancestor(of: find.text('One'), matching: find.byType(Container))
        .first;
    final second = find
        .ancestor(of: find.text('Two'), matching: find.byType(Container))
        .first;
    expect(tester.getTopLeft(first).dy, 0);
    expect(tester.getTopLeft(second).dy - tester.getBottomLeft(first).dy, 4);
    expect(tester.getSize(find.text('One')).height, 20);
  });

  testWidgets('shows two items that share a key', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        RefractionSortableList<String>(
          items: const ['Same', 'Same'],
          getKey: (item, _) => item,
          renderItem: (item, {required index, required dragHandle}) =>
              Text(item),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Same'), findsNWidgets(2));
  });

  testWidgets('shows that a disabled list takes no press', (tester) async {
    await tester.pumpWidget(buildTestApp(list(disabled: true)));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(find.text('Two')));
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.forbidden,
    );
  });

  test('the old name of the room beside the grip still works', () {
    // ignore: deprecated_member_use_from_same_package
    const style = RefractionSortableListStyle(gap: 3);
    expect(style.gripGap, 3);
    // ignore: deprecated_member_use_from_same_package
    expect(style.gap, 3);
    expect(style.merge(const RefractionSortableListStyle()).gripGap, 3);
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
