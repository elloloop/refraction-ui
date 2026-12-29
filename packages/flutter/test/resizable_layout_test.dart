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
    Axis orientation = Axis.horizontal,
    List<double>? defaultSizes,
    List<double>? minSizes,
    List<double>? maxSizes,
    List<RefractionResizablePaneOptions>? panes,
    List<bool>? collapsed,
    List<bool>? initialCollapsed,
    ValueChanged<List<bool>>? onCollapsedChanged,
    ValueChanged<List<double>>? onSizesChanged,
    List<String>? dividerLabels,
    TargetPlatform? platform,
    TextDirection textDirection = TextDirection.ltr,
    RefractionResizableLayoutStyle? style,
    List<RefractionComponentStyle<dynamic>> themed = const [],
  }) {
    return MaterialApp(
      key: key,
      theme: ThemeData(platform: platform),
      home: Scaffold(
        body: RefractionTheme(
          data: RefractionThemeData.light().copyWith(componentStyles: themed),
          child: Directionality(
            textDirection: textDirection,
            child: RefractionResizableLayout(
              orientation: orientation,
              defaultSizes: defaultSizes,
              minSizes: minSizes,
              maxSizes: maxSizes,
              panes: panes,
              collapsed: collapsed,
              initialCollapsed: initialCollapsed,
              onCollapsedChanged: onCollapsedChanged,
              onSizesChanged: onSizesChanged,
              dividerLabels: dividerLabels,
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

  testWidgets('keeps what is too large inside its pane', (tester) async {
    await tester.pumpWidget(buildTestWidget());
    expect(
      find.ancestor(
        of: find.byKey(const Key('pane_0')),
        matching: find.byType(ClipRect),
      ),
      findsWidgets,
    );
  });

  testWidgets('reads each divider between its two panes', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestWidget(
        textDirection: TextDirection.rtl,
        dividerLabels: const ['First line', 'Second line'],
        children: const [Text('one'), Text('two'), Text('three')],
      ),
    );
    final read = tester.semantics
        .simulatedAccessibilityTraversal()
        .map((node) => node.label)
        .where((label) => label.isNotEmpty)
        .toList();
    expect(read, ['one', 'First line', 'two', 'Second line', 'three']);
    handle.dispose();
  });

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
    // In an 800x600 window, horizontal layout, the line is 1px.
    // Available width = 800 - 1 = 799.
    // Each pane should be roughly 399.5.
    expect((pane0.width - pane1.width).abs(), lessThan(2.0));
  });

  testWidgets('respects custom defaultSizes', (WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget(defaultSizes: [30.0, 70.0]));
    final pane0 = tester.getSize(find.byKey(const Key('pane_0')));
    final pane1 = tester.getSize(find.byKey(const Key('pane_1')));

    // total width = 800 - 1 = 799
    // pane0 should be ~239.7, pane1 should be ~559.3
    expect(pane0.width, closeTo(239.7, 0.1));
    expect(pane1.width, closeTo(559.3, 0.1));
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
        onSizesChanged: (sizes) {
          resizeResult = sizes;
        },
      ),
    );

    final divider = find.byType(GestureDetector).first;

    // Drag the divider to the right by 100 pixels
    await tester.drag(divider, const Offset(100.0, 0.0));
    await tester.pumpAndSettle();

    expect(resizeResult, isNotNull);
    // 100px of 799 is ~12.52%
    // 50 + 12.52 = 62.52%
    expect(resizeResult![0], closeTo(62.52, 0.1));
    expect(resizeResult![1], closeTo(37.48, 0.1));
  });

  testWidgets('dragging divider resizes panes vertically', (
    WidgetTester tester,
  ) async {
    List<double>? resizeResult;

    await tester.pumpWidget(
      buildTestWidget(
        orientation: Axis.vertical,
        onSizesChanged: (sizes) {
          resizeResult = sizes;
        },
      ),
    );

    final divider = find.byType(GestureDetector).first;

    // Drag the divider down by 60 pixels
    await tester.drag(divider, const Offset(0.0, 60.0));
    await tester.pumpAndSettle();

    expect(resizeResult, isNotNull);
    // 60px of 599 (600 - 1) is ~10.02%
    // 50 + 10.02 = 60.02%
    expect(resizeResult![0], closeTo(60.02, 0.1));
    expect(resizeResult![1], closeTo(39.98, 0.1));
  });

  testWidgets('respects minSizes constraints', (WidgetTester tester) async {
    List<double>? resizeResult;

    await tester.pumpWidget(
      buildTestWidget(
        minSizes: [20.0, 30.0],
        defaultSizes: [50.0, 50.0],
        onSizesChanged: (sizes) {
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
        onSizesChanged: (sizes) {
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
        onSizesChanged: (value) => sizes = value,
      ),
    );
    final divider = find.byType(GestureDetector).first;
    final before = tester.getCenter(divider).dx;
    await tester.drag(divider, const Offset(100, 0));
    await tester.pumpAndSettle();
    expect(tester.getCenter(divider).dx, closeTo(before + 100, 1));
    // The first panel is on the right, so it has become smaller.
    expect(sizes![0], closeTo(37.48, 0.1));
  });

  testWidgets('from right to left it still goes down with the pointer', (
    tester,
  ) async {
    List<double>? sizes;
    await tester.pumpWidget(
      buildTestWidget(
        orientation: Axis.vertical,
        textDirection: TextDirection.rtl,
        onSizesChanged: (value) => sizes = value,
      ),
    );
    await tester.drag(find.byType(GestureDetector).first, const Offset(0, 60));
    await tester.pumpAndSettle();
    expect(sizes![0], closeTo(60.02, 0.1));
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
    expect(pane0(tester), closeTo(0.4 * 799, 1));
    await pointer.moveBy(const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(pane0(tester), closeTo(0.4 * 799, 1));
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
          onSizesChanged: (value) => sizes = value,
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
    // A finger needs more room than a mouse.
    expect(tester.getSize(find.byType(GestureDetector)).width, 24);
    final mouse = await hover(tester, find.byType(GestureDetector));
    expect(color(), colors.primary);
    await mouse.moveTo(Offset.zero);

    const themed = [
      RefractionResizableLayoutStyle(
        dividerColor: Color(0xFF112233),
        dividerExtent: 12,
        dividerGrabExtent: 30,
        dividerDuration: Duration(seconds: 1),
      ),
    ];
    await tester.pumpWidget(buildTestWidget(themed: themed));
    await tester.pumpAndSettle();
    expect(color(), const Color(0xFF112233));
    expect(line().duration, const Duration(seconds: 1));
    expect(pane0(tester), (800 - 12) / 2);
    expect(tester.getSize(find.byType(GestureDetector)).width, 30);

    await tester.pumpWidget(
      buildTestWidget(
        themed: themed,
        style: const RefractionResizableLayoutStyle(
          dividerColor: Color(0xFF445566),
          dividerWidth: 4,
          dividerGrabExtent: 40,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(color(), const Color(0xFF445566));
    expect(tester.getSize(find.byType(GestureDetector)).width, 40);
    expect(tester.getSize(find.byType(AnimatedContainer)).width, 4);
  });

  Finder pane(int index) => find.byKey(Key('pane_$index'));

  group('panels in px', () {
    const list = [
      RefractionResizablePaneOptions(
        defaultSize: .px(280),
        minSize: .px(200),
        maxSize: .percent(50),
      ),
      RefractionResizablePaneOptions(),
    ];

    testWidgets('keep them when the layout gets wider', (tester) async {
      await tester.pumpWidget(buildTestWidget(panes: list));
      expect(tester.getSize(pane(0)).width, 280);
      expect(tester.getSize(pane(1)).width, 800 - 1 - 280);
      tester.view.physicalSize = const Size(1200, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pump();
      expect(tester.getSize(pane(0)).width, 280);
      expect(tester.getSize(pane(1)).width, 1200 - 1 - 280);
    });

    testWidgets('are dragged to a number of px', (tester) async {
      List<double>? sizes;
      await tester.pumpWidget(
        buildTestWidget(panes: list, onSizesChanged: (value) => sizes = value),
      );
      await tester.drag(find.byType(GestureDetector), const Offset(60, 0));
      await tester.pump();
      expect(sizes, [340, 100]);
      expect(tester.getSize(pane(0)).width, 340);
      await tester.drag(find.byType(GestureDetector), const Offset(-300, 0));
      await tester.pump();
      expect(sizes, [200, 100]);
    });
  });

  group('panels that collapse', () {
    List<RefractionResizablePaneOptions> collapsible({double rail = 0}) => [
      RefractionResizablePaneOptions(
        defaultSize: const .px(280),
        minSize: const .px(200),
        collapsible: true,
        collapsedSize: .px(rail),
      ),
      const RefractionResizablePaneOptions(),
    ];

    testWidgets('close when the line is dragged far enough, and open again in '
        'the same drag', (tester) async {
      final said = <List<bool>>[];
      await tester.pumpWidget(
        buildTestWidget(panes: collapsible(), onCollapsedChanged: said.add),
      );
      final pointer = await tester.startGesture(
        tester.getCenter(find.byType(GestureDetector)),
      );
      await pointer.moveBy(const Offset(-170, 0));
      await tester.pump();
      expect(tester.getSize(pane(0)).width, 200);
      expect(said, isEmpty);
      await pointer.moveBy(const Offset(-20, 0));
      await tester.pump();
      expect(pane(0), findsNothing);
      expect(find.byKey(const Key('pane_0'), skipOffstage: false), findsOne);
      expect(tester.getSize(pane(1)).width, 799);
      await pointer.moveBy(const Offset(150, 0));
      await tester.pump();
      expect(tester.getSize(pane(0)).width, 240);
      await pointer.up();
      expect(said, [
        [true, false],
        [false, false],
      ]);
    });

    testWidgets('close and open with Enter, and keep what is in them', (
      tester,
    ) async {
      final said = <List<bool>>[];
      final field = TextEditingController();
      addTearDown(field.dispose);
      await tester.pumpWidget(
        buildTestWidget(
          panes: collapsible(),
          onCollapsedChanged: said.add,
          children: [
            const _Counter(key: Key('pane_0')),
            TextField(key: const Key('pane_1'), controller: field),
          ],
        ),
      );
      await tester.tap(find.text('0'));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(_focusOf(tester, find.byType(GestureDetector).last), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(said.single, [true, false]);
      expect(find.text('1'), findsNothing);
      // The keyboard goes past what is closed.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(find.text('1'), findsOne);
      expect(tester.getSize(pane(0)).width, 280);
    });

    testWidgets('leave a strip that can still be used', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          panes: collapsible(rail: 48),
          initialCollapsed: [true, false],
          children: const [
            _Counter(key: Key('pane_0')),
            SizedBox(key: Key('pane_1')),
          ],
        ),
      );
      expect(tester.getSize(pane(0)).width, 48);
      await tester.tap(find.text('0'));
      await tester.pump();
      expect(find.text('1'), findsOne);
    });

    testWidgets('are closed by the app when it keeps track of them', (
      tester,
    ) async {
      final said = <List<bool>>[];
      Widget build(bool closed) => buildTestWidget(
        panes: collapsible(),
        collapsed: [closed, false],
        onCollapsedChanged: said.add,
      );
      await tester.pumpWidget(build(true));
      expect(pane(0), findsNothing);
      await tester.pumpWidget(build(false));
      expect(tester.getSize(pane(0)).width, 280);
      // It says so, and stays open until the app closes it.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(said, [
        [true, false],
      ]);
      expect(tester.getSize(pane(0)).width, 280);
    });

    testWidgets('open for a screen reader, which hears where the line stands', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        buildTestWidget(panes: collapsible(), initialCollapsed: [true, false]),
      );
      final divider = find.semantics.byLabel('Resize');
      expect(
        divider.evaluate().single,
        isSemantics(value: '0%', increasedValue: '35%', hasTapAction: true),
      );
      tester.semantics.increase(divider);
      await tester.pump();
      expect(tester.getSize(pane(0)).width, 280);
      tester.semantics.tap(divider);
      await tester.pump();
      expect(pane(0), findsNothing);
      handle.dispose();
    });

    testWidgets('can be grabbed with all of the area at the edge', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          buildTestWidget(
            key: ValueKey(direction),
            textDirection: direction,
            panes: collapsible(),
            initialCollapsed: [true, false],
          ),
        );
        final area = tester.getRect(find.byType(GestureDetector));
        final line = tester.getRect(find.byType(AnimatedContainer));
        if (direction == TextDirection.ltr) {
          expect((area.left, area.right, line.left), (0, 24, 0));
        } else {
          expect((area.left, area.right, line.right), (776, 800, 800));
        }
      }
    });
  });

  group('a panel that comes and goes', () {
    Widget build({required bool list, List<double>? defaultSizes}) =>
        buildTestWidget(
          defaultSizes: defaultSizes,
          children: [
            if (list) const _Counter(key: Key('pane_0')),
            const _Counter(key: Key('pane_1')),
          ],
        );

    testWidgets('has its size again when it returns', (tester) async {
      await tester.pumpWidget(build(list: true));
      await tester.drag(
        find.byKey(const ValueKey(('divider', 0))),
        const Offset(-159.8, 0),
      );
      await tester.pump();
      expect(pane0(tester), closeTo(0.3 * 799, 0.1));
      await tester.tap(find.text('0').last);
      await tester.pumpWidget(build(list: false));
      expect(tester.getSize(pane(1)).width, 800);
      // The one that stayed is the same one.
      expect(find.text('1'), findsOne);
      await tester.pumpWidget(build(list: true));
      expect(pane0(tester), closeTo(0.3 * 799, 0.1));
      expect(tester.getSize(pane(1)).width, closeTo(0.7 * 799, 0.1));
    });

    testWidgets('has the size that the app gives until a line was moved', (
      tester,
    ) async {
      await tester.pumpWidget(build(list: false));
      await tester.pumpWidget(build(list: true, defaultSizes: [30, 70]));
      expect(pane0(tester), closeTo(0.3 * 799, 0.1));
    });
  });

  testWidgets('a mouse needs less room to grab the line, which takes none', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestWidget(platform: TargetPlatform.macOS));
    expect(tester.getSize(find.byType(GestureDetector)).width, 9);
    expect(tester.getSize(find.byType(AnimatedContainer)).width, 1);
    expect(tester.getRect(pane(0)).right, 399.5);
    expect(tester.getRect(pane(1)).left, 400.5);
  });

  testWidgets('a finger moves the line, not the page that can be swiped', (
    tester,
  ) async {
    List<double>? sizes;
    final pages = PageController();
    addTearDown(pages.dispose);
    await tester.pumpWidget(
      themed(
        PageView(
          controller: pages,
          children: [
            RefractionResizableLayout(
              onSizesChanged: (value) => sizes = value,
              children: const [SizedBox(), SizedBox()],
            ),
            const SizedBox(),
          ],
        ),
      ),
    );
    final divider = find.byKey(const ValueKey(('divider', 0)));
    final before = tester.getCenter(divider).dx;
    await tester.drag(divider, const Offset(-100, 0));
    await tester.pumpAndSettle();
    expect(pages.offset, 0);
    // The line is under the finger, as if there had been no page.
    expect(tester.getCenter(divider).dx, closeTo(before - 100, 0.5));
    expect(sizes![0], closeTo(37.48, 0.1));
  });

  testWidgets('each line can have a name of its own', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestWidget(
        dividerLabels: ['Width of the list'],
        children: const [SizedBox(), SizedBox(), SizedBox()],
      ),
    );
    expect(find.semantics.byLabel('Width of the list'), findsOne);
    expect(find.semantics.byLabel('Resize'), findsOne);
    handle.dispose();
  });

  testWidgets('the former names still work', (tester) async {
    List<double>? sizes;
    final layout = RefractionResizableLayout(
      // ignore: deprecated_member_use_from_same_package
      direction: Axis.vertical,
      // ignore: deprecated_member_use_from_same_package
      onResize: (value) => sizes = value,
      children: const [SizedBox(), SizedBox()],
    );
    await tester.pumpWidget(themed(layout));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    expect(sizes, [55, 45]);
    // ignore: deprecated_member_use_from_same_package
    expect(layout.direction, Axis.vertical);
    // ignore: deprecated_member_use_from_same_package
    expect(layout.onResize, layout.onSizesChanged);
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
            onSizesChanged: (s) => sizes = s,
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

  testWidgets('without a set height it is as high as its highest pane', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light(),
          child: const Scaffold(
            body: SingleChildScrollView(
              child: RefractionResizableLayout(
                children: [
                  SizedBox(key: Key('low'), height: 40),
                  SizedBox(key: Key('high'), height: 120),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(RefractionResizableLayout)).height, 120);
    expect(tester.getSize(find.byKey(const Key('low'))).height, 120);
  });
}

bool _focusOf(WidgetTester tester, Finder finder) =>
    Focus.of(tester.element(finder)).hasFocus;

/// Counts how often it was pressed.
class _Counter extends StatefulWidget {
  const _Counter({super.key});

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => setState(() => _count++),
    child: Center(child: Text('$_count')),
  );
}
