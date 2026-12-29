import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/roving_grid.dart';

void main() {
  int? go(
    LogicalKeyboardKey key,
    int from, {
    int count = 10,
    List<int>? groups,
    bool toEdge = false,
    TextDirection direction = TextDirection.ltr,
  }) => RovingGridFocus.next(
    key,
    from: from,
    count: count,
    columns: 4,
    groups: groups,
    toEdge: toEdge,
    direction: direction,
  );

  test('the keys go through the rows of a grid', () {
    expect(go(LogicalKeyboardKey.arrowRight, 3), 4);
    expect(go(LogicalKeyboardKey.arrowRight, 9), 9);
    expect(go(LogicalKeyboardKey.arrowLeft, 4), 3);
    expect(go(LogicalKeyboardKey.arrowLeft, 0), 0);
    expect(
      go(LogicalKeyboardKey.arrowLeft, 0, direction: TextDirection.rtl),
      1,
    );
    expect(go(LogicalKeyboardKey.arrowDown, 1), 5);
    expect(go(LogicalKeyboardKey.arrowDown, 7), 9, reason: 'a short last row');
    expect(go(LogicalKeyboardKey.arrowDown, 8), 8);
    expect(go(LogicalKeyboardKey.arrowUp, 9), 5);
    expect(go(LogicalKeyboardKey.arrowUp, 2), 2);
    expect(go(LogicalKeyboardKey.home, 6), 4);
    expect(go(LogicalKeyboardKey.end, 6), 7);
    expect(go(LogicalKeyboardKey.end, 8), 9);
    expect(go(LogicalKeyboardKey.home, 6, toEdge: true), 0);
    expect(go(LogicalKeyboardKey.end, 6, toEdge: true), 9);
    expect(go(LogicalKeyboardKey.keyA, 6), isNull);
    expect(go(LogicalKeyboardKey.home, 0, count: 0), isNull);
  });

  test('each group begins a row of its own', () {
    // 0 1 | 2 3 4 5 / 6 | 7 8 9
    const groups = [2, 5, 0, 3];
    int? move(LogicalKeyboardKey key, int from) =>
        go(key, from, groups: groups);
    expect(move(LogicalKeyboardKey.arrowRight, 1), 2);
    expect(move(LogicalKeyboardKey.arrowDown, 1), 3);
    expect(move(LogicalKeyboardKey.arrowDown, 5), 6);
    expect(move(LogicalKeyboardKey.arrowDown, 6), 7);
    expect(move(LogicalKeyboardKey.arrowDown, 8), 8);
    expect(move(LogicalKeyboardKey.arrowUp, 9), 6);
    expect(move(LogicalKeyboardKey.arrowUp, 5), 1);
    expect(move(LogicalKeyboardKey.arrowUp, 1), 1);
    expect(move(LogicalKeyboardKey.home, 4), 2);
    expect(move(LogicalKeyboardKey.end, 0), 1);
    expect(move(LogicalKeyboardKey.end, 6), 6);
  });

  testWidgets('with Alt held a key is left to the browser', (tester) async {
    final grid = RovingGridFocus()..resize(4);
    addTearDown(grid.dispose);
    const event = KeyDownEvent(
      physicalKey: PhysicalKeyboardKey.arrowRight,
      logicalKey: LogicalKeyboardKey.arrowRight,
      timeStamp: Duration.zero,
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    expect(
      grid.onKey(event, columns: 4, direction: TextDirection.ltr),
      KeyEventResult.ignored,
    );
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    expect(
      grid.onKey(event, columns: 4, direction: TextDirection.ltr),
      KeyEventResult.handled,
    );
  });
}
