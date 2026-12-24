import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/funnel_math.dart';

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
    expect(fill(tester, 0).width, 400);
    expect(fill(tester, 1).width, 100);
    expect(fill(tester, 2).width, 24);
    expect(fill(tester, 1).left, 200);
  });

  testWidgets('fills from the right in right-to-left', (tester) async {
    await tester.pumpWidget(
      app(
        const RefractionFunnelChart(steps: steps),
        direction: TextDirection.rtl,
      ),
    );
    expect(fill(tester, 1).right, 600);
    expect(fill(tester, 1).width, 100);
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
}
