import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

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
      await tester.pumpWidget(buildChart(RefractionLineChart(data: [])));
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    for (int i = 0; i < 15; i++) {
      testWidgets('Renders simple line chart $i', (tester) async {
        await tester.pumpWidget(
          buildChart(RefractionLineChart(data: sampleData)),
        );
        expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
      });
    }

    testWidgets('Renders line chart with grid', (tester) async {
      await tester.pumpWidget(
        buildChart(RefractionLineChart(data: sampleData, showGrid: true)),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders line chart without grid', (tester) async {
      await tester.pumpWidget(
        buildChart(RefractionLineChart(data: sampleData, showGrid: false)),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders line chart with dots', (tester) async {
      await tester.pumpWidget(
        buildChart(RefractionLineChart(data: sampleData, showDots: true)),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders line chart with area fill', (tester) async {
      await tester.pumpWidget(
        buildChart(RefractionLineChart(data: sampleData, fillArea: true)),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders line chart with explicit bounds', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionLineChart(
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
          RefractionLineChart(data: [RefractionChartDataPoint(x: 1, y: 1)]),
        ),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders line chart with negative values', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionLineChart(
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
      await tester.pumpWidget(buildChart(RefractionBarChart(data: [])));
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    for (int i = 0; i < 15; i++) {
      testWidgets('Renders simple bar chart $i', (tester) async {
        await tester.pumpWidget(
          buildChart(RefractionBarChart(data: sampleData)),
        );
        expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
      });
    }

    testWidgets('Renders bar chart with grid', (tester) async {
      await tester.pumpWidget(
        buildChart(RefractionBarChart(data: sampleData, showGrid: true)),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders bar chart without grid', (tester) async {
      await tester.pumpWidget(
        buildChart(RefractionBarChart(data: sampleData, showGrid: false)),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders bar chart with single bar', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionBarChart(data: [RefractionChartDataPoint(x: 0, y: 50)]),
        ),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Hangs a negative bar below the zero line', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionBarChart(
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
        buildChart(RefractionBarChart(data: sampleData, maxY: 100)),
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('Renders bar chart with 0 max Y handled', (tester) async {
      await tester.pumpWidget(
        buildChart(
          RefractionBarChart(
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
      await pump(tester, RefractionLineChart(data: values([10, 20, 30])));
      expect(drawing, paintsExactlyCountTimes(#drawLine, 6));
      expect(
        drawing,
        paints
          ..line(
            p1: const Offset(0, height),
            p2: const Offset(width, height),
            color: colors.borderSubtle,
          )
          ..path(color: colors.chart1, strokeWidth: 2),
      );
      expect(drawing, paintsExactlyCountTimes(#drawCircle, 0));
    });

    testWidgets('a line at zero between values on both sides of it', (
      tester,
    ) async {
      await pump(
        tester,
        RefractionLineChart(data: values([-10, 30]), fillArea: true),
      );
      const zero = height * 30 / 40;
      expect(
        drawing,
        paints
          ..line(color: colors.borderSubtle)
          ..line(
            p1: const Offset(0, zero),
            p2: const Offset(width, zero),
            color: colors.mutedForeground.withValues(alpha: 0.35),
          )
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
      await pump(tester, RefractionLineChart(data: values([5])));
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
      await pump(tester, RefractionBarChart(data: values([10, 20, 15, 30])));
      const band = (width - 3 * 8) / 4;
      expect(
        drawing,
        paints
          ..line(color: colors.mutedForeground.withValues(alpha: 0.35))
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
          ),
      );
    });

    testWidgets('every one of many bars', (tester) async {
      await pump(
        tester,
        RefractionBarChart(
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
      await pump(tester, RefractionBarChart(data: values([-10, 0, 20])));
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
      await pump(tester, RefractionBarChart(data: named([10, -20, 15], 'M')));
      final (:names, :bars) = bottom(tester);
      expect(names, hasLength(3));
      expect(names.map((at) => at.dy).toSet(), hasLength(1));
      expect(names.first.dy, greaterThan(bars));
      expect(bars, greaterThan(height / 2));
      expect(bars, lessThan(height));
    });

    testWidgets('as many names as fit, and always the last', (tester) async {
      final many = named([for (var i = 1; i <= 60; i++) 1], 'Week');
      await pump(tester, RefractionBarChart(data: many));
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
            child: RefractionBarChart(data: named([1, 2], 'M')),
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
      await pump(tester, RefractionBarChart(data: values([1, 2])));
      expect(bottom(tester).bars, height);
    });

    testWidgets('names and values for a screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(
        tester,
        RefractionBarChart(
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

    testWidgets('the grid when there is no data', (tester) async {
      await pump(tester, const RefractionLineChart(data: []));
      expect(drawing, paintsExactlyCountTimes(#drawLine, 6));
      await pump(tester, const RefractionBarChart(data: []));
      expect(drawing, paintsExactlyCountTimes(#drawLine, 6));
      await pump(tester, const RefractionBarChart(data: [], showGrid: false));
      expect(drawing, paintsNothing);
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
      expect(
        drawing,
        paints..circle(radius: height / 2, color: slices.first.color),
      );
    });

    testWidgets('an empty pie and ring in a quiet colour', (tester) async {
      await pump(tester, const RefractionPieChart(data: []));
      expect(drawing, paints..circle(radius: height / 2, color: colors.muted));
      await pump(tester, const RefractionPieChart(data: [], holeRadius: 34));
      expect(
        drawing,
        paints..circle(
          radius: (height / 2 + 34) / 2,
          strokeWidth: 100,
          style: PaintingStyle.stroke,
          color: colors.muted,
        ),
      );
    });

    testWidgets('a name for a screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      for (final chart in [
        RefractionLineChart(data: values([1, 2]), semanticLabel: 'By month'),
        RefractionBarChart(data: values([1, 2]), semanticLabel: 'By month'),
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
        RefractionLineChart(data: points, style: style),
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
        RefractionLineChart(data: points, lineWidth: 3, lineColor: own),
        theme: theme,
      );
      expect(drawing, paints..path(color: own, strokeWidth: 3));
      await pump(tester, RefractionBarChart(data: points), theme: theme);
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

  expectReadableInEveryTheme('every chart, with data and without', () {
    const points = [
      RefractionChartDataPoint(x: 0, y: -4, label: 'Jan'),
      RefractionChartDataPoint(x: 1, y: 12, label: 'Feb'),
      RefractionChartDataPoint(x: 2, y: 7, label: 'Mar'),
    ];
    return Column(
      children: [
        for (final chart in const [
          RefractionLineChart(data: points, showDots: true, fillArea: true),
          RefractionBarChart(data: points),
          RefractionPieChart(
            data: [
              RefractionPieChartDataPoint(value: 2, color: Colors.teal),
              RefractionPieChartDataPoint(value: 1, color: Colors.amber),
            ],
            holeRadius: 30,
          ),
          RefractionLineChart(data: []),
          RefractionBarChart(data: []),
          RefractionPieChart(data: []),
        ])
          SizedBox(height: 110, child: chart),
      ],
    );
  });
}
