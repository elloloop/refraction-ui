import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(
          body: SizedBox(
            width: 500,
            height: 500,
            child: Stack(children: [child]),
          ),
        ),
      ),
    );
  }

  testWidgets('RefractionLiveCursors renders cursor labels and colors', (
    WidgetTester tester,
  ) async {
    final cursors = [
      const CursorData(
        id: 'c1',
        name: 'Alice',
        x: 50,
        y: 100,
        color: Colors.purple,
      ),
      const CursorData(id: 'c2', name: 'Bob', x: 150, y: 200),
    ];

    await tester.pumpWidget(
      buildTestApp(RefractionLiveCursors(cursors: cursors)),
    );

    // Verify name labels are rendered
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);

    // Verify correct positioning coordinates
    final Positioned alicePositioned = tester.widget(
      find
          .ancestor(of: find.text('Alice'), matching: find.byType(Positioned))
          .first,
    );
    expect(alicePositioned.left, equals(50));
    expect(alicePositioned.top, equals(100));
  });

  group('people come and go:', () {
    CursorData cursor(String id, {double x = 0, Color? color}) =>
        CursorData(id: id, name: id, x: x, y: 0, color: color);

    Color fillOf(WidgetTester tester, String name) => tester
        .widget<RefractionCursor>(find.widgetWithText(RefractionCursor, name))
        .color;

    testWidgets('who stays keeps their color, who is new gets a free one', (
      tester,
    ) async {
      Future<void> show(List<String> ids) => tester.pumpWidget(
        buildTestApp(
          RefractionLiveCursors(cursors: [for (final id in ids) cursor(id)]),
        ),
      );
      await show(['Ana', 'Ben', 'Cleo']);
      final ben = fillOf(tester, 'Ben');
      final cleo = fillOf(tester, 'Cleo');
      expect([ben, cleo], [cursorColors[1], cursorColors[2]]);

      await show(['Ben', 'Cleo', 'Dan']);
      expect(fillOf(tester, 'Ben'), ben);
      expect(fillOf(tester, 'Cleo'), cleo);
      expect([ben, cleo], isNot(contains(fillOf(tester, 'Dan'))));

      await show(['Ben', 'Ana']);
      expect(fillOf(tester, 'Ana'), cursorColors[0]);
    });

    test('an own color is left alone and given to nobody else', () {
      final colors = assignCursorColors([
        cursor('a', color: cursorColors[1]),
        cursor('b'),
      ]);
      expect(colors.first, cursorColors[1]);
      expect(colors.last, isNot(cursorColors[1]));
    });

    testWidgets('one person can be here twice', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          RefractionLiveCursors(
            cursors: [cursor('Ana'), cursor('Ana', x: 200)],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Ana'), findsNWidgets(2));
    });
  });

  group('a cursor', () {
    Widget at(double x, {bool still = false, TextDirection? direction}) =>
        buildTestApp(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: still),
              child: Directionality(
                textDirection: direction ?? TextDirection.ltr,
                child: Stack(
                  children: [
                    RefractionLiveCursors(
                      cursors: [CursorData(id: 'a', name: 'Ana', x: x, y: 0)],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
    double left(WidgetTester tester) =>
        tester.getTopLeft(find.byType(CustomPaint).last).dx;

    testWidgets('glides to its next place', (tester) async {
      await tester.pumpWidget(at(0));
      final start = left(tester);
      await tester.pumpWidget(at(100));
      await tester.pump(const Duration(milliseconds: 50));
      expect(left(tester) - start, closeTo(50, 1));
      await tester.pump(const Duration(milliseconds: 50));
      expect(left(tester) - start, 100);
    });

    testWidgets('goes there at once under less motion', (tester) async {
      await tester.pumpWidget(at(0, still: true));
      final start = left(tester);
      await tester.pumpWidget(at(100, still: true));
      await tester.pump();
      expect(left(tester) - start, 100);
    });

    testWidgets('has its name at the right in every language', (tester) async {
      await tester.pumpWidget(at(200, direction: TextDirection.rtl));
      expect(tester.getTopLeft(find.text('Ana')).dx, greaterThan(left(tester)));
    });

    testWidgets('is not read out', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(at(0));
      expect(find.bySemanticsLabel('Ana'), findsNothing);
      handle.dispose();
    });
  });

  expectReadableInEveryTheme(
    'the name on every cursor color',
    () => SizedBox(
      height: 640,
      child: Stack(
        children: [
          RefractionLiveCursors(
            cursors: [
              for (final (index, _) in cursorColors.indexed)
                CursorData(
                  id: '$index',
                  name: 'Person $index',
                  x: 40,
                  y: 70.0 * index,
                ),
            ],
          ),
        ],
      ),
    ),
  );

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final data = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionLiveCursorsStyle(foreground: themed, maxWidth: 60),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: const Stack(
            children: [
              RefractionLiveCursors(
                cursors: [
                  CursorData(id: 'a', name: 'A name far too long', x: 0, y: 0),
                ],
                style: RefractionLiveCursorsStyle(foreground: own),
              ),
            ],
          ),
        ),
      ),
    );
    final name = find.text('A name far too long');
    expect(tester.widget<Text>(name).style!.color, own);
    // 60 less the room of 8 on both sides, from the theme's tokens.
    expect(tester.getSize(name).width, 44);
  });

  testWidgets('a cursor without a name has no label', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionCursor(name: '', x: 0, y: 0, color: Colors.red),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(RefractionCursor),
        matching: find.byType(Text),
      ),
      findsNothing,
    );
  });

  testWidgets('a name reads the way its first letter does', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionCursor(name: 'שלום', x: 0, y: 0, color: Colors.red),
      ),
    );
    final name = tester.widget<Text>(find.text('שלום'));
    expect(name.textDirection, TextDirection.rtl);
    expect(tester.getSize(find.text('שלום')).height, 16);
  });
}
