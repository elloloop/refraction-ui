import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/series_line_chart_math.dart';

void main() {
  const labels = ['Jan', 'Feb', 'Mar'];
  const series = [
    RefractionLineSeries(name: 'Revenue', data: [10, 20, 30]),
    RefractionLineSeries(name: 'Costs', data: [5, null]),
  ];

  Widget app(
    Widget child, {
    TextDirection direction = TextDirection.ltr,
    double width = 414,
    double textScale = 1,
  }) => MaterialApp(
    home: RefractionTheme(
      data: RefractionThemeData.minimalLight(),
      child: Directionality(
        textDirection: direction,
        child: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: Scaffold(
              body: SingleChildScrollView(
                child: Center(
                  child: SizedBox(width: width, child: child),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget chart({
    List<String> names = labels,
    List<RefractionLineSeries> lines = series,
    TextDirection direction = TextDirection.ltr,
    double width = 414,
    double textScale = 1,
  }) => app(
    RefractionSeriesLineChart(
      semanticLabel: 'Money by month',
      labels: names,
      series: lines,
    ),
    direction: direction,
    width: width,
    textScale: textScale,
  );

  final plot = find.descendant(
    of: find.byType(RefractionSeriesLineChart),
    matching: find.byType(Stack),
  );

  /// The category whose values the tooltip shows.
  String? shown(WidgetTester tester, [List<String> names = labels]) {
    for (final name in names) {
      if (find.text(name).evaluate().isNotEmpty) return name;
    }
    return null;
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
  }

  Future<void> focus(WidgetTester tester) async {
    await press(tester, LogicalKeyboardKey.tab);
  }

  group('niceScale', () {
    test('uses 1, 2 and 5 steps from zero', () {
      expect(niceScale(0, 5555).ticks, [0, 2000, 4000, 6000]);
      expect(niceScale(0, 100).ticks, [0, 50, 100]);
      expect(niceScale(0, 0.3).ticks, [0, 0.1, 0.2, 0.3]);
      expect(niceScale(0, 0).max, 1);
    });

    test('goes below zero for negative values', () {
      final scale = niceScale(-30, 70);
      expect((scale.min, scale.max), (-50, 100));
      expect(niceScale(-8, 0).max, 0);
    });

    test('keeps the last label and drops the one beside it', () {
      expect(thinnedIndices(4, 2), [0, 3]);
      expect(thinnedIndices(5, 2), [0, 2, 4]);
      expect(thinnedIndices(3, 1), [0, 1, 2]);
      expect(thinnedIndices(1, 4), [0]);
      expect(thinnedIndices(0, 1), isEmpty);
    });
  });

  testWidgets('names the lines in a legend that can be left out', (
    tester,
  ) async {
    await tester.pumpWidget(chart());
    expect(find.text('Revenue'), findsOneWidget);
    expect(find.text('Costs'), findsOneWidget);
    await tester.pumpWidget(
      app(
        const RefractionSeriesLineChart(
          semanticLabel: 'x',
          labels: labels,
          series: series,
          showLegend: false,
        ),
      ),
    );
    expect(find.text('Revenue'), findsNothing);
  });

  testWidgets('shows the values under the mouse until it leaves', (
    tester,
  ) async {
    await tester.pumpWidget(chart());
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    final box = tester.getRect(plot.first);
    await mouse.moveTo(box.centerRight - const Offset(5, 0));
    await tester.pump();
    expect(shown(tester), 'Mar');
    expect(find.text('30'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    await mouse.moveTo(box.center);
    await tester.pump();
    expect(shown(tester), 'Feb');
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(shown(tester), isNull);
  });

  testWidgets('follows a tap and a drag, and lets go on a tap outside', (
    tester,
  ) async {
    await tester.pumpWidget(chart());
    final box = tester.getRect(plot.first);
    await tester.tapAt(box.centerRight - const Offset(5, 0));
    await tester.pump();
    expect(shown(tester), 'Mar');
    final finger = await tester.startGesture(box.center);
    await finger.moveBy(const Offset(-40, 0));
    await finger.moveTo(box.centerLeft + const Offset(40, 0));
    await finger.up();
    await tester.pump();
    expect(shown(tester), 'Jan');
    await tester.tapAt(const Offset(5, 5));
    await tester.pump();
    expect(shown(tester), isNull);
  });

  testWidgets('moves with the arrow keys, Home, End and Escape', (
    tester,
  ) async {
    await tester.pumpWidget(chart());
    await focus(tester);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(shown(tester), 'Jan');
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(shown(tester), 'Feb');
    await press(tester, LogicalKeyboardKey.end);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(shown(tester), 'Mar');
    await press(tester, LogicalKeyboardKey.home);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(shown(tester), 'Jan');
    await press(tester, LogicalKeyboardKey.escape);
    expect(shown(tester), isNull);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(shown(tester), 'Mar');
    await press(tester, LogicalKeyboardKey.keyA);
    expect(shown(tester), 'Mar');
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    expect(shown(tester), isNull);
  });

  testWidgets('puts the first category on the right in right-to-left', (
    tester,
  ) async {
    await tester.pumpWidget(chart(direction: TextDirection.rtl));
    final box = tester.getRect(plot.first);
    await tester.tapAt(box.centerRight - const Offset(45, 0));
    await tester.pump();
    expect(shown(tester), 'Jan');
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(shown(tester), 'Feb');
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(shown(tester), 'Jan');
  });

  testWidgets('reads its name and every category to a screen reader', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(chart());
    expect(
      tester.getSemantics(find.bySemanticsLabel('Money by month')),
      isSemantics(isFocusable: true, isFocused: false),
    );
    for (final label in [
      'Jan: Revenue 10, Costs 5',
      'Feb: Revenue 20, Costs —',
      'Mar: Revenue 30, Costs —',
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
    await focus(tester);
    await press(tester, LogicalKeyboardKey.end);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Money by month')),
      isSemantics(isFocused: true),
    );
    expect(
      find.semantics.byPredicate(
        (node) =>
            node.flagsCollection.isLiveRegion &&
            node.label == 'Mar: Revenue 30, Costs —',
      ),
      findsOne,
    );
    semantics.dispose();
  });

  testWidgets('uses its own formats and colours', (tester) async {
    await tester.pumpWidget(
      app(
        RefractionSeriesLineChart(
          semanticLabel: 'x',
          labels: const ['a'],
          series: const [
            RefractionLineSeries(name: 'n', data: [3], color: Colors.black),
          ],
          formatValue: (v) => '\$${v.toStringAsFixed(2)}',
          noValueLabel: 'none',
        ),
      ),
    );
    final semantics = tester.ensureSemantics();
    await tester.pump();
    expect(find.bySemanticsLabel('a: n \$3.00'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('lets go of a category that is taken away', (tester) async {
    await tester.pumpWidget(chart());
    await focus(tester);
    await press(tester, LogicalKeyboardKey.end);
    await tester.pumpWidget(chart(names: ['Jan']));
    expect(tester.takeException(), isNull);
    expect(find.byType(CustomSingleChildLayout), findsNothing);
  });

  testWidgets('draws with no data, and narrow with large text', (tester) async {
    await tester.pumpWidget(chart(names: [], lines: []));
    await focus(tester);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await tester.tapAt(tester.getCenter(plot.first));
    await tester.pump();
    expect(tester.takeException(), isNull);
    final months = [for (var i = 0; i < 24; i++) 'Month $i'];
    await tester.pumpWidget(
      chart(
        names: months,
        lines: [
          RefractionLineSeries(
            name: 'A very long name for a line of the chart',
            data: [for (var i = 0; i < 24; i++) i.isEven ? i * 0.01 : null],
          ),
        ],
        width: 200,
        textScale: 3,
      ),
    );
    await tester.tapAt(tester.getCenter(plot.first));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('fills the area of a single line only', (tester) async {
    await tester.pumpWidget(chart(lines: [series.first]));
    Finder painted() =>
        find.descendant(of: plot.first, matching: find.byType(CustomPaint));
    // Gridlines, then the filled area, then the line.
    expect(painted(), paints..path(style: PaintingStyle.fill));
    await tester.pumpWidget(chart());
    expect(painted(), isNot(paints..path(style: PaintingStyle.fill)));
  });
}
