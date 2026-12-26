import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget buildTestWidget({
    Key? key,
    List<Widget>? children,
    Axis direction = Axis.horizontal,
    List<double>? defaultSizes,
    List<double>? minSizes,
    List<double>? maxSizes,
    ValueChanged<List<double>>? onResize,
    TextDirection textDirection = TextDirection.ltr,
    RefractionResizableLayoutStyle? style,
    List<RefractionComponentStyle<dynamic>> themed = const [],
  }) {
    return MaterialApp(
      key: key,
      home: Scaffold(
        body: RefractionTheme(
          data: RefractionThemeData.light().copyWith(componentStyles: themed),
          child: Directionality(
            textDirection: textDirection,
            child: RefractionResizableLayout(
              direction: direction,
              defaultSizes: defaultSizes,
              minSizes: minSizes,
              maxSizes: maxSizes,
              onResize: onResize,
              style: style,
              children:
                  children ??
                  [
                    Container(color: Colors.red, key: const Key('pane_0')),
                    Container(color: Colors.blue, key: const Key('pane_1')),
                  ],
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders children correctly', (WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget());
    expect(find.byKey(const Key('pane_0')), findsOneWidget);
    expect(find.byKey(const Key('pane_1')), findsOneWidget);
  });

  testWidgets('applies default equal sizes if no defaultSizes provided', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestWidget());
    final pane0 = tester.getSize(find.byKey(const Key('pane_0')));
    final pane1 = tester.getSize(find.byKey(const Key('pane_1')));
    // In an 800x600 window, horizontal layout, divider is 8px.
    // Available width = 800 - 8 = 792.
    // Each pane should be roughly 396.
    expect((pane0.width - pane1.width).abs(), lessThan(2.0));
  });

  testWidgets('respects custom defaultSizes', (WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget(defaultSizes: [30.0, 70.0]));
    final pane0 = tester.getSize(find.byKey(const Key('pane_0')));
    final pane1 = tester.getSize(find.byKey(const Key('pane_1')));

    // total width = 800 - 8 = 792
    // pane0 should be ~237.6, pane1 should be ~554.4
    expect(pane0.width, closeTo(237.6, 2.0));
    expect(pane1.width, closeTo(554.4, 2.0));
  });

  testWidgets('renders correct number of dividers', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestWidget(
        children: [
          Container(color: Colors.red, key: const Key('pane_0')),
          Container(color: Colors.blue, key: const Key('pane_1')),
          Container(color: Colors.green, key: const Key('pane_2')),
        ],
        defaultSizes: [30.0, 30.0, 40.0],
      ),
    );

    expect(find.byType(GestureDetector), findsNWidgets(2)); // Two dividers
  });

  testWidgets('dragging divider resizes panes horizontally', (
    WidgetTester tester,
  ) async {
    List<double>? resizeResult;

    await tester.pumpWidget(
      buildTestWidget(
        onResize: (sizes) {
          resizeResult = sizes;
        },
      ),
    );

    final divider = find.byType(GestureDetector).first;

    // Drag the divider to the right by 100 pixels
    await tester.drag(divider, const Offset(100.0, 0.0));
    await tester.pumpAndSettle();

    expect(resizeResult, isNotNull);
    // 100px of 792 is ~12.62%
    // 50 + 12.62 = 62.62%
    expect(resizeResult![0], closeTo(62.62, 1.0));
    expect(resizeResult![1], closeTo(37.37, 1.0));
  });

  testWidgets('dragging divider resizes panes vertically', (
    WidgetTester tester,
  ) async {
    List<double>? resizeResult;

    await tester.pumpWidget(
      buildTestWidget(
        direction: Axis.vertical,
        onResize: (sizes) {
          resizeResult = sizes;
        },
      ),
    );

    final divider = find.byType(GestureDetector).first;

    // Drag the divider down by 60 pixels
    await tester.drag(divider, const Offset(0.0, 60.0));
    await tester.pumpAndSettle();

    expect(resizeResult, isNotNull);
    // 60px of 592 (600 - 8) is ~10.13%
    // 50 + 10.13 = 60.13%
    expect(resizeResult![0], closeTo(60.13, 1.0));
    expect(resizeResult![1], closeTo(39.86, 1.0));
  });

  testWidgets('respects minSizes constraints', (WidgetTester tester) async {
    List<double>? resizeResult;

    await tester.pumpWidget(
      buildTestWidget(
        minSizes: [20.0, 30.0],
        defaultSizes: [50.0, 50.0],
        onResize: (sizes) {
          resizeResult = sizes;
        },
      ),
    );

    final divider = find.byType(GestureDetector).first;

    // Attempt to drag it far to the left, which would make pane 0 too small.
    await tester.drag(divider, const Offset(-400.0, 0.0));
    await tester.pumpAndSettle();

    // Pane 0's minimum size is 20%
    expect(resizeResult![0], closeTo(20.0, 0.1));
    expect(resizeResult![1], closeTo(80.0, 0.1));

    // Now drag it far to the right, which would make pane 1 too small.
    await tester.drag(divider, const Offset(800.0, 0.0));
    await tester.pumpAndSettle();

    // Pane 1's minimum size is 30%
    expect(resizeResult![1], closeTo(30.0, 0.1));
    expect(resizeResult![0], closeTo(70.0, 0.1));
  });

  testWidgets('respects maxSizes constraints', (WidgetTester tester) async {
    List<double>? resizeResult;

    await tester.pumpWidget(
      buildTestWidget(
        maxSizes: [60.0, 80.0],
        defaultSizes: [50.0, 50.0],
        onResize: (sizes) {
          resizeResult = sizes;
        },
      ),
    );

    final divider = find.byType(GestureDetector).first;

    // Attempt to drag it far to the right to exceed pane 0's max
    await tester.drag(divider, const Offset(400.0, 0.0));
    await tester.pumpAndSettle();

    expect(resizeResult![0], closeTo(60.0, 0.1));
    expect(resizeResult![1], closeTo(40.0, 0.1));
  });

  double pane0(WidgetTester tester) =>
      tester.getSize(find.byKey(const Key('pane_0'))).width;

  testWidgets('from right to left the line follows the pointer', (
    tester,
  ) async {
    List<double>? sizes;
    await tester.pumpWidget(
      buildTestWidget(
        textDirection: TextDirection.rtl,
        onResize: (value) => sizes = value,
      ),
    );
    final divider = find.byType(GestureDetector).first;
    final before = tester.getCenter(divider).dx;
    await tester.drag(divider, const Offset(100, 0));
    await tester.pumpAndSettle();
    expect(tester.getCenter(divider).dx, closeTo(before + 100, 1));
    // The first panel is on the right, so it has become smaller.
    expect(sizes![0], closeTo(37.37, 1));
  });

  testWidgets('from right to left it still goes down with the pointer', (
    tester,
  ) async {
    List<double>? sizes;
    await tester.pumpWidget(
      buildTestWidget(
        direction: Axis.vertical,
        textDirection: TextDirection.rtl,
        onResize: (value) => sizes = value,
      ),
    );
    await tester.drag(find.byType(GestureDetector).first, const Offset(0, 60));
    await tester.pumpAndSettle();
    expect(sizes![0], closeTo(60.13, 1));
  });

  testWidgets('a pointer that comes back from beyond a limit meets the line', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestWidget(minSizes: [40, 0]));
    final divider = find.byType(GestureDetector).first;
    final start = tester.getCenter(divider);
    final pointer = await tester.startGesture(
      start,
      kind: PointerDeviceKind.mouse,
    );
    await pointer.moveBy(const Offset(-10, 0));
    await pointer.moveBy(const Offset(-290, 0));
    await tester.pumpAndSettle();
    expect(pane0(tester), closeTo(0.4 * 792, 1));
    await pointer.moveBy(const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(pane0(tester), closeTo(0.4 * 792, 1));
    await pointer.up();
  });

  testWidgets('it moves with the arrow keys, Home and End', (tester) async {
    for (final direction in TextDirection.values) {
      List<double>? sizes;
      await tester.pumpWidget(
        buildTestWidget(
          key: ValueKey(direction),
          textDirection: direction,
          minSizes: [20, 30],
          onResize: (value) => sizes = value,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(sizes, direction == TextDirection.ltr ? [55, 45] : [45, 55]);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      expect(sizes, [20, 80]);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      expect(sizes, [70, 30]);
    }
  });

  testWidgets('a screen reader hears where it stands and can move it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestWidget(defaultSizes: [30, 70], minSizes: [28, 0]),
    );
    final divider = find.semantics.byLabel('Resize');
    expect(
      divider.evaluate().single,
      isSemantics(
        isSlider: true,
        value: '30%',
        increasedValue: '35%',
        decreasedValue: '28%',
      ),
    );
    tester.semantics.increase(divider);
    await tester.pump();
    expect(divider.evaluate().single, isSemantics(value: '35%'));
    handle.dispose();
  });

  testWidgets('its own style wins over the theme, and the theme over the '
      'tokens', (tester) async {
    final colors = RefractionThemeData.light().colors;
    AnimatedContainer line() =>
        tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
    Color? color() => (line().decoration! as BoxDecoration).color;

    await tester.pumpWidget(buildTestWidget());
    expect(color(), colors.border);
    expect(tester.getSize(find.byType(GestureDetector)).width, 8);
    final mouse = await hover(tester, find.byType(GestureDetector));
    expect(color(), colors.primary);
    await mouse.moveTo(Offset.zero);

    const themed = [
      RefractionResizableLayoutStyle(
        dividerColor: Color(0xFF112233),
        dividerExtent: 12,
      ),
    ];
    await tester.pumpWidget(buildTestWidget(themed: themed));
    await tester.pumpAndSettle();
    expect(color(), const Color(0xFF112233));
    expect(tester.getSize(find.byType(GestureDetector)).width, 12);

    await tester.pumpWidget(
      buildTestWidget(
        themed: themed,
        style: const RefractionResizableLayoutStyle(
          dividerColor: Color(0xFF445566),
          dividerWidth: 4,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(color(), const Color(0xFF445566));
    expect(tester.getSize(find.byType(GestureDetector)).width, 12);
    expect(tester.getSize(find.byType(AnimatedContainer)).width, 4);
  });

  expectReadableInEveryTheme(
    'a resizable layout',
    () => SizedBox(
      height: 200,
      child: RefractionResizableLayout(
        children: const [Text('The list'), Text('The message')],
      ),
    ),
  );

  group('Extensive bounds testing', () {
    for (int i = 0; i < 50; i++) {
      testWidgets('drag bounds iteration $i', (WidgetTester tester) async {
        List<double>? sizes;
        await tester.pumpWidget(
          buildTestWidget(
            defaultSizes: [50.0, 50.0],
            minSizes: [10.0, 10.0],
            onResize: (s) => sizes = s,
          ),
        );

        final divider = find.byType(GestureDetector).first;
        final offset = (i % 2 == 0) ? -10.0 * i : 10.0 * i;
        await tester.drag(divider, Offset(offset, 0.0));
        await tester.pumpAndSettle();

        if (sizes != null) {
          expect(sizes![0], greaterThanOrEqualTo(10.0));
          expect(sizes![1], greaterThanOrEqualTo(10.0));
        }
      });
    }
  });
}
