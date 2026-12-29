import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/chart_layout.dart';
import 'package:refraction_ui/src/internal/chart_look.dart';
import 'package:refraction_ui/src/internal/interactive_chart.dart';
import 'package:refraction_ui/src/internal/series_line_chart_math.dart';

import 'theme_sweep.dart';

/// What the places expected here are worked out for.
const _around = EdgeInsets.all(16);

void main() {
  Widget buildChart(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: SizedBox(width: 400, height: 300, child: child)),
      ),
    );
  }

  group('RefractionLineChart Tests', () {
    final sampleData = [
      RefractionChartDataPoint(x: 0, y: 10),
      RefractionChartDataPoint(x: 1, y: 20),
      RefractionChartDataPoint(x: 2, y: 15),
      RefractionChartDataPoint(x: 3, y: 30),
    ];

    testWidgets('Renders empty data safely', (tester) async {
      await tester.pumpWidget(
        buildChart(RefractionLineChart(padding: _around, data: [])),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    for (int i = 0; i < 15; i++) {
      testWidgets('Renders simple line chart $i', (tester) async {
        await tester.pumpWidget(
          buildChart(RefractionLineChart(padding: _around, data: sampleData)),
        );
        expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
      });
    }

    testWidgets('Renders line chart with grid', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionLineChart(
            padding: _around,
            data: sampleData,
            showGrid: true,
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders line chart without grid', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionLineChart(
            padding: _around,
            data: sampleData,
            showGrid: false,
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders line chart with dots', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionLineChart(
            padding: _around,
            data: sampleData,
            showDots: true,
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders line chart with area fill', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionLineChart(padding: _around, data: sampleData, area: true),
        ),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders line chart with explicit bounds', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionLineChart(
            padding: _around,
            data: sampleData,
            minX: -1,
            maxX: 5,
            minY: 0,
            maxY: 50,
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders line chart with single point', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionLineChart(
            padding: _around,
            data: [RefractionChartDataPoint(x: 1, y: 1)],
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders line chart with negative values', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionLineChart(
            padding: _around,
            data: [
              RefractionChartDataPoint(x: -2, y: -10),
              RefractionChartDataPoint(x: -1, y: -5),
              RefractionChartDataPoint(x: 0, y: 0),
            ],
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders line chart with identical points', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionLineChart(
            padding: _around,
            data: [
              RefractionChartDataPoint(x: 1, y: 10),
              RefractionChartDataPoint(x: 1, y: 10),
            ],
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });
  });

  group('RefractionBarChart Tests', () {
    final sampleData = [
      RefractionChartDataPoint(x: 0, y: 10),
      RefractionChartDataPoint(x: 1, y: 20),
      RefractionChartDataPoint(x: 2, y: 15),
      RefractionChartDataPoint(x: 3, y: 30),
    ];

    testWidgets('Renders empty data safely', (tester) async {
      await tester.pumpWidget(
        buildChart(RefractionBarChart(padding: _around, data: [])),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    for (int i = 0; i < 15; i++) {
      testWidgets('Renders simple bar chart $i', (tester) async {
        await tester.pumpWidget(
          buildChart(RefractionBarChart(padding: _around, data: sampleData)),
        );
        expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
      });
    }

    testWidgets('Renders bar chart with grid', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionBarChart(
            padding: _around,
            data: sampleData,
            showGrid: true,
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders bar chart without grid', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionBarChart(
            padding: _around,
            data: sampleData,
            showGrid: false,
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders bar chart with single bar', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionBarChart(
            padding: _around,
            data: [RefractionChartDataPoint(x: 0, y: 50)],
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Hangs a negative bar below the zero line', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionBarChart(
            padding: _around,
            data: [
              RefractionChartDataPoint(x: 0, y: -10),
              RefractionChartDataPoint(x: 1, y: 20),
            ],
          ),
        ),
      );
      final bars = <RRect>[];
      expect(
        find.descendant(
          of: find.byType(RefractionBarChart),
          matching: find.byType(CustomPaint),
        ),
        paints..everything((method, arguments) {
          if (method == #drawRRect) bars.add(arguments.first as RRect);
          return true;
        }),
      );
      final [below, above] = bars;
      expect(below.top, moreOrLessEquals(above.bottom));
      expect(above.height, moreOrLessEquals(below.height * 2));
      expect(below.blRadius, above.tlRadius);
      expect(below.tlRadius, Radius.zero);
    });

    testWidgets('Renders bar chart with explicit maxY', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionBarChart(padding: _around, data: sampleData, maxY: 100),
        ),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders bar chart with 0 max Y handled', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionBarChart(
            padding: _around,
            data: [
              RefractionChartDataPoint(x: 0, y: 0),
              RefractionChartDataPoint(x: 1, y: 0),
            ],
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });
  });

  group('RefractionPieChart Tests', () {
    final sampleData = [
      RefractionPieChartDataPoint(value: 10, color: Colors.red),
      RefractionPieChartDataPoint(value: 20, color: Colors.blue),
      RefractionPieChartDataPoint(value: 30, color: Colors.green),
    ];

    testWidgets('Renders empty data safely', (tester) async {
      await tester.pumpWidget(buildChart(RefractionPieChart(data: [])));
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    for (int i = 0; i < 15; i++) {
      testWidgets('Renders simple pie chart $i', (tester) async {
        await tester.pumpWidget(
          buildChart(RefractionPieChart(data: sampleData)),
        );
        expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
      });
    }

    testWidgets('Renders donut chart with holeRadius', (tester) async {
      await tester.pumpWidget(
        buildChart(RefractionPieChart(data: sampleData, holeRadius: 40)),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders donut chart with large holeRadius', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionPieChart(
            data: sampleData,
            holeRadius: 1000,
          ), // Larger than bounds safely ignored
        ),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders pie chart with single slice', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionPieChart(
            data: [
              RefractionPieChartDataPoint(value: 100, color: Colors.purple),
            ],
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders pie chart with 0 total handled safely', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildChart(
          RefractionPieChart(
            data: [
              RefractionPieChartDataPoint(value: 0, color: Colors.purple),
              RefractionPieChartDataPoint(value: 0, color: Colors.orange),
            ],
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });
  });

  group('what the charts draw', () {
    // The chart is 400 by 300 with 16 around it.
    const width = 368.0;
    const height = 268.0;
    final data = RefractionThemeData.minimalLight();
    final colors = data.colors;
    final drawing = find.descendant(
      of: find.byWidgetPredicate(
        (widget) =>
            widget is RefractionLineChart ||
            widget is RefractionBarChart ||
            widget is RefractionHistogram ||
            widget is RefractionScatterPlot ||
            widget is RefractionPieChart,
      ),
      matching: find.byType(CustomPaint),
    );

    Future<void> pump(
      WidgetTester tester,
      Widget chart, {
      RefractionThemeData? theme,
    }) => tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: theme ?? data,
          child: Center(child: SizedBox(width: 400, height: 300, child: chart)),
        ),
      ),
    );

    List<RefractionChartDataPoint> values(List<double> values) => [
      for (final (i, value) in values.indexed)
        RefractionChartDataPoint(x: i.toDouble(), y: value),
    ];

    testWidgets('a line in the first chart colour over lines across only', (
      tester,
    ) async {
      await pump(
        tester,
        RefractionLineChart(padding: _around, data: values([10, 20, 30])),
      );
      // Gridlines are those of the numbers beside them: none, so none.
      expect(drawing, paintsExactlyCountTimes(#drawLine, 0));
      expect(drawing, paints..path(color: colors.chart1, strokeWidth: 2));
      expect(drawing, paintsExactlyCountTimes(#drawCircle, 0));
    });

    testWidgets('a line at zero between values on both sides of it', (
      tester,
    ) async {
      await pump(
        tester,
        RefractionLineChart(
          padding: _around,
          data: values([-10, 30]),
          area: true,
          yTicks: const [
            RefractionChartTick(-10),
            RefractionChartTick(0),
            RefractionChartTick(30),
          ],
        ),
      );
      expect(
        drawing,
        paints
          ..line(color: colors.borderSubtle)
          ..line(color: colors.mutedForeground.withValues(alpha: 0.35))
          ..path(style: PaintingStyle.fill)
          ..path(style: PaintingStyle.stroke),
      );
    });

    testWidgets('points with a ring, and none outside the bounds', (
      tester,
    ) async {
      await pump(
        tester,
        RefractionLineChart(
          padding: _around,
          data: values([10, 20, 30]),
          showDots: true,
          lineWidth: 4,
          maxX: 1,
        ),
      );
      expect(
        drawing,
        paints
          ..circle(radius: 8, color: colors.card)
          ..circle(radius: 6, color: colors.chart1),
      );
      expect(drawing, paintsExactlyCountTimes(#drawCircle, 4));
    });

    testWidgets('a single value as a point', (tester) async {
      await pump(
        tester,
        RefractionLineChart(padding: _around, data: values([5])),
      );
      expect(
        drawing,
        paints
          ..circle(radius: 6, color: colors.card)
          ..circle(
            x: width / 2,
            y: height / 2,
            radius: 4,
            color: colors.chart1,
          ),
      );
    });

    testWidgets('bars with a round top that are never blocks', (tester) async {
      await pump(
        tester,
        RefractionBarChart(
          padding: _around,
          data: values([10, 20, 15, 30]),
          barSpacing: 8,
        ),
      );
      const band = (width - 3 * 8) / 4;
      expect(
        drawing,
        paints
          ..rrect(
            rrect: const BorderRadius.vertical(top: Radius.circular(4)).toRRect(
              const Rect.fromLTWH(
                (band - 40) / 2,
                height * 2 / 3,
                40,
                height / 3,
              ),
            ),
            color: colors.chart1,
          )
          ..line(color: colors.mutedForeground.withValues(alpha: 0.35)),
      );
    });

    testWidgets('every one of many bars', (tester) async {
      await pump(
        tester,
        RefractionBarChart(
          padding: _around,
          data: values([for (var i = 1; i <= 100; i++) i.toDouble()]),
          showGrid: false,
        ),
      );
      final widths = <double>[];
      expect(
        drawing,
        paints..everything((method, arguments) {
          if (method == #drawRRect) {
            widths.add((arguments.first as RRect).width);
          }
          return true;
        }),
      );
      expect(widths, hasLength(100));
      expect(widths, everyElement(greaterThan(1.5)));
    });

    testWidgets('no bar for zero', (tester) async {
      await pump(
        tester,
        RefractionBarChart(padding: _around, data: values([-10, 0, 20])),
      );
      expect(drawing, paintsExactlyCountTimes(#drawRRect, 2));
    });

    /// Where each name is drawn, and how high the lowest bar reaches.
    ({List<Offset> names, double bars}) bottom(WidgetTester tester) {
      final names = <Offset>[];
      var bars = 0.0;
      expect(
        drawing,
        paints..everything((method, arguments) {
          if (method == #drawParagraph) names.add(arguments[1] as Offset);
          if (method == #drawRRect) {
            bars = math.max(bars, (arguments.first as RRect).bottom);
          }
          return true;
        }),
      );
      return (names: names, bars: bars);
    }

    List<RefractionChartDataPoint> named(List<double> values, String name) => [
      for (final (i, value) in values.indexed)
        RefractionChartDataPoint(
          x: i.toDouble(),
          y: value,
          label: '$name ${i + 1}',
        ),
    ];

    testWidgets('names under the bars, those below zero too', (tester) async {
      await pump(
        tester,
        RefractionBarChart(padding: _around, data: named([10, -20, 15], 'M')),
      );
      final (:names, :bars) = bottom(tester);
      expect(names, hasLength(3));
      expect(names.map((at) => at.dy).toSet(), hasLength(1));
      expect(names.first.dy, greaterThan(bars));
      expect(bars, greaterThan(height / 2));
      expect(bars, lessThan(height));
    });

    testWidgets('as many names as fit, and always the last', (tester) async {
      final many = named([for (var i = 1; i <= 60; i++) 1], 'Week');
      await pump(tester, RefractionBarChart(padding: _around, data: many));
      final names = bottom(tester).names;
      expect(names.length, inInclusiveRange(2, 20));
      expect(names.last.dx, greaterThan(width / 2));
      for (var i = 1; i < names.length; i++) {
        expect(names[i].dx - names[i - 1].dx, greaterThan(30));
      }
    });

    testWidgets('larger names for larger text, and none in a low chart', (
      tester,
    ) async {
      Future<({List<Offset> names, double bars})> at(double scale) async {
        await pump(
          tester,
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: RefractionBarChart(
              padding: _around,
              data: named([1, 2], 'M'),
            ),
          ),
        );
        return bottom(tester);
      }

      final normal = await at(1);
      final large = await at(2);
      expect(large.bars, lessThan(normal.bars));
      expect(large.names, hasLength(2));
      final huge = await at(12);
      expect(huge.names, isEmpty);
      expect(huge.bars, height);
    });

    testWidgets('no room for names where there are none', (tester) async {
      await pump(
        tester,
        RefractionBarChart(padding: _around, data: values([1, 2])),
      );
      expect(bottom(tester).bars, height);
    });

    testWidgets('names and values for a screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(
        tester,
        RefractionBarChart(
          padding: _around,
          data: named([10, -2.5], 'M'),
          semanticLabel: 'Sales',
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Sales')),
        isSemantics(isImage: true, value: 'M 1: 10; M 2: -2.5'),
      );
      semantics.dispose();
    });

    testWidgets('the grid of the numbers when there is no data', (
      tester,
    ) async {
      const ticks = [RefractionChartTick(1), RefractionChartTick(2)];
      await pump(
        tester,
        const RefractionLineChart(padding: _around, data: [], yTicks: ticks),
      );
      expect(drawing, paints..line(color: colors.borderSubtle));
      await pump(
        tester,
        const RefractionBarChart(padding: _around, data: [], yTicks: ticks),
      );
      expect(drawing, paints..line(color: colors.borderSubtle));
      // Bars stand on a line whether it has numbers or not.
      await pump(tester, const RefractionBarChart(padding: _around, data: []));
      expect(drawing, paintsExactlyCountTimes(#drawLine, 1));
    });

    testWidgets('the middle of a pie belongs to no slice', (tester) async {
      await pump(
        tester,
        const RefractionPieChart(
          data: [RefractionPieChartDataPoint(value: 1, label: 'All')],
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(RefractionPieChart)));
      await tester.pump();
      expect(find.text('All'), findsNothing);
      await mouse.moveBy(const Offset(40, 0));
      await tester.pump();
      expect(find.text('All'), findsOneWidget);
    });

    testWidgets('slices with a gap, and one slice without', (tester) async {
      const slices = [
        RefractionPieChartDataPoint(value: 3, color: Color(0xFF112233)),
        RefractionPieChartDataPoint(value: 1, color: Color(0xFF445566)),
        RefractionPieChartDataPoint(value: -2, color: Color(0xFF778899)),
      ];
      await pump(tester, const RefractionPieChart(data: slices));
      expect(drawing, paintsExactlyCountTimes(#drawArc, 2));
      expect(
        drawing,
        paints
          ..arc(color: slices[0].color)
          ..arc(color: slices[1].color)
          ..line(strokeWidth: 2)
          ..line(strokeWidth: 2),
      );
      await pump(tester, RefractionPieChart(data: [slices.first]));
      expect(drawing, paintsExactlyCountTimes(#drawLine, 0));
      expect(drawing, paints..circle(radius: 140, color: slices.first.color));
    });

    testWidgets('a ring keeps its share in a smaller box', (tester) async {
      Widget small(double meantSize) => SizedBox.square(
        dimension: 150,
        child: RefractionPieChart(
          data: const [],
          holeRadius: 60,
          meantSize: meantSize,
        ),
      );
      // Of a pie of 300, whose radius is 140, drawn with one of 65.
      await pump(tester, Center(child: small(300)));
      const hole = 60 * 65 / 140;
      expect(
        drawing,
        paints..something((method, arguments) {
          if (method != #drawCircle) return false;
          final paint = arguments[2] as Paint;
          expect(arguments[1], closeTo((65 + hole) / 2, 0.001));
          expect(paint.strokeWidth, closeTo(65 - hole, 0.001));
          return true;
        }),
      );
      await pump(tester, Center(child: small(150)));
      expect(drawing, paints..circle(radius: 62.5, strokeWidth: 5));
    });

    testWidgets('writes along the axes in the font around it', (tester) async {
      await pump(
        tester,
        const DefaultTextStyle(
          style: TextStyle(fontFamily: 'Around'),
          child: RefractionBarChart(padding: _around, data: []),
        ),
      );
      final painter = tester.widget<CustomPaint>(drawing).painter as dynamic;
      // ignore: avoid_dynamic_calls
      final style = painter.look.text.style as TextStyle;
      expect(style.fontFamily, 'Around');
    });

    testWidgets('an empty pie and ring in a quiet colour', (tester) async {
      await pump(tester, const RefractionPieChart(data: []));
      expect(drawing, paints..circle(radius: 140, color: colors.muted));
      await pump(tester, const RefractionPieChart(data: [], holeRadius: 34));
      expect(
        drawing,
        paints..circle(
          radius: (140 + 34) / 2,
          strokeWidth: 106,
          style: PaintingStyle.stroke,
          color: colors.muted,
        ),
      );
    });

    testWidgets('a name for a screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      for (final chart in [
        RefractionLineChart(
          padding: _around,
          data: values([1, 2]),
          semanticLabel: 'By month',
        ),
        RefractionBarChart(
          padding: _around,
          data: values([1, 2]),
          semanticLabel: 'By month',
        ),
        const RefractionPieChart(data: [], semanticLabel: 'By month'),
      ]) {
        await pump(tester, chart);
        expect(
          tester.getSemantics(find.bySemanticsLabel('By month')),
          isSemantics(isImage: true),
        );
      }
      semantics.dispose();
    });

    testWidgets('the style beats that of the theme, which beats the tokens', (
      tester,
    ) async {
      const own = Color(0xFF112233);
      const themed = Color(0xFF445566);
      final theme = data.copyWith(
        componentStyles: const [
          RefractionChartsStyle(
            gridColor: themed,
            baselineColor: themed,
            lineWidth: 5,
            barBorderRadius: BorderRadius.zero,
            emptyColor: themed,
          ),
        ],
      );
      const style = RefractionChartsStyle(gridColor: own);
      final points = values([0, 1]);
      await pump(
        tester,
        RefractionLineChart(
          padding: _around,
          data: points,
          style: style,
          yTicks: const [RefractionChartTick(0), RefractionChartTick(1)],
        ),
        theme: theme,
      );
      expect(
        drawing,
        paints
          ..line(color: themed, strokeWidth: 1)
          ..line(color: own)
          ..path(color: colors.chart1, strokeWidth: 5),
      );
      await pump(
        tester,
        RefractionLineChart(
          padding: _around,
          data: points,
          lineWidth: 3,
          lineColor: own,
        ),
        theme: theme,
      );
      expect(drawing, paints..path(color: own, strokeWidth: 3));
      await pump(
        tester,
        RefractionBarChart(padding: _around, data: points, barSpacing: 8),
        theme: theme,
      );
      expect(
        drawing,
        paints..rrect(
          rrect: RRect.fromRectAndRadius(
            const Rect.fromLTWH(188 + (180 - 40) / 2, 0, 40, height),
            Radius.zero,
          ),
        ),
      );
      await pump(tester, const RefractionPieChart(data: []), theme: theme);
      expect(drawing, paints..circle(color: themed));
    });
  });

  group('where everything goes', () {
    test('bars take a part of their room, and 40 at most', () {
      final few = barBands(3, 290);
      expect(few.barWidth, 40);
      expect(few.centers, [45.0, 145.0, 245.0].map(moreOrLessEquals));
      final many = barBands(10, 99);
      expect(many.barWidth, moreOrLessEquals(6.3));
      expect(many.centers.last, moreOrLessEquals(94.5));
      expect(barBands(1, 100).centers, [50]);
      expect(barBands(0, 100).centers, isEmpty);
    });

    test('bars with a spacing of their own share the rest', () {
      final bars = barBands(4, 124, 8);
      expect(bars.barWidth, 25);
      expect(bars.centers, [12.5, 45.5, 78.5, 111.5]);
      // Never less than the gap beside it.
      expect(barBands(5, 90, 40).barWidth, 10);
    });

    test('bins of one width, with the greatest value in the last', () {
      expect(histogramBins([0, 1, 4, 9, 10], 2), [
        (start: 0.0, end: 5.0, count: 3),
        (start: 5.0, end: 10.0, count: 2),
      ]);
      expect(histogramBins([7, 7], 5), [(start: 7.0, end: 7.0, count: 2)]);
      expect(histogramBins([], 5).single.count, 0);
      expect(edgeDecimals(5), 1);
      expect(edgeDecimals(0.02), 3);
      expect(edgeDecimals(500), 0);
    });

    test('slices from the top, none for what is not above zero', () {
      final slices = pieSlices([1, -2, 3]);
      expect(slices.first.start, -math.pi / 2);
      expect(
        slices.map((slice) => slice.sweep),
        [math.pi / 2, 0.0, math.pi * 3 / 2].map(moreOrLessEquals),
      );
      expect(pieSlices([0, 0]).map((slice) => slice.sweep), [0, 0]);
    });

    test('round numbers along an axis, fewer where there is little room', () {
      expect(roundScale(0, 9, integers: true).ticks, [0, 2, 4, 6, 8, 10]);
      expect(roundScale(0, 2, integers: true).ticks, [0, 1, 2]);
      expect(roundScale(13, 27).ticks, [10, 15, 20, 25, 30]);
      expect(roundScale(0.1, 0.4).ticks, [0.1, 0.2, 0.3, 0.4]);
      List<double> fitting(double length) =>
          fittingScale(0, 100, length: length, room: (_) => 20).ticks;
      expect(fitting(100), [0, 20, 40, 60, 80, 100]);
      expect(fitting(99), [0, 50, 100]);
      expect(fitting(30), [0, 100]);
    });

    test('a place near the pointer, the nearest of those that meet', () {
      const places = [
        (at: Offset(10, 10), reach: Size.square(4)),
        (at: Offset(30, 10), reach: Size.square(4)),
        (at: Offset(200, 10), reach: Size(20, 100)),
      ];
      expect(nearestChartPlace(places, const Offset(12, 10)), 0);
      expect(nearestChartPlace(places, const Offset(21, 10)), 1);
      expect(nearestChartPlace(places, const Offset(182, 90)), 2);
      expect(nearestChartPlace(places, const Offset(54, 14)), 1);
      expect(nearestChartPlace(places, const Offset(60, 14)), isNull);
    });

    test('a value with commas, and a small one as it is', () {
      expect(groupedValueText(1234567.891), '1,234,567.89');
      expect(groupedValueText(-1200), '-1,200');
      expect(groupedValueText(0.0042), '0.0042');
      expect(groupedValueText(double.infinity), '—');
    });
  });

  group('the value of one place', () {
    const width = 368.0;
    const height = 268.0;
    final data = RefractionThemeData.minimalLight();
    final colors = data.colors;
    final tooltip = find.byType(CustomSingleChildLayout);
    final surface = find
        .descendant(of: tooltip, matching: find.byType(DecoratedBox))
        .first;
    const months = [
      RefractionChartDataPoint(x: 0, y: 1200, label: 'Jan'),
      RefractionChartDataPoint(x: 1, y: 800, label: 'Feb'),
      RefractionChartDataPoint(x: 2, y: 0, label: 'Mar'),
    ];

    /// The chart is 400 by 300 at the top left, with 16 around the drawing.
    Future<void> pump(
      WidgetTester tester,
      Widget chart, {
      VoidCallback? onTap,
      TextDirection direction = TextDirection.ltr,
    }) => tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: Directionality(
            textDirection: direction,
            child: Align(
              alignment: Alignment.topLeft,
              child: GestureDetector(
                onTap: onTap,
                child: SizedBox(width: 400, height: 300, child: chart),
              ),
            ),
          ),
        ),
      ),
    );

    Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pump();
    }

    /// The label and the value in the tooltip.
    List<String> said(WidgetTester tester) => [
      for (final text in tester.widgetList<Text>(
        find.descendant(of: tooltip, matching: find.byType(Text)),
      ))
        if (text.data case final data? when data.isNotEmpty) data,
    ];

    testWidgets('shows under the mouse until it leaves', (tester) async {
      await pump(
        tester,
        const RefractionBarChart(padding: _around, data: months, name: 'Sales'),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(700, 500));
      // Above the low bar in the middle.
      await mouse.moveTo(const Offset(200, 30));
      await tester.pump();
      expect(said(tester), ['Feb', 'Sales', '800']);
      // The bar without a height is found too.
      await mouse.moveTo(const Offset(330, 200));
      await tester.pump();
      expect(said(tester), ['Mar', 'Sales', '0']);
      await mouse.moveTo(const Offset(700, 500));
      await tester.pump();
      expect(tooltip, findsNothing);
    });

    testWidgets('shows after a tap that others get too, not after a drag', (
      tester,
    ) async {
      var taps = 0;
      await pump(
        tester,
        const RefractionBarChart(padding: _around, data: months),
        onTap: () => taps++,
      );
      await tester.tapAt(const Offset(70, 200));
      await tester.pump();
      expect(said(tester), ['Jan', '1,200']);
      expect(taps, 1);
      await tester.tapAt(const Offset(700, 500));
      await tester.pump();
      expect(tooltip, findsNothing);
      await tester.dragFrom(const Offset(70, 200), const Offset(0, 60));
      await tester.pump();
      expect(tooltip, findsNothing);
    });

    testWidgets('goes along with the arrow keys, Home, End and Escape', (
      tester,
    ) async {
      await pump(
        tester,
        const RefractionBarChart(padding: _around, data: months),
        direction: TextDirection.rtl,
      );
      await press(tester, LogicalKeyboardKey.tab);
      expect(tooltip, findsNothing);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(said(tester), ['Jan', '1,200']);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(said(tester), ['Feb', '800']);
      await press(tester, LogicalKeyboardKey.end);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(said(tester), ['Mar', '0']);
      await press(tester, LogicalKeyboardKey.home);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await press(tester, LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      expect(said(tester), ['Jan', '1,200']);
      await press(tester, LogicalKeyboardKey.escape);
      expect(tooltip, findsNothing);
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(said(tester), ['Mar', '0']);
      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pumpAndSettle();
      expect(tooltip, findsNothing);
    });

    testWidgets('is a tab stop only with something to say', (tester) async {
      const points = [
        RefractionChartDataPoint(x: 0, y: 1),
        RefractionChartDataPoint(x: 1, y: 2),
      ];
      for (final (chart, stops) in const [
        (RefractionLineChart(padding: _around, data: points), false),
        (
          RefractionLineChart(
            padding: _around,
            data: points,
            semanticLabel: 'Sales',
          ),
          true,
        ),
        (
          RefractionLineChart(
            padding: _around,
            data: [],
            semanticLabel: 'Sales',
          ),
          false,
        ),
        (RefractionLineChart(padding: _around, data: months), true),
      ]) {
        await pump(tester, chart);
        await press(tester, LogicalKeyboardKey.tab);
        await press(tester, LogicalKeyboardKey.home);
        expect(tooltip, stops ? findsOneWidget : findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('has a point on the bar and is beside it', (tester) async {
      await pump(
        tester,
        const RefractionBarChart(padding: _around, data: months),
      );
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.home);
      final (:centers, :barWidth) = barBands(3, width);
      expect(barWidth, 40);
      expect(
        find.descendant(
          of: find.byType(RefractionBarChart),
          matching: find.byType(CustomPaint),
        ),
        paints
          ..rrect()
          ..circle(x: centers.first, y: 0, radius: 8, color: colors.card)
          ..circle(x: centers.first, y: 0, radius: 6, color: colors.chart1),
      );
      final first = tester.getRect(surface);
      expect(first.left, moreOrLessEquals(16 + centers.first + 20 + 8));
      expect(first.top, 0);
      await press(tester, LogicalKeyboardKey.end);
      final last = tester.getRect(surface);
      expect(last.right, moreOrLessEquals(16 + centers.last - 20 - 8));
      // In the middle of the name's side of the zero line, inside the chart.
      expect(last.bottom, lessThanOrEqualTo(300));
      expect(last.top, greaterThan(height / 2));
    });

    testWidgets('is let go when its bar is taken away', (tester) async {
      await pump(
        tester,
        const RefractionBarChart(padding: _around, data: months),
      );
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.end);
      await pump(
        tester,
        RefractionBarChart(padding: _around, data: [months.first]),
      );
      expect(tester.takeException(), isNull);
      expect(tooltip, findsNothing);
    });

    testWidgets('is read with the others, and alone when it shows', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pump(
        tester,
        RefractionLineChart(
          padding: _around,
          semanticLabel: 'Sales',
          name: 'Shop',
          data: const [
            RefractionChartDataPoint(x: 1990, y: 0.5, label: 'Then'),
            RefractionChartDataPoint(x: 5, y: 2),
          ],
          formatValue: (value) => '$value m',
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Sales')),
        isSemantics(
          isImage: true,
          isFocusable: true,
          isFocused: false,
          value: 'Shop, Then: 0.5 m; Shop, 5: 2.0 m',
        ),
      );
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.home);
      expect(
        find.semantics.byPredicate(
          (node) =>
              node.flagsCollection.isLiveRegion &&
              node.label == 'Shop, Then: 0.5 m',
        ),
        findsOne,
      );
      // The tooltip is not inside the image.
      expect(
        tester.getSemantics(find.bySemanticsLabel('Sales')).childrenCount,
        0,
      );
      semantics.dispose();
    });

    testWidgets('has an end where there are many', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(
        tester,
        RefractionLineChart(
          padding: _around,
          semanticLabel: 'Sales',
          data: [
            for (var i = 0; i < 60; i++)
              RefractionChartDataPoint(x: i.toDouble(), y: 1),
          ],
        ),
      );
      final value = tester
          .getSemantics(find.bySemanticsLabel('Sales'))
          .getSemanticsData()
          .value;
      expect(value, endsWith('49: 1; …'));
      semantics.dispose();
    });

    testWidgets('is that of the slice under the pointer', (tester) async {
      const slices = [
        RefractionPieChartDataPoint(value: 1, label: 'A'),
        RefractionPieChartDataPoint(value: 0, label: 'None'),
        RefractionPieChartDataPoint(value: 3, label: 'B'),
      ];
      await pump(tester, const RefractionPieChart(data: slices));
      // Right of the top, and then left of it.
      await tester.tapAt(const Offset(230, 60));
      await tester.pump();
      expect(said(tester), ['A', '1']);
      await tester.tapAt(const Offset(170, 60));
      await tester.pump();
      expect(said(tester), ['B', '3']);
      // In a corner, far from every slice.
      await tester.tapAt(const Offset(20, 20));
      await tester.pump();
      expect(tooltip, findsNothing);
      // In the hole.
      await pump(
        tester,
        const RefractionPieChart(data: slices, holeRadius: 90),
      );
      await tester.tapAt(const Offset(200, 150));
      await tester.pump();
      expect(tooltip, findsNothing);
      // The keys go to what is too small to point at.
      await press(tester, LogicalKeyboardKey.home);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(said(tester), ['None', '0']);
    });

    testWidgets('has a style that beats the tokens', (tester) async {
      const own = Color(0xFF112233);
      await pump(
        tester,
        const RefractionBarChart(
          padding: _around,
          data: months,
          name: 'Sales',
          style: RefractionChartsStyle(
            tooltipColor: own,
            tooltipBorderColor: own,
            tooltipBorderRadius: BorderRadius.zero,
            tooltipShadow: [],
            tooltipPadding: EdgeInsets.all(20),
            tooltipStyle: TextStyle(color: own),
            tooltipNameStyle: TextStyle(fontSize: 9),
            focusRingColor: own,
          ),
        ),
      );
      final ring = find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).border?.top.color == own,
      );
      await press(tester, LogicalKeyboardKey.tab);
      expect(ring, findsOneWidget);
      await press(tester, LogicalKeyboardKey.home);
      final decoration =
          tester.widget<DecoratedBox>(surface).decoration as BoxDecoration;
      expect(decoration.color, own);
      expect((decoration.border! as Border).top.color, own);
      expect(decoration.borderRadius, BorderRadius.zero);
      expect(decoration.boxShadow, isEmpty);
      expect(
        tester.getTopLeft(find.text('Jan')) - tester.getTopLeft(surface),
        const Offset(21, 21),
      );
      expect(tester.widget<Text>(find.text('1,200')).style!.color, own);
      final name = tester.widget<Text>(find.text('Sales')).style!;
      expect(name.fontSize, 9);
      expect(name.color, colors.mutedForeground);
    });

    testWidgets('looks as in the other chart without a style', (tester) async {
      await pump(
        tester,
        const RefractionBarChart(padding: _around, data: months),
      );
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.home);
      final decoration =
          tester.widget<DecoratedBox>(surface).decoration as BoxDecoration;
      expect(decoration.color, colors.popover);
      expect(decoration.borderRadius, BorderRadius.circular(data.radiusSm));
      expect(
        tester.getTopLeft(find.text('Jan')) - tester.getTopLeft(surface),
        const Offset(11, 9),
      );
    });
  });

  group('numbers along the axes', () {
    final data = RefractionThemeData.minimalLight();
    final colors = data.colors;

    Future<void> pump(
      WidgetTester tester,
      Widget chart, {
      double width = 400,
      double height = 300,
    }) => tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: Center(
            child: SizedBox(width: width, height: height, child: chart),
          ),
        ),
      ),
    );

    /// How many of each thing are drawn, and the bars.
    ({int texts, List<Rect> rules, List<RRect> bars, List<Offset> points})
    drawn(WidgetTester tester, Type chart) {
      var texts = 0;
      final rules = <Rect>[];
      final bars = <RRect>[];
      final points = <Offset>[];
      expect(
        find.descendant(
          of: find.byType(chart),
          matching: find.byType(CustomPaint),
        ),
        paints..everything((method, arguments) {
          if (method == #drawParagraph) texts++;
          if (method == #drawRRect) bars.add(arguments.first as RRect);
          if (method == #drawLine) {
            rules.add(
              Rect.fromPoints(arguments[0] as Offset, arguments[1] as Offset),
            );
          }
          if (method == #drawCircle) points.add(arguments.first as Offset);
          return true;
        }),
      );
      return (texts: texts, rules: rules, bars: bars, points: points);
    }

    testWidgets('take their room from a line chart', (tester) async {
      await pump(
        tester,
        const RefractionLineChart(
          padding: _around,
          data: [
            RefractionChartDataPoint(x: 0, y: 0),
            RefractionChartDataPoint(x: 10, y: 1000),
          ],
          yTicks: [
            RefractionChartTick(0),
            RefractionChartTick(1000),
            // Outside the bounds.
            RefractionChartTick(2000),
          ],
          xTicks: [
            RefractionChartTick(0, 'a'),
            RefractionChartTick(5, 'b'),
            RefractionChartTick(10, 'c'),
          ],
        ),
      );
      final (:texts, :rules, bars: _, points: _) = drawn(
        tester,
        RefractionLineChart,
      );
      expect(texts, 5);
      // Two gridlines, and a mark over each of the names.
      expect(rules, hasLength(5));
      // '1,000' is five letters of 12, with 8 beside it, of which the padding
      // on the left takes 16.
      expect(rules.first.left, 68 - _around.left);
      expect(rules.first.right, 368);
      expect(rules.last.left, 368);
      expect(rules.last.height, 4);
    });

    testWidgets('and the gridlines of a bar chart are those given', (
      tester,
    ) async {
      await pump(
        tester,
        const RefractionBarChart(
          padding: _around,
          data: [
            RefractionChartDataPoint(x: 0, y: 5, label: 'Jan'),
            RefractionChartDataPoint(x: 1, y: 10, label: 'Feb'),
          ],
          minY: -10,
          maxY: 20,
          yTicks: [
            RefractionChartTick(-10),
            RefractionChartTick(0),
            RefractionChartTick(20),
          ],
          showLabels: false,
        ),
      );
      final (:texts, :rules, :bars, points: _) = drawn(
        tester,
        RefractionBarChart,
      );
      expect(texts, 3);
      expect(rules, hasLength(3));
      expect(bars.first.bottom, moreOrLessEquals(rules[1].top));
      final unit = (rules.first.top - rules.last.top) / 30;
      expect(bars.first.height, moreOrLessEquals(unit * 5));
      expect(bars.last.height, moreOrLessEquals(unit * 10));
    });

    testWidgets('of a histogram, whose bars nearly touch', (tester) async {
      await pump(
        tester,
        const RefractionHistogram(
          padding: _around,
          data: [0, 1, 1, 2, 3, 4],
          bins: 4,
        ),
      );
      final (:texts, :rules, :bars, points: _) = drawn(
        tester,
        RefractionHistogram,
      );
      // 0, 1 and 2 beside the bars, and five edges under them.
      expect(texts, 8);
      expect(rules, hasLength(8));
      expect(bars, hasLength(4));
      expect(bars[1].left - bars[0].right, moreOrLessEquals(2));
      expect(bars[1].height, moreOrLessEquals(bars[0].height * 2));
      expect(bars.first.tlRadius, const Radius.circular(4));

      await tester.tapAt(tester.getCenter(find.byType(RefractionHistogram)));
      await tester.pump();
      expect(find.text('1 – 2'), findsOneWidget);
    });

    testWidgets('of equal values are one bar', (tester) async {
      await pump(
        tester,
        const RefractionHistogram(padding: _around, data: [7, 7, 7]),
      );
      final (:texts, rules: _, :bars, points: _) = drawn(
        tester,
        RefractionHistogram,
      );
      expect(bars.single.width, moreOrLessEquals(40));
      // 0 to 3, and 7 under the bar.
      expect(texts, 5);
    });

    testWidgets('of a scatter plot, with a name for each point', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pump(
        tester,
        const RefractionScatterPlot(
          padding: _around,
          semanticLabel: 'Rent',
          pointRadius: 5,
          pointColor: Color(0xFF112233),
          data: [
            RefractionChartDataPoint(x: 13, y: 1200, label: 'A'),
            RefractionChartDataPoint(x: 27, y: 1500, color: Color(0xFF445566)),
          ],
        ),
      );
      final (texts: _, :rules, bars: _, :points) = drawn(
        tester,
        RefractionScatterPlot,
      );
      // From 10 to 30, and from 1,200 to 1,500.
      final bottom = rules.first;
      double across(double x) => bottom.left + bottom.width * (x - 10) / 20;
      expect(points.first.dx, moreOrLessEquals(across(13)));
      expect(points.first.dy, moreOrLessEquals(bottom.top));
      expect(points.last.dx, moreOrLessEquals(across(27)));
      expect(
        find.descendant(
          of: find.byType(RefractionScatterPlot),
          matching: find.byType(CustomPaint),
        ),
        paints
          ..line(color: colors.mutedForeground.withValues(alpha: 0.35))
          ..circle(radius: 7, color: colors.card)
          ..circle(radius: 5, color: const Color(0xFF112233))
          ..circle(radius: 7, color: colors.card)
          ..circle(radius: 5, color: const Color(0xFF445566)),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Rent')),
        isSemantics(value: 'A: 13, 1,200; 27, 1,500'),
      );
      semantics.dispose();
    });

    testWidgets('are left out without data and in a very low chart', (
      tester,
    ) async {
      for (final chart in const [
        RefractionHistogram(padding: _around, data: []),
        RefractionScatterPlot(padding: _around, data: []),
      ]) {
        await pump(tester, chart);
        final empty = drawn(tester, chart.runtimeType);
        expect(empty.texts, 0);
        expect(empty.rules, isNotEmpty);
        expect(empty.rules.first.left, 0);
      }
      await pump(
        tester,
        const RefractionHistogram(
          padding: EdgeInsets.zero,
          data: [1, 2, 3],
          bins: 3,
        ),
        height: 50,
      );
      final low = drawn(tester, RefractionHistogram);
      expect(low.texts, 0);
      expect(low.bars, hasLength(3));
      expect(low.bars.first.height, moreOrLessEquals(50));
    });

    testWidgets('fit a narrow chart', (tester) async {
      await pump(
        tester,
        RefractionScatterPlot(
          padding: _around,
          data: [
            for (var i = 0; i < 20; i++)
              RefractionChartDataPoint(x: i * 1000.0, y: i * 5000.0),
          ],
        ),
        width: 180,
        height: 120,
      );
      expect(tester.takeException(), isNull);
      expect(drawn(tester, RefractionScatterPlot).texts, lessThan(8));
    });
  });

  testWidgets('a slice takes the next chart colour', (tester) async {
    final data = RefractionThemeData.minimalLight();
    final colors = data.colors;
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: RefractionPieChart(
            data: [
              for (var i = 0; i < 6; i++)
                const RefractionPieChartDataPoint(value: 1),
            ],
          ),
        ),
      ),
    );
    final first = colors.chart1;
    expect(
      find.descendant(
        of: find.byType(RefractionPieChart),
        matching: find.byType(CustomPaint),
      ),
      paints
        ..arc(color: first)
        ..arc(color: colors.chart2)
        ..arc(color: colors.chart3)
        ..arc(color: colors.chart4)
        ..arc(color: colors.chart5)
        ..arc(color: first.withValues(alpha: first.a * 0.55)),
    );
  });

  testWidgets('the old name for the area still fills it', (tester) async {
    await tester.pumpWidget(
      buildChart(
        const RefractionLineChart(
          padding: _around,
          data: [
            RefractionChartDataPoint(x: 0, y: 1),
            RefractionChartDataPoint(x: 1, y: 2),
          ],
          // ignore: deprecated_member_use_from_same_package
          fillArea: true,
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(RefractionLineChart),
        matching: find.byType(CustomPaint),
      ),
      paints
        ..path(style: PaintingStyle.fill)
        ..path(style: PaintingStyle.stroke),
    );
  });

  expectReadableInEveryTheme('every chart, with data and without', () {
    const points = [
      RefractionChartDataPoint(x: 0, y: -4, label: 'Jan'),
      RefractionChartDataPoint(x: 1, y: 12, label: 'Feb'),
      RefractionChartDataPoint(x: 2, y: 7, label: 'Mar'),
    ];
    return Column(
      children: [
        for (final chart in const [
          RefractionLineChart(
            padding: _around,
            data: points,
            showDots: true,
            area: true,
            yTicks: [RefractionChartTick(0), RefractionChartTick(10)],
          ),
          RefractionBarChart(padding: _around, data: points),
          RefractionHistogram(padding: _around, data: [1, 2, 2, 3], bins: 3),
          RefractionScatterPlot(padding: _around, data: points),
          RefractionPieChart(
            data: [
              RefractionPieChartDataPoint(value: 2, color: Colors.teal),
              RefractionPieChartDataPoint(value: 1),
            ],
            holeRadius: 30,
          ),
          RefractionLineChart(padding: _around, data: []),
          RefractionBarChart(padding: _around, data: []),
          RefractionPieChart(data: []),
        ])
          SizedBox(height: 110, child: chart),
      ],
    );
  });

  testWidgets('the axes stand in the margins of 75, 40, 30 and 40', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildChart(
        RefractionBarChart(
          data: [RefractionChartDataPoint(x: 0, y: 10, label: 'Jan')],
          maxY: 10,
          yTicks: const [RefractionChartTick(0), RefractionChartTick(10)],
        ),
      ),
    );
    final drawing = find.descendant(
      of: find.byType(RefractionBarChart),
      matching: find.byType(CustomPaint),
    );
    expect(tester.getRect(drawing), const Rect.fromLTRB(75, 40, 370, 260));
  });
}
