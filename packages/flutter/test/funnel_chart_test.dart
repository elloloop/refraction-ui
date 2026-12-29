import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/funnel_math.dart';
import 'package:refraction_ui/src/theme/hsl_color.dart';

import 'theme_sweep.dart';

void main() {
  const steps = [
    RefractionFunnelStep(
      label: 'Visitors',
      value: 1000,
      description: 'All pages',
    ),
    RefractionFunnelStep(label: 'Sign-ups', value: 250),
    RefractionFunnelStep(label: 'Purchases', value: 20),
  ];

  Widget app(
    Widget child, {
    TextDirection direction = TextDirection.ltr,
    double width = 400,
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

  Rect fill(WidgetTester tester, int index) => tester.getRect(
    find
        .descendant(
          of: find.byType(FractionallySizedBox).at(index),
          matching: find.byType(DecoratedBox),
        )
        .first,
  );

  group('funnelFigures', () {
    test('works out share, width, continued and lost', () {
      final rows = funnelFigures([1000, 250, 20], 6);
      expect(rows.map((r) => r.shareOfTop), [100, 25, 2]);
      expect(rows.map((r) => r.barPercent), [100, 25, 6]);
      expect(rows.map((r) => r.conversion), [25, 8, null]);
      expect(rows.map((r) => r.dropped), [750, 230, null]);
    });

    test('handles no steps, a zero top and growth', () {
      expect(funnelFigures([], 6), isEmpty);
      final zero = funnelFigures([0, 0], 0);
      expect(zero.first.shareOfTop, 0);
      expect(zero.first.conversion, 0);
      final grown = funnelFigures([10, 20], 6);
      expect(grown.last.barPercent, 100);
      expect(grown.first.dropped, -10);
    });

    test('groups thousands', () {
      expect(groupThousands(0), '0');
      expect(groupThousands(999), '999');
      expect(groupThousands(12500), '12,500');
      expect(groupThousands(-1234567), '-1,234,567');
      expect(groupThousands(1234.5), '1,234.5');
      expect(groupThousands(1200, decimals: 0), '1,200');
      expect(groupThousands(1234.56789, decimals: 5), '1,234.56789');
      expect(groupThousands(-0.001, decimals: 2), '0');
    });
  });

  testWidgets('shows every figure and fills each bar to its share', (
    tester,
  ) async {
    await tester.pumpWidget(app(const RefractionFunnelChart(steps: steps)));
    expect(find.text('1,000'), findsOneWidget);
    expect(find.text('All pages'), findsOneWidget);
    expect(find.text('25.0% of top'), findsOneWidget);
    expect(find.text('25.0% continue'), findsOneWidget);
    expect(find.text('−750 dropped'), findsOneWidget);
    // Inside the outline, a pixel on each side.
    expect(fill(tester, 0).width, 398);
    expect(fill(tester, 1).width, 99.5);
    expect(fill(tester, 2).width, moreOrLessEquals(398 * 0.06, epsilon: 0.01));
    expect(fill(tester, 1).left, 201);
  });

  testWidgets('fills from the right in right-to-left', (tester) async {
    await tester.pumpWidget(
      app(
        const RefractionFunnelChart(steps: steps),
        direction: TextDirection.rtl,
      ),
    );
    expect(fill(tester, 1).right, 599);
    expect(fill(tester, 1).width, 99.5);
  });

  testWidgets('takes its own words and number formats, and shows growth', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        RefractionFunnelChart(
          steps: const [
            RefractionFunnelStep(label: 'a', value: 10),
            RefractionFunnelStep(label: 'b', value: 15),
          ],
          formatValue: (v) => '#$v',
          formatPercent: (p) => '${p.round()} pc',
          shareLabel: (s) => '$s share',
          conversionLabel: (s) => '$s on',
          gainedLabel: (s) => '$s more',
        ),
      ),
    );
    expect(find.text('#10'), findsOneWidget);
    expect(find.text('150 pc share'), findsOneWidget);
    expect(find.text('150 pc on'), findsOneWidget);
    expect(find.text('#5 more'), findsOneWidget);
  });

  testWidgets('says the default word for growth', (tester) async {
    await tester.pumpWidget(
      app(
        const RefractionFunnelChart(
          steps: [
            RefractionFunnelStep(label: 'a', value: 1),
            RefractionFunnelStep(label: 'b', value: 3),
          ],
        ),
      ),
    );
    expect(find.text('+2 added'), findsOneWidget);
  });

  testWidgets('reads as a named list of steps', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(app(const RefractionFunnelChart(steps: steps)));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Funnel')),
      isSemantics(role: SemanticsRole.list, label: 'Funnel'),
    );
    expect(
      find.bySemanticsLabel('Visitors\nAll pages\n1,000\n100.0% of top'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('25.0% continue\n−750 dropped'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('numbers its steps, and has nothing that looks like a button', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final textScale in [1.0, 2.0]) {
      await tester.pumpWidget(
        app(const RefractionFunnelChart(steps: steps), textScale: textScale),
      );
      expect(find.byType(Icon), findsNothing);
      final names = <double>{};
      for (final (i, step) in steps.indexed) {
        final number = find.text('${i + 1}');
        final name = tester.getRect(find.text(step.label));
        expect(tester.getRect(number).right, lessThan(name.left));
        expect(
          tester.widget<Text>(number).style!.color,
          RefractionThemeData.minimalLight().colors.primaryText,
        );
        names.add(name.left);
      }
      names.add(tester.getRect(find.text('25.0% continue')).left);
      expect(names, hasLength(1));
      // A screen reader hears the place from the list, not twice.
      expect(find.bySemanticsLabel(RegExp(r'^1($|\n)')), findsNothing);
    }
    semantics.dispose();
  });

  testWidgets('the number of a step is readable on its bar', (tester) async {
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(name),
          home: RefractionTheme(
            data: data,
            child: const Center(child: RefractionFunnelChart(steps: steps)),
          ),
        ),
      );
      final bar = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(FractionallySizedBox).first,
          matching: find.byType(DecoratedBox),
        ),
      );
      final behind = Color.alphaBlend(
        (bar.decoration as BoxDecoration).color!,
        data.colors.card,
      );
      final number = tester.widget<Text>(find.text('1')).style!.color!;
      expect(
        ColorMath.contrast(number, behind),
        greaterThanOrEqualTo(4.5),
        reason: name,
      );
    }
  });

  testWidgets('does not overflow when narrow with large text', (tester) async {
    await tester.pumpWidget(
      app(
        const RefractionFunnelChart(steps: steps),
        width: 220,
        textScale: 2.5,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('draws nothing for no steps', (tester) async {
    await tester.pumpWidget(app(const RefractionFunnelChart(steps: [])));
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('does not count nothing lost as a loss', (tester) async {
    await tester.pumpWidget(
      app(
        const RefractionFunnelChart(
          steps: [
            RefractionFunnelStep(label: 'a', value: 3),
            RefractionFunnelStep(label: 'b', value: 3),
          ],
        ),
      ),
    );
    final colors = RefractionThemeData.minimalLight().colors;
    expect(
      tester.widget<Text>(find.text('0 dropped')).style!.color,
      colors.mutedForeground,
    );
  });

  testWidgets('the style beats that of the theme, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final data = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionFunnelChartStyle(
          barColor: themed,
          gap: 20,
          labelStyle: TextStyle(color: themed, fontSize: 18),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: const Center(
            child: SizedBox(
              width: 400,
              child: RefractionFunnelChart(
                steps: steps,
                style: RefractionFunnelChartStyle(
                  barColor: own,
                  labelStyle: TextStyle(color: own),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final bar = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(FractionallySizedBox).first,
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect((bar.decoration as BoxDecoration).color, own);
    final label = tester.widget<Text>(find.text('Sign-ups')).style!;
    expect(label.color, own);
    expect(label.fontSize, 18);
    expect(label.fontWeight, FontWeight.w600);
    expect(
      tester.widget<Text>(find.text('−750 dropped')).style!.color,
      data.colors.destructiveText,
    );
    // What is between two steps starts under the name, with the theme's gap.
    expect(
      tester.getTopLeft(find.text('25.0% continue')).dx,
      tester.getTopLeft(find.text('Sign-ups')).dx,
    );
    expect(
      tester.getTopLeft(find.text('Sign-ups')).dx -
          tester.getTopRight(find.text('2')).dx,
      20,
    );
  });

  testWidgets('a style can end the bars with a line, which none has itself', (
    tester,
  ) async {
    BoxBorder? line() {
      final bar = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(FractionallySizedBox).at(1),
          matching: find.byType(DecoratedBox),
        ),
      );
      return (bar.decoration as BoxDecoration).border;
    }

    await tester.pumpWidget(app(const RefractionFunnelChart(steps: steps)));
    expect(line(), isNull);

    await tester.pumpWidget(
      app(
        const RefractionFunnelChart(
          steps: steps,
          style: RefractionFunnelChartStyle(barBorderWidth: 3),
        ),
      ),
    );
    final primary = RefractionThemeData.minimalLight().colors.primary;
    expect(
      line(),
      BorderDirectional(end: BorderSide(color: primary, width: 3)),
    );
    // The line takes no room of its own.
    expect(fill(tester, 1).width, 99.5);
  });

  testWidgets(
    'keeps an outline in a theme without borders, unless told not to',
    (tester) async {
      Future<double?> outline(RefractionFunnelChartStyle? style) async {
        await tester.pumpWidget(
          MaterialApp(
            home: RefractionTheme(
              data: RefractionThemeData.minimalLight().copyWith(borderWidth: 0),
              child: RefractionFunnelChart(steps: steps, style: style),
            ),
          ),
        );
        final step = tester.widget<Container>(
          find
              .descendant(
                of: find.byType(RefractionFunnelChart),
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is Container &&
                      widget.foregroundDecoration != null,
                ),
              )
              .first,
        );
        return (step.foregroundDecoration! as BoxDecoration).border?.top.width;
      }

      expect(await outline(null), 1);
      expect(
        await outline(const RefractionFunnelChartStyle(borderWidth: 3)),
        3,
      );
      expect(
        await outline(const RefractionFunnelChartStyle(borderWidth: 0)),
        isNull,
      );
    },
  );

  testWidgets('has no loose dot where the loss wraps to its own line', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        app(
          const RefractionFunnelChart(steps: steps),
          width: 200,
          direction: direction,
        ),
      );
      final went = tester.getRect(find.text('25.0% continue'));
      final lost = tester.getRect(find.text('−750 dropped'));
      expect(lost.top, greaterThanOrEqualTo(went.bottom));
      final dot = tester.getRect(find.text('·').first);
      final shown = tester.getRect(
        find
            .ancestor(
              of: find.text('25.0% continue'),
              matching: find.byType(ClipRect),
            )
            .first,
      );
      expect(shown.overlaps(dot), isFalse, reason: '$direction');
    }

    await tester.pumpWidget(app(const RefractionFunnelChart(steps: steps)));
    final dot = tester.getRect(find.text('·').first);
    expect(
      dot.left,
      greaterThan(tester.getRect(find.text('25.0% continue')).right),
    );
    expect(
      dot.right,
      lessThanOrEqualTo(tester.getRect(find.text('−750 dropped')).left),
    );
  });

  testWidgets('keeps a figure on one line, and leaves out an empty '
      'description', (tester) async {
    await tester.pumpWidget(
      app(
        const RefractionFunnelChart(
          steps: [
            RefractionFunnelStep(
              label: 'A label that is far longer than the room there is for it',
              value: 1234567890,
              description: '',
            ),
          ],
        ),
        width: 320,
      ),
    );
    expect(tester.widget<Text>(find.text('1,234,567,890')).softWrap, isFalse);
    expect(find.text(''), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('a value that is no number has no share', () {
    final figures = funnelFigures([10, double.nan], 8);
    expect(figures[1].shareOfTop, 0);
    expect(figures[1].barPercent, 8);
  });

  testWidgets('the figures of every step end at the edge', (tester) async {
    await tester.pumpWidget(
      app(const RefractionFunnelChart(steps: steps), width: 700),
    );
    final ends = [
      for (final value in ['1,000', '250', '20'])
        tester.getRect(find.text(value)).right,
    ];
    expect(ends.toSet(), hasLength(1));
    final chart = tester.getRect(find.byType(RefractionFunnelChart));
    expect(chart.right - ends.first, lessThan(24));
  });

  expectReadableInEveryTheme(
    'a funnel that falls, stays and grows',
    () => const RefractionFunnelChart(
      steps: [
        RefractionFunnelStep(
          label: 'Visitors',
          value: 1000,
          description: 'All pages',
        ),
        RefractionFunnelStep(
          label: 'Sign-ups',
          value: 250,
          description: 'A long description that runs past the end of its bar',
        ),
        RefractionFunnelStep(label: 'Trials', value: 250),
        RefractionFunnelStep(label: 'Purchases', value: 400),
      ],
    ),
  );
}
