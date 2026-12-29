import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/keyboard_scroll_region.dart';
import 'package:refraction_ui/src/internal/selectable_words.dart';

void main() {
  late ScrollController scroll;

  setUp(() => scroll = ScrollController());
  tearDown(() => scroll.dispose());

  /// A region 200 high over rows of 2000.
  Widget region({double? ringGap, bool homeAndEnd = true}) => MaterialApp(
    home: RefractionTheme(
      data: RefractionThemeData.minimalLight(),
      child: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 200,
            height: 200,
            child: KeyboardScrollRegion(
              vertical: scroll,
              ringGap: ringGap,
              homeAndEnd: homeAndEnd,
              child: SelectableWords(
                child: SingleChildScrollView(
                  controller: scroll,
                  child: const SizedBox(
                    height: 2000,
                    width: 200,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Text('words'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Future<double> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
    return scroll.offset;
  }

  Future<void> focus(WidgetTester tester, Widget widget) async {
    await tester.pumpWidget(widget);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
  }

  testWidgets('scrolls with the keys of a browser', (tester) async {
    await focus(tester, region());
    expect(await press(tester, LogicalKeyboardKey.arrowDown), 40);
    expect(await press(tester, LogicalKeyboardKey.arrowUp), 0);
    expect(await press(tester, LogicalKeyboardKey.space), 175);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    expect(await press(tester, LogicalKeyboardKey.space), 0);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(await press(tester, LogicalKeyboardKey.pageDown), 175);
    expect(await press(tester, LogicalKeyboardKey.end), 1800);
    expect(await press(tester, LogicalKeyboardKey.home), 0);
  });

  testWidgets('is a Tab stop without anything to scroll only where asked', (
    tester,
  ) async {
    for (final keeps in [false, true]) {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.minimalLight(),
            child: Scaffold(
              body: KeyboardScrollRegion(
                key: ValueKey(keeps),
                focusNode: node,
                keepsTabStop: keeps,
                child: const Text('short'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(node.hasPrimaryFocus, keeps);
    }
  });

  testWidgets('leaves Home and End to an owner that asks', (tester) async {
    await focus(tester, region(homeAndEnd: false));
    expect(await press(tester, LogicalKeyboardKey.end), 0);
  });

  testWidgets('goes on answering its keys after its words are pressed', (
    tester,
  ) async {
    await tester.pumpWidget(region());
    await tester.pumpAndSettle();
    await tester.tap(find.text('words'), kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus, isA<SelectionFocusNode>());
    expect(await press(tester, LogicalKeyboardKey.arrowDown), 40);
  });

  Border ring(WidgetTester tester) =>
      tester
              .widgetList<DecoratedBox>(
                find.descendant(
                  of: find.byType(KeyboardScrollRegion),
                  matching: find.byType(DecoratedBox),
                ),
              )
              .map((box) => box.decoration)
              .whereType<BoxDecoration>()
              .firstWhere((decoration) => decoration.border != null)
              .border!
          as Border;

  testWidgets('draws its ring inside, or as far outside as asked', (
    tester,
  ) async {
    await focus(tester, region());
    expect(ring(tester).top.strokeAlign, BorderSide.strokeAlignInside);
    await focus(tester, region(ringGap: 2));
    expect(ring(tester).top.strokeAlign, greaterThan(1));
  });
}
