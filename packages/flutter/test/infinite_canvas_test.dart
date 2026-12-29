import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

import 'line_icon_find.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('RefractionInfiniteCanvas renders child and zoom controls', (
    WidgetTester tester,
  ) async {
    CanvasTransform? changedTransform;

    await tester.pumpWidget(
      buildTestApp(
        RefractionInfiniteCanvas(
          showGrid: true,
          showControls: true,
          onTransformChange: (t) => changedTransform = t,
          child: const SizedBox(
            width: 100,
            height: 100,
            key: Key('canvas-child'),
          ),
        ),
      ),
    );

    // Verify child is rendered
    expect(find.byKey(const Key('canvas-child')), findsOneWidget);

    // Verify zoom controls are rendered
    expect(findLineIcon(RefractionIcons.canvasZoomIn), findsOneWidget);
    expect(findLineIcon(RefractionIcons.canvasZoomOut), findsOneWidget);
    expect(findLineIcon(RefractionIcons.canvasFit), findsOneWidget);

    // Click zoom in button
    await tester.tap(findLineIcon(RefractionIcons.canvasZoomIn));
    await tester.pump();

    // Verify that onTransformChange was triggered
    expect(changedTransform, isNotNull);
    expect(changedTransform!.zoom, equals(1.25));
  });

  const node = Key('node');

  Widget canvas({
    double? zoom,
    double maxZoom = 4,
    bool pan = true,
    CanvasBounds? bounds,
    ValueChanged<CanvasTransform>? onChange,
    RefractionInfiniteCanvasLabels labels =
        const RefractionInfiniteCanvasLabels(),
    RefractionInfiniteCanvasStyle? style,
  }) => Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 400,
      height: 300,
      child: RefractionInfiniteCanvas(
        zoom: zoom,
        maxZoom: maxZoom,
        pan: pan,
        contentBounds: bounds,
        onTransformChange: onChange,
        labels: labels,
        showGrid: true,
        showControls: true,
        style: style,
        child: const SizedBox.square(
          key: node,
          dimension: 100,
          child: ColoredBox(color: Color(0xFF123456)),
        ),
      ),
    ),
  );

  Rect place(WidgetTester tester) => Rect.fromPoints(
    tester.getTopLeft(find.byKey(node)),
    tester.getBottomRight(find.byKey(node)),
  );

  expectReadableInEveryTheme(
    'a canvas with a grid and zoom buttons',
    () => const SizedBox(
      width: 320,
      height: 240,
      child: RefractionInfiniteCanvas(
        showGrid: true,
        showControls: true,
        child: SizedBox(width: 200, child: Text('A node on the canvas')),
      ),
    ),
  );

  testWidgets('a drag moves the content', (tester) async {
    await tester.pumpWidget(buildTestApp(canvas()));
    await tester.dragFrom(const Offset(200, 200), const Offset(60, 30));
    await tester.pump();
    final moved = place(tester).topLeft;
    expect(moved.dx, greaterThan(0));
    expect(moved.dy, greaterThan(0));
    expect(place(tester).size, const Size(100, 100));
  });

  testWidgets('a drag in a page that scrolls moves the canvas, not the page', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        SingleChildScrollView(
          child: Column(children: [canvas(), const SizedBox(height: 1000)]),
        ),
      ),
    );
    await tester.dragFrom(const Offset(200, 200), const Offset(0, -60));
    await tester.pump();
    expect(tester.getTopLeft(find.byType(RefractionInfiniteCanvas)).dy, 0);
    expect(place(tester).top, -60);
  });

  testWidgets('what is on the canvas can be dragged itself', (tester) async {
    var dragged = Offset.zero;
    await tester.pumpWidget(
      buildTestApp(
        RefractionInfiniteCanvas(
          child: SizedBox(
            width: 100,
            height: 100,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanUpdate: (details) => dragged += details.delta,
            ),
          ),
        ),
      ),
    );
    final thing = find.byType(GestureDetector).last;
    final before = tester.getTopLeft(thing);
    await tester.drag(thing, const Offset(60, 30));
    await tester.pump();
    expect(dragged, const Offset(60, 30));
    expect(tester.getTopLeft(thing), before);
  });

  testWidgets('the right button does not drag', (tester) async {
    await tester.pumpWidget(buildTestApp(canvas()));
    final gesture = await tester.startGesture(
      const Offset(200, 200),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );
    await gesture.moveBy(const Offset(60, 30));
    await gesture.up();
    await tester.pump();
    expect(place(tester).topLeft, Offset.zero);
  });

  testWidgets('a click gives the canvas the keys and draws no ring', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(canvas()));
    await tester.tapAt(const Offset(200, 200), kind: PointerDeviceKind.mouse);
    await tester.pump();
    final ring = find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).border?.top.color ==
              RefractionThemeData.minimalLight().colors.ring,
    );
    expect(ring, findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(place(tester).left, -40);
  });

  testWidgets('a zoom button at its end keeps the focus', (tester) async {
    await tester.pumpWidget(buildTestApp(canvas(maxZoom: 1.25)));
    FocusNode node() =>
        Focus.of(tester.element(findLineIcon(RefractionIcons.canvasZoomIn)));
    node().requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(node().hasPrimaryFocus, isTrue);
  });

  testWidgets('the fit button measures what the child draws', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const SizedBox(
          width: 400,
          height: 300,
          child: RefractionInfiniteCanvas(
            showControls: true,
            child: SizedBox(
              width: 400,
              height: 300,
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox.square(
                  key: node,
                  dimension: 100,
                  child: ColoredBox(color: Color(0xFF123456)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(findLineIcon(RefractionIcons.canvasFit));
    await tester.pumpAndSettle();
    final middle =
        place(tester).center -
        tester.getTopLeft(find.byType(RefractionInfiniteCanvas));
    expect(middle.dx, moreOrLessEquals(200, epsilon: 1));
    expect(middle.dy, moreOrLessEquals(150, epsilon: 1));
  });

  testWidgets('the wheel zooms around the pointer', (tester) async {
    await tester.pumpWidget(buildTestApp(canvas()));
    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    mouse.hover(const Offset(100, 100));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, -200)));
    await tester.pump();
    // The corner under the pointer stays; the one away from it moves off.
    expect(place(tester).bottomRight.dx, moreOrLessEquals(100, epsilon: 0.01));
    expect(place(tester).left, lessThan(0));
  });

  testWidgets('a button zooms around the middle and stops at the end', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(canvas(maxZoom: 1.25)));
    await tester.tap(findLineIcon(RefractionIcons.canvasZoomIn));
    await tester.pump();
    expect(place(tester).topLeft, const Offset(-50, -37.5));
    await tester.tap(
      findLineIcon(RefractionIcons.canvasZoomIn),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(place(tester).topLeft, const Offset(-50, -37.5));
    await tester.tap(findLineIcon(RefractionIcons.canvasZoomOut));
    await tester.pump();
    expect(place(tester).topLeft, Offset.zero);
  });

  testWidgets('the fit button puts the content in the middle', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        canvas(
          maxZoom: 2,
          bounds: const CanvasBounds(minX: 0, minY: 0, maxX: 100, maxY: 100),
        ),
      ),
    );
    await tester.tap(findLineIcon(RefractionIcons.canvasFit));
    await tester.pump();
    expect(place(tester).center, const Offset(200, 150));
    expect(place(tester).width, 200);
  });

  testWidgets('without bounds the fit button shows all of the child', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(canvas(maxZoom: 2)));
    await tester.dragFrom(const Offset(200, 200), const Offset(60, 30));
    await tester.tap(findLineIcon(RefractionIcons.canvasFit));
    await tester.pump();
    expect(place(tester).center, const Offset(200, 150));
    expect(place(tester).width, 200);
  });

  testWidgets('a pinch on a trackpad zooms around the pointer', (tester) async {
    await tester.pumpWidget(buildTestApp(canvas()));
    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    mouse.hover(const Offset(100, 100));
    await tester.sendEventToBinding(mouse.scale(1.5));
    await tester.pump();
    expect(place(tester).bottomRight, const Offset(100, 100));
    expect(place(tester).width, 150);
  });

  testWidgets('the wheel zooms a canvas that a drag does not move, and leaves '
      'a still one to the page', (tester) async {
    Future<double> widthAfterWheel(Widget child) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(buildTestApp(child));
      final mouse = TestPointer(1, PointerDeviceKind.mouse);
      mouse.hover(const Offset(100, 100));
      await tester.sendEventToBinding(mouse.scroll(const Offset(0, -200)));
      await tester.pump();
      return place(tester).width;
    }

    expect(await widthAfterWheel(canvas(pan: false)), greaterThan(100));
    expect(await widthAfterWheel(canvas(zoom: 1)), 100);
  });

  testWidgets('the canvas and its buttons have names, in your words', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(buildTestApp(canvas()));
    expect(find.bySemanticsLabel('Canvas'), findsOneWidget);
    for (final name in [
      'Zoom controls',
      'Zoom out',
      'Zoom in',
      'Fit to content',
    ]) {
      expect(find.bySemanticsLabel(name), findsOneWidget, reason: name);
    }

    await tester.pumpWidget(
      buildTestApp(
        canvas(
          labels: const RefractionInfiniteCanvasLabels(
            zoomControls: 'Zoom',
            zoomOut: 'Verkleinern',
            zoomIn: 'Vergrößern',
            fit: 'Alles zeigen',
          ),
        ),
      ),
    );
    for (final name in ['Zoom', 'Verkleinern', 'Vergrößern', 'Alles zeigen']) {
      expect(find.bySemanticsLabel(name), findsOneWidget, reason: name);
    }
    expect(find.bySemanticsLabel('Zoom in'), findsNothing);
    semantics.dispose();
  });

  testWidgets('an arrow key of a shortcut does not move the canvas', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(canvas()));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    for (final modifier in [
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.metaLeft,
      LogicalKeyboardKey.altLeft,
    ]) {
      await tester.sendKeyDownEvent(modifier);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(modifier);
    }
    await tester.pump();
    expect(place(tester).topLeft, Offset.zero);
  });

  testWidgets('the zoom buttons are at the end of the reading direction', (
    tester,
  ) async {
    Future<double> middle(TextDirection direction) async {
      await tester.pumpWidget(
        buildTestApp(Directionality(textDirection: direction, child: canvas())),
      );
      return tester.getCenter(findLineIcon(RefractionIcons.canvasZoomIn)).dx;
    }

    expect(await middle(TextDirection.ltr), greaterThan(200));
    expect(await middle(TextDirection.rtl), lessThan(200));
  });

  testWidgets('the zoom buttons are 28 pixels, and 44 for a finger', (
    tester,
  ) async {
    Future<double> step(TargetPlatform platform) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: platform),
          home: RefractionTheme(
            data: RefractionThemeData.minimalLight(),
            child: Scaffold(body: canvas()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getCenter(findLineIcon(RefractionIcons.canvasZoomIn)).dx -
          tester.getCenter(findLineIcon(RefractionIcons.canvasZoomOut)).dx;
    }

    expect(await step(TargetPlatform.macOS), 30);
    expect(await step(TargetPlatform.iOS), 44);
  });

  testWidgets('a style can say how long a zoom button takes to change', (
    tester,
  ) async {
    Duration motion() => RefractionTheme.of(
      tester.element(findLineIcon(RefractionIcons.canvasZoomIn)),
    ).data.motionDuration;
    await tester.pumpWidget(buildTestApp(canvas()));
    expect(motion(), RefractionThemeData.minimalLight().motionDuration);
    await tester.pumpWidget(
      buildTestApp(
        canvas(
          style: const RefractionInfiniteCanvasStyle(
            duration: Duration(milliseconds: 40),
          ),
        ),
      ),
    );
    expect(motion(), const Duration(milliseconds: 40));
  });

  testWidgets('the arrow keys move the canvas once it has the focus', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(canvas()));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(place(tester).topLeft, Offset.zero);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(place(tester).topLeft, const Offset(-40, -40));
  });

  testWidgets('a controlled canvas tells its owner and stays where it is', (
    tester,
  ) async {
    CanvasTransform? wanted;
    await tester.pumpWidget(
      buildTestApp(canvas(zoom: 1, onChange: (next) => wanted = next)),
    );
    await tester.tap(findLineIcon(RefractionIcons.canvasZoomIn));
    await tester.pump();
    expect(wanted, const CanvasTransform(zoom: 1.25, x: -50, y: -37.5));
    expect(place(tester).width, 100);
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final tokens = RefractionThemeData.minimalLight();
    Color? ground() => tester
        .widget<ColoredBox>(
          find
              .descendant(
                of: find.byType(RefractionInfiniteCanvas),
                matching: find.byType(ColoredBox),
              )
              .first,
        )
        .color;
    Future<void> show(
      RefractionThemeData data, [
      RefractionInfiniteCanvasStyle? style,
    ]) => tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: Scaffold(body: canvas(style: style)),
        ),
      ),
    );
    final branded = tokens.copyWith(
      componentStyles: const [RefractionInfiniteCanvasStyle(background: brand)],
    );

    await show(tokens);
    expect(ground(), tokens.colors.background);
    await show(branded);
    expect(ground(), brand);
    await show(branded, const RefractionInfiniteCanvasStyle(background: own));
    expect(ground(), own);
  });
}
