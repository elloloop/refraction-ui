import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/chart_look.dart';
import 'package:refraction_ui/src/internal/series_line_chart_math.dart';

import 'theme_sweep.dart';

/// Shows the values of the first category, as a tap on it does.
class _Opened extends StatefulWidget {
  const _Opened({required this.child});

  final Widget child;

  @override
  State<_Opened> createState() => _OpenedState();
}

class _OpenedState extends State<_Opened> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final box = context.findRenderObject()! as RenderBox;
      final at = box.localToGlobal(const Offset(60, 60));
      GestureBinding.instance
        ..handlePointerEvent(PointerDownEvent(pointer: 77, position: at))
        ..handlePointerEvent(PointerUpEvent(pointer: 77, position: at));
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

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
      expect(niceScale(0, 0).ticks, [0, 1]);
    });

    test('goes below zero for negative values', () {
      final scale = niceScale(-30, 70);
      expect((scale.min, scale.max), (-50, 100));
      expect(niceScale(-8, 0).max, 0);
    });

    test('says how many decimals its ticks have', () {
      expect(niceScale(0, 5555).decimals, 0);
      expect(niceScale(0, 3).decimals, 0);
      expect(niceScale(0, 0.3).decimals, 1);
      expect(roundScale(0.01, 0.06).decimals, 2);
    });
  });

  group('fittingLabels', () {
    /// Labels of a width, each a step from the one before.
    List<LabelSpan> labels(int count, double step, double width) => [
      for (var i = 0; i < count; i++)
        (start: i * step - width / 2, end: i * step + width / 2),
    ];

    test('leaves out only as many as would meet, and keeps the last', () {
      expect(fittingLabels(labels(5, 40, 28)), [0, 1, 2, 3, 4]);
      expect(fittingLabels(labels(5, 40, 29)), [0, 2, 4]);
      expect(fittingLabels(labels(6, 40, 29)), [1, 3, 5]);
      expect(fittingLabels(labels(6, 10, 100)), [5]);
      expect(fittingLabels(labels(1, 0, 100)), [0]);
      expect(fittingLabels([]), isEmpty);
    });

    test('looks at each pair, not at the widest label', () {
      expect(
        fittingLabels([
          (start: 0, end: 90),
          (start: 110, end: 120),
          (start: 135, end: 145),
        ]),
        [0, 1, 2],
      );
    });

    test('counts a label at an end where it is moved to', () {
      expect(labelSpan(50, 20, 100), (start: 40, end: 60));
      expect(labelSpan(5, 20, 100), (start: 0, end: 20));
      expect(labelSpan(98, 20, 100), (start: 80, end: 100));
      expect(labelSpan(50, 200, 100), (start: 0, end: 200));
    });
  });

  test('a value keeps its decimals, two at most from one on', () {
    expect(
      [
        1200,
        0,
        -0.0,
        0.4,
        0.0042,
        -0.12345,
        12.5,
        3.14159,
        2.999,
        1e21,
      ].map((value) => chartValueText(value.toDouble())),
      [
        '1200',
        '0',
        '0',
        '0.4',
        '0.0042',
        '-0.123',
        '12.5',
        '3.14',
        '3',
        '1e+21',
      ],
    );
    expect(chartValueText(double.nan), '—');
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

  testWidgets('runs from left to right in a right-to-left page too', (
    tester,
  ) async {
    await tester.pumpWidget(chart(direction: TextDirection.rtl));
    final box = tester.getRect(plot.first);
    await tester.tapAt(box.centerLeft + const Offset(45, 0));
    await tester.pump();
    expect(shown(tester), 'Jan');
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(shown(tester), 'Feb');
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(shown(tester), 'Jan');
  });

  testWidgets('leaves an arrow key with a modifier to the app', (tester) async {
    await tester.pumpWidget(chart());
    await focus(tester);
    await press(tester, LogicalKeyboardKey.home);
    for (final modifier in [
      LogicalKeyboardKey.altLeft,
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.metaLeft,
    ]) {
      await tester.sendKeyDownEvent(modifier);
      await press(tester, LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(modifier);
      expect(shown(tester), 'Jan');
    }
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
    expect(
      tester.getSemantics(find.bySemanticsLabel('Money by month')),
      isSemantics(
        isImage: true,
        value:
            'Jan: Revenue 10, Costs 5; Feb: Revenue 20, Costs —; '
            'Mar: Revenue 30, Costs —',
      ),
    );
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
    // The tooltip is not inside the image.
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Money by month'))
          .childrenCount,
      0,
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
    expect(
      tester.getSemantics(find.bySemanticsLabel('x')),
      isSemantics(value: 'a: n \$3.00'),
    );
    semantics.dispose();
  });

  testWidgets('says 0.4 as 0.4, not as 0', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      chart(
        lines: const [
          RefractionLineSeries(name: 'Rate', data: [0.4, 2.75, 3]),
        ],
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Money by month')),
      isSemantics(value: 'Jan: Rate 0.4; Feb: Rate 2.75; Mar: Rate 3'),
    );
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

  final drawing = find
      .descendant(of: plot.first, matching: find.byType(CustomPaint))
      .first;
  final colors = RefractionThemeData.minimalLight().colors;
  final tooltipSurface = find
      .descendant(
        of: find.byType(CustomSingleChildLayout),
        matching: find.byType(DecoratedBox),
      )
      .first;

  testWidgets('draws a line at zero, thin lines and points with a ring', (
    tester,
  ) async {
    await tester.pumpWidget(chart());
    expect(
      drawing,
      paints
        // At 10, 20, 30 and 40.
        ..line(color: colors.borderSubtle, strokeWidth: 1)
        ..line(color: colors.borderSubtle)
        ..line(color: colors.borderSubtle)
        ..line(color: colors.borderSubtle)
        ..line(color: colors.mutedForeground.withValues(alpha: 0.35))
        ..path(color: colors.chart1, strokeWidth: 2)
        // A value with nothing beside it.
        ..circle(radius: 6, color: colors.card)
        ..circle(radius: 4, color: colors.chart2),
    );
    await focus(tester);
    await press(tester, LogicalKeyboardKey.end);
    expect(
      drawing,
      paints
        ..line()
        ..line()
        ..line()
        ..line()
        ..line()
        // Under the lines, and the points over them.
        ..line(color: colors.mutedForeground.withValues(alpha: 0.6))
        ..path(color: colors.chart1)
        ..circle(radius: 6, color: colors.card)
        ..circle(radius: 4, color: colors.chart1)
        ..circle(radius: 6, color: colors.card)
        ..circle(radius: 4, color: colors.chart2),
    );
    // A point that is there anyway is not drawn twice.
    await press(tester, LogicalKeyboardKey.home);
    expect(drawing, paintsExactlyCountTimes(#drawCircle, 4));
  });

  testWidgets('has no lines at a width of 0', (tester) async {
    await tester.pumpWidget(
      app(
        const RefractionSeriesLineChart(
          semanticLabel: 's',
          labels: labels,
          series: series,
          style: RefractionSeriesLineChartStyle(
            borderWidth: 0,
            lineWidth: 0,
            pointBorderWidth: 0,
          ),
        ),
      ),
    );
    expect(drawing, paintsExactlyCountTimes(#drawLine, 0));
    expect(drawing, paintsExactlyCountTimes(#drawPath, 0));
    expect(drawing, paintsExactlyCountTimes(#drawCircle, 1));
    await focus(tester);
    await press(tester, LogicalKeyboardKey.home);
    final surface = tester.widget<DecoratedBox>(tooltipSurface);
    expect((surface.decoration as BoxDecoration).border, isNull);
  });

  testWidgets('the tooltip is beside the crosshair, not over it', (
    tester,
  ) async {
    await tester.pumpWidget(chart());
    await focus(tester);
    Rect tooltip() => tester.getRect(tooltipSurface);
    final area = tester.getRect(plot.first);
    await press(tester, LogicalKeyboardKey.home);
    final first = tooltip();
    expect(first.left, greaterThan(area.left + 12));
    expect(first.right, lessThan(area.center.dx + 60));
    await press(tester, LogicalKeyboardKey.end);
    // The last category is 14 from the edge.
    expect(tooltip().right, moreOrLessEquals(area.right - 14 - 12));
    // The values of all lines end at one edge.
    expect(
      tester.getTopRight(find.text('30')).dx,
      moreOrLessEquals(tester.getTopRight(find.text('—')).dx),
    );
  });

  testWidgets('the tooltip of many lines is whole in a short chart', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        RefractionSeriesLineChart(
          semanticLabel: 's',
          height: 80,
          labels: labels,
          series: [
            for (var i = 0; i < 8; i++)
              RefractionLineSeries(name: 'Line $i', data: const [1, 2, 3]),
          ],
        ),
      ),
    );
    await focus(tester);
    await press(tester, LogicalKeyboardKey.home);
    expect(tester.takeException(), isNull);
    final area = tester.getRect(plot.first);
    final surface = tester.getRect(tooltipSurface);
    expect(surface.top, area.top + 8);
    expect(surface.bottom, greaterThan(area.bottom));
  });

  testWidgets('cuts off a long name in the tooltip, and not its value', (
    tester,
  ) async {
    await tester.pumpWidget(
      chart(
        width: 260,
        lines: const [
          RefractionLineSeries(
            name: 'A very long name for a line of the chart',
            data: [1234, 2, 3],
          ),
        ],
      ),
    );
    await focus(tester);
    await press(tester, LogicalKeyboardKey.home);
    final surface = tester.getRect(tooltipSurface);
    expect(surface.right, lessThanOrEqualTo(tester.getRect(plot.first).right));
    expect(tester.getSize(find.text('1234')).width, 4 * 12);
  });

  testWidgets('has no ring after a click of the mouse', (tester) async {
    await tester.pumpWidget(chart());
    await tester.tapAt(
      tester.getCenter(plot.first),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    final ring = find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).border?.top.color == colors.ring,
    );
    expect(ring, findsNothing);
  });

  testWidgets('has a ring outside for the keyboard, none for a touch', (
    tester,
  ) async {
    final ring = find.byWidgetPredicate((widget) {
      if (widget is! DecoratedBox) return false;
      final decoration = widget.decoration;
      return decoration is BoxDecoration &&
          decoration.border?.top.color == colors.ring;
    });
    await tester.pumpWidget(chart());
    await tester.tapAt(tester.getCenter(plot.first));
    await tester.pump();
    expect(shown(tester), 'Feb');
    expect(ring, findsNothing);
    await press(tester, LogicalKeyboardKey.home);
    expect(ring, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('writes along the axes in the font around it', (tester) async {
    await tester.pumpWidget(
      app(
        const DefaultTextStyle(
          style: TextStyle(fontFamily: 'Around'),
          child: RefractionSeriesLineChart(
            semanticLabel: 's',
            labels: labels,
            series: series,
          ),
        ),
      ),
    );
    final painter = tester.widget<CustomPaint>(drawing).painter as dynamic;
    // ignore: avoid_dynamic_calls
    final style = painter.look.axis.style as TextStyle;
    expect(style.fontFamily, 'Around');
    expect(style.fontSize, 12);
  });

  testWidgets('has no numbers along the axis without values', (tester) async {
    final asked = <double>[];
    await tester.pumpWidget(
      app(
        RefractionSeriesLineChart(
          semanticLabel: 's',
          labels: labels,
          series: const [RefractionLineSeries(name: 'n', data: [])],
          formatTick: (value) {
            asked.add(value);
            return '$value';
          },
        ),
      ),
    );
    expect(asked, isEmpty);
    expect(drawing, paints..line(color: colors.borderSubtle));
  });

  testWidgets('the style beats that of the theme, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight().copyWith(
            componentStyles: const [
              RefractionSeriesLineChartStyle(
                gridColor: themed,
                lineWidth: 5,
                legendStyle: TextStyle(color: themed, fontSize: 18),
                tooltipColor: themed,
                tooltipStyle: TextStyle(color: themed),
              ),
            ],
          ),
          child: const Scaffold(
            body: RefractionSeriesLineChart(
              semanticLabel: 's',
              labels: labels,
              series: series,
              style: RefractionSeriesLineChartStyle(
                gridColor: own,
                legendStyle: TextStyle(color: own),
                tooltipBorderColor: own,
              ),
            ),
          ),
        ),
      ),
    );
    expect(
      drawing,
      paints
        ..line(color: own)
        ..path(color: colors.chart1, strokeWidth: 5),
    );
    final name = tester.widget<Text>(find.text('Costs')).style!;
    expect(name.color, own);
    expect(name.fontSize, 18);
    await focus(tester);
    await press(tester, LogicalKeyboardKey.home);
    final surface = tester.widget<DecoratedBox>(tooltipSurface);
    final decoration = surface.decoration as BoxDecoration;
    expect(decoration.color, themed);
    expect((decoration.border! as Border).top.color, own);
    expect(
      decoration.borderRadius,
      BorderRadius.circular(RefractionThemeData.minimalLight().radiusSm),
    );
    expect(tester.widget<Text>(find.text('Jan')).style!.color, themed);
  });

  expectReadableInEveryTheme(
    'a chart with its tooltip open',
    () => const Column(
      children: [
        _Opened(
          child: RefractionSeriesLineChart(
            semanticLabel: 'Money by month',
            labels: labels,
            series: series,
          ),
        ),
        RefractionSeriesLineChart(
          semanticLabel: 'Nothing yet',
          labels: labels,
          series: [],
        ),
      ],
    ),
  );
}
