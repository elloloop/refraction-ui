import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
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
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.byIcon(Icons.remove), findsOneWidget);
    expect(find.byIcon(Icons.fit_screen), findsOneWidget);

    // Click zoom in button
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that onTransformChange was triggered
    expect(changedTransform, isNotNull);
    expect(changedTransform!.zoom, equals(1.25));
  });

  const node = Key('node');

  Widget canvas({
    double? zoom,
    double maxZoom = 4,
    CanvasBounds? bounds,
    ValueChanged<CanvasTransform>? onChange,
    RefractionInfiniteCanvasStyle? style,
  }) => Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 400,
      height: 300,
      child: RefractionInfiniteCanvas(
        zoom: zoom,
        maxZoom: maxZoom,
        contentBounds: bounds,
        onTransformChange: onChange,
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
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(place(tester).topLeft, const Offset(-50, -37.5));
    await tester.tap(find.byIcon(Icons.add), warnIfMissed: false);
    await tester.pump();
    expect(place(tester).topLeft, const Offset(-50, -37.5));
    await tester.tap(find.byIcon(Icons.remove));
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
    await tester.tap(find.byIcon(Icons.fit_screen));
    await tester.pump();
    expect(place(tester).center, const Offset(200, 150));
    expect(place(tester).width, 200);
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
    await tester.tap(find.byIcon(Icons.add));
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
