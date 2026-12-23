import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'widget_test_helper.dart';

void main() {
  final remembered = <bool>[];
  late RefractionCollapsibleRailController rail;

  setUp(() {
    remembered.clear();
    rail = RefractionCollapsibleRailController(
      onCollapsedChanged: remembered.add,
    );
  });
  tearDown(() => rail.dispose());

  void window(WidgetTester tester, double width) {
    tester.view
      ..physicalSize = Size(width, 600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget app({
    RefractionCollapsibleRailController? controller,
    RefractionRailTone tone = RefractionRailTone.normal,
    TextDirection direction = TextDirection.ltr,
    bool still = false,
    bool empty = false,
  }) => MaterialApp(
    home: RefractionTheme(
      data: RefractionThemeData.minimalLight(),
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: Directionality(
            textDirection: direction,
            child: RefractionCollapsibleRail(
              controller: controller ?? rail,
              tone: tone,
              showEdgeToggle: !empty,
              railBuilder: (context) => Material(
                key: const Key('rail content'),
                child: empty
                    ? const SizedBox.expand()
                    : Align(
                        alignment: Alignment.topCenter,
                        child: TextButton(
                          onPressed: () {},
                          child: const Text('Go'),
                        ),
                      ),
              ),
              child: Material(
                key: const Key('page'),
                child: Center(
                  child: TextButton(
                    autofocus: true,
                    onPressed: rail.open,
                    child: const Text('Menu'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Rect railRect(WidgetTester tester) =>
      tester.getRect(find.byKey(const Key('rail content')));
  Rect page(WidgetTester tester) =>
      tester.getRect(find.byKey(const Key('page')));

  testWidgets('it is beside the page, wide or small', (tester) async {
    window(tester, 1000);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(railRect(tester).width, 224);
    expect(page(tester).left, 224);
    expect(rail.isOverlay, isFalse);

    await tester.tap(find.bySemanticsLabel('Collapse navigation'));
    await tester.pumpAndSettle();
    expect(railRect(tester).width, 64);
    expect(page(tester).left, 64);
    expect(remembered, [true]);

    // The half of the button over the page works too.
    await tester.tapAt(const Offset(72, 24));
    await tester.pumpAndSettle();
    expect(railRect(tester).width, 224);
    expect(remembered, [true, false]);
  });

  testWidgets('a press on an empty place flips it, one on a button does not', (
    tester,
  ) async {
    window(tester, 1000);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go'));
    expect(rail.isCollapsed, isFalse);
    await tester.tapAt(const Offset(100, 400));
    expect(rail.isCollapsed, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('in a narrow window it opens over the page', (tester) async {
    window(tester, 500);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(rail.isOverlay, isTrue);
    expect(rail.isOpen, isFalse);
    expect(page(tester), const Rect.fromLTWH(0, 0, 500, 600));
    expect(railRect(tester).right, lessThanOrEqualTo(-12));
    expect(find.semantics.byLabel('Go'), findsNothing);

    final menu = Focus.of(tester.element(find.text('Menu')));
    expect(menu.hasPrimaryFocus, isTrue);
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    expect(railRect(tester), const Rect.fromLTWH(0, 0, 64, 600));
    expect(
      Focus.of(tester.element(find.text('Go'))).hasPrimaryFocus,
      isTrue,
      reason: 'the focus goes into the rail',
    );
    expect(find.semantics.byLabel('Menu'), findsNothing);

    // Wide over the page, and not remembered.
    rail.toggle();
    await tester.pumpAndSettle();
    expect(railRect(tester).width, 224);
    expect(page(tester).left, 0);
    expect(remembered, isEmpty);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(rail.isOpen, isFalse);
    expect(menu.hasPrimaryFocus, isTrue, reason: 'and comes back');

    // Escape does nothing to a closed one.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(rail.isOpen, isFalse);
  });

  testWidgets('a press beside it closes it', (tester) async {
    window(tester, 500);
    await tester.pumpWidget(app());
    rail.toggle();
    await tester.pumpAndSettle();
    expect(rail.isOpen, isTrue);
    await tester.tapAt(const Offset(400, 500));
    await tester.pumpAndSettle();
    expect(rail.isOpen, isFalse);
  });

  testWidgets('Escape closes one without buttons', (tester) async {
    window(tester, 500);
    await tester.pumpWidget(app(empty: true));
    rail.open();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(rail.isOpen, isFalse);
  });

  testWidgets('beside it there is always a place to press', (tester) async {
    window(tester, 200);
    await tester.pumpWidget(app());
    rail
      ..open()
      ..expand();
    await tester.pumpAndSettle();
    expect(railRect(tester).width, 160);
  });

  testWidgets('a wide window gets back what the reader chose there', (
    tester,
  ) async {
    window(tester, 1000);
    await tester.pumpWidget(app());
    rail.collapse();
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(500, 600);
    await tester.pumpAndSettle();
    rail
      ..open()
      ..expand();
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(1000, 600);
    await tester.pumpAndSettle();
    expect(rail.isOpen, isTrue);
    expect(rail.isCollapsed, isTrue);
    expect(remembered, [true]);

    // These are only for a narrow window.
    rail
      ..close()
      ..open();
    expect(rail.isOpen, isTrue);
    expect(rail.isCollapsed, isTrue);
  });

  testWidgets('from right to left it is at the right', (tester) async {
    window(tester, 1000);
    await tester.pumpWidget(app(direction: TextDirection.rtl));
    await tester.pumpAndSettle();
    expect(railRect(tester).right, 1000);
    expect(page(tester).right, 776);
  });

  testWidgets('nothing moves for a reader who wants less motion', (
    tester,
  ) async {
    window(tester, 1000);
    await tester.pumpWidget(app(still: true));
    await tester.pump();
    rail.collapse();
    await tester.pump();
    await tester.pump();
    expect(railRect(tester).width, 64);
  });

  testWidgets('the button matches the surface and shows the mouse', (
    tester,
  ) async {
    window(tester, 1000);
    final colors = RefractionThemeData.minimalLight().colors;
    Color? color(WidgetTester tester) =>
        (tester
                    .widget<Container>(
                      find
                          .descendant(
                            of: find.byType(AnimatedScale),
                            matching: find.byType(Container),
                          )
                          .first,
                    )
                    .decoration!
                as BoxDecoration)
            .color;
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(color(tester), colors.card);
    await tester.pumpWidget(app(tone: RefractionRailTone.tertiary));
    await tester.pumpAndSettle();
    expect(color(tester), colors.tertiary);
    await hover(tester, find.byType(AnimatedScale));
    expect(color(tester), colors.primary);
  });

  testWidgets('the button works from the keyboard and shows it', (
    tester,
  ) async {
    window(tester, 1000);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    Border border() =>
        (tester
                        .widget<Container>(
                          find
                              .descendant(
                                of: find.byType(AnimatedScale),
                                matching: find.byType(Container),
                              )
                              .first,
                        )
                        .decoration!
                    as BoxDecoration)
                .border!
            as Border;
    expect(border().top.width, 1);
    while (border().top.width == 1) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(rail.isCollapsed, isTrue);
  });

  testWidgets('it follows another controller', (tester) async {
    window(tester, 1000);
    await tester.pumpWidget(app());
    final other = RefractionCollapsibleRailController(collapsed: true);
    addTearDown(other.dispose);
    await tester.pumpWidget(app(controller: other));
    await tester.pumpAndSettle();
    expect(railRect(tester).width, 64);
    other.expand();
    await tester.pumpAndSettle();
    expect(railRect(tester).width, 224);
  });
}
