import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/canvas_frame.dart';

void main() {
  Widget app(Widget child) => MaterialApp(
    home: RefractionTheme(
      data: RefractionThemeData.minimalLight(),
      child: Scaffold(body: child),
    ),
  );

  Widget frame(Widget child) => CanvasFrame(
    semanticLabel: 'Diagram',
    background: Colors.white,
    borderColor: null,
    borderWidth: 1,
    borderRadius: null,
    height: 320,
    child: child,
  );

  testWidgets('is as high as it says in a box with more room', (tester) async {
    await tester.pumpWidget(
      app(Column(children: [frame(const SizedBox.expand())])),
    );
    expect(tester.getSize(find.byType(CanvasFrame)).height, 320);
    await tester.pumpWidget(
      app(Align(alignment: Alignment.topLeft, child: frame(const SizedBox()))),
    );
    expect(tester.getSize(find.byType(CanvasFrame)).height, 320);
  });

  testWidgets('takes the height that what holds it gives it', (tester) async {
    await tester.pumpWidget(
      app(SizedBox(height: 500, child: frame(const SizedBox()))),
    );
    expect(tester.getSize(find.byType(CanvasFrame)).height, 500);
  });

  group('a drag on a canvas in a page that scrolls', () {
    late ScrollController page;
    late FocusNode focus;
    var moved = Offset.zero;
    var scale = 1.0;
    var taps = 0;

    setUp(() {
      page = ScrollController();
      focus = FocusNode();
      moved = Offset.zero;
      scale = 1;
      taps = 0;
    });
    tearDown(() {
      page.dispose();
      focus.dispose();
    });

    Future<void> show(WidgetTester tester) => tester.pumpWidget(
      app(
        ListView(
          controller: page,
          children: [
            Focus(
              focusNode: focus,
              child: CanvasDrag(
                focusNode: focus,
                onUpdate: (details) {
                  moved += details.focalPointDelta;
                  scale = details.scale;
                },
                child: Container(
                  height: 300,
                  color: Colors.white,
                  alignment: Alignment.topLeft,
                  child: GestureDetector(
                    onTap: () => taps++,
                    child: const SizedBox(
                      width: 100,
                      height: 50,
                      child: Text('node'),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2000),
          ],
        ),
      ),
    );

    testWidgets('moves the canvas and not the page', (tester) async {
      await show(tester);
      final finger = await tester.startGesture(const Offset(200, 200));
      for (var i = 0; i < 10; i++) {
        await finger.moveBy(const Offset(0, -10));
      }
      await finger.up();
      await tester.pumpAndSettle();
      expect(page.offset, 0);
      expect(moved.dy, lessThan(-60));
    });

    testWidgets('leaves a press that hardly moves to what is pressed', (
      tester,
    ) async {
      await show(tester);
      final finger = await tester.startGesture(
        tester.getCenter(find.text('node')),
      );
      await finger.moveBy(const Offset(0, 3));
      await finger.up();
      await tester.pump();
      expect(taps, 1);
      expect(focus.hasFocus, isTrue);
    });

    testWidgets('zooms with two fingers', (tester) async {
      await show(tester);
      final one = await tester.startGesture(const Offset(200, 200));
      final two = await tester.startGesture(const Offset(300, 200));
      await two.moveBy(const Offset(50, 0));
      await two.moveBy(const Offset(50, 0));
      await one.up();
      await two.up();
      expect(scale, greaterThan(1));
    });
  });
}
