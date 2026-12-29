import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/code_scroll.dart';

void main() {
  Widget app(Widget child) => MaterialApp(
    home: RefractionTheme(
      data: RefractionThemeData.minimalLight(),
      child: Scaffold(body: child),
    ),
  );

  test('draws a tab out to the next tab stop', () {
    expect(expandTabs('\ta', 2), '  a');
    expect(expandTabs('a\tb', 2), 'a b');
    expect(expandTabs('ab\tc', 4), 'ab  c');
    expect(expandTabs('abc\n\td', 2), 'abc\n  d');
    expect(expandTabs('no tabs', 2), 'no tabs');
  });

  testWidgets('sets tabs two columns apart, as the web does', (tester) async {
    await tester.pumpWidget(app(const CodeScroll(code: '\treturn;')));
    expect(
      find.textContaining('  return;', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('scrolls long code under a finger', (tester) async {
    await tester.pumpWidget(app(CodeScroll(code: 'var a = 1; ' * 40)));
    await tester.pumpAndSettle();
    final scrolls = tester.state<ScrollableState>(find.byType(Scrollable));
    await tester.drag(find.byType(CodeScroll), const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(scrolls.position.pixels, greaterThan(0));
  });

  testWidgets('has code that can be selected, and a thin scrollbar', (
    tester,
  ) async {
    await tester.pumpWidget(app(const CodeScroll(code: 'var a = 1;')));
    expect(find.byType(SelectionArea), findsOneWidget);
    expect(tester.widget<RawScrollbar>(find.byType(RawScrollbar)).thickness, 6);
  });
}
