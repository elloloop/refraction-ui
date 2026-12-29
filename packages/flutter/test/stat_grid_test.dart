import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('RefractionStatGrid renders all stat values and labels', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionStatGrid(
          items: [
            RefractionStatGridItem(
              value: Text('99.9%'),
              label: Text('UPTIME_LABEL'),
            ),
            RefractionStatGridItem(
              value: Text('10M+'),
              label: Text('REQUESTS_LABEL'),
            ),
          ],
        ),
      ),
    );

    expect(find.text('99.9%'), findsOneWidget);
    expect(find.text('UPTIME_LABEL'), findsOneWidget);
    expect(find.text('10M+'), findsOneWidget);
    expect(find.text('REQUESTS_LABEL'), findsOneWidget);
  });

  List<RefractionStatGridItem> stats(int count) => [
    for (var i = 0; i < count; i++)
      RefractionStatGridItem(value: Text('V$i'), label: Text('Label $i')),
  ];

  testWidgets('three columns where there is room, one on a phone', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<List<Offset>> places(double width) async {
      tester.view.physicalSize = Size(width, 900);
      await tester.pumpWidget(
        buildTestApp(RefractionStatGrid(items: stats(4))),
      );
      return [for (var i = 0; i < 4; i++) tester.getTopLeft(find.text('V$i'))];
    }

    final wide = await places(900);
    expect(wide.map((place) => place.dy).toSet(), hasLength(2));
    expect(wide[3].dx, wide[0].dx);
    final phone = await places(390);
    expect(phone.map((place) => place.dx).toSet(), hasLength(1));
    expect(phone.map((place) => place.dy).toSet(), hasLength(4));
  });

  testWidgets('a value and its label are read as one', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(buildTestApp(RefractionStatGrid(items: stats(2))));
    expect(find.semantics.byLabel('V0\nLabel 0'), findsOne);
    semantics.dispose();
  });

  testWidgets('a parameter beats the style, then the theme, then the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final data = RefractionThemeData.minimalLight();
    Future<void> show(
      RefractionStatGrid grid, {
      List<RefractionComponentStyle> componentStyles = const [],
    }) => tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data.copyWith(componentStyles: componentStyles),
          child: Scaffold(body: grid),
        ),
      ),
    );
    TextStyle of(String text) =>
        DefaultTextStyle.of(tester.element(find.text(text))).style;
    double gap() =>
        tester.getTopLeft(find.text('V1')).dx -
        tester.getTopLeft(find.text('V0')).dx;

    await show(RefractionStatGrid(items: stats(2)));
    expect(of('V0').color, data.colors.primaryText);
    expect(of('Label 0').color, data.colors.mutedForeground);
    expect(gap(), (800 - 32) / 2 + 32);

    const styles = [
      RefractionStatGridStyle(
        valueStyle: TextStyle(color: themed, fontSize: 40),
        labelStyle: TextStyle(color: themed),
        gap: 20,
      ),
    ];
    await show(
      RefractionStatGrid(
        items: stats(2),
        style: const RefractionStatGridStyle(valueStyle: TextStyle(color: own)),
      ),
      componentStyles: styles,
    );
    expect(of('V0').color, own);
    expect(of('V0').fontSize, 40);
    expect(of('Label 0').color, themed);
    expect(gap(), (800 - 20) / 2 + 20);

    await show(
      RefractionStatGrid(items: stats(2), gap: 8),
      componentStyles: styles,
    );
    expect(gap(), (800 - 8) / 2 + 8);
  });

  expectReadableInEveryTheme(
    'a grid of stats',
    () => RefractionStatGrid(items: stats(5)),
  );

  testWidgets('goes from three columns to two before it gets to one', (
    tester,
  ) async {
    Future<int> columnsIn(double width, {int? columns, int count = 5}) async {
      await tester.pumpWidget(
        buildTestApp(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: RefractionStatGrid(items: stats(count), columns: columns),
            ),
          ),
        ),
      );
      return {
        for (var i = 0; i < count; i++) tester.getTopLeft(find.text('V$i')).dx,
      }.length;
    }

    expect(await columnsIn(640), 3);
    expect(await columnsIn(500), 2);
    expect(await columnsIn(300), 1);
    expect(await columnsIn(790, columns: 2), 2);
    expect(await columnsIn(200, columns: RefractionStatGrid.auto), 1);
    // Two of three columns: room is left at the end.
    await columnsIn(640, columns: RefractionStatGrid.auto, count: 2);
    expect(
      tester.getTopLeft(find.text('V1')).dx,
      closeTo((640 - 64) / 3 + 32, 0.01),
    );
  });

  testWidgets('cards are as high as the highest of their row', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionStatGrid(
          variant: RefractionStatGridVariant.card,
          layout: RefractionStatGridLayout.labelFirst,
          items: [
            RefractionStatGridItem(
              value: Text('12'),
              label: Text('Orders'),
              description: Text('Three more than last week'),
            ),
            RefractionStatGridItem(value: Text('3'), label: Text('Refunds')),
          ],
        ),
      ),
    );
    Rect card(String text) => tester.getRect(
      find
          .ancestor(of: find.text(text), matching: find.byType(Container))
          .first,
    );
    expect(card('Orders').height, card('Refunds').height);
    expect(card('Refunds').left - card('Orders').right, 12);
    expect(
      tester.getTopLeft(find.text('Orders')) - card('Orders').topLeft,
      const Offset(17, 17),
    );
    expect(
      tester.getTopLeft(find.text('Orders')).dy,
      lessThan(tester.getTopLeft(find.text('12')).dy),
    );
    expect(
      tester.getTopLeft(find.text('Three more than last week')).dy,
      greaterThan(tester.getBottomLeft(find.text('12')).dy),
    );
    TextStyle of(String text) =>
        DefaultTextStyle.of(tester.element(find.text(text))).style;
    expect(of('12').fontSize, 24);
    expect(
      of('12').color,
      RefractionThemeData.minimalLight().colors.cardForeground,
    );
  });

  testWidgets('a tone colors the value, and the style can say how', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    final colors = RefractionThemeData.minimalLight().colors;
    Future<List<Color?>> valueColors([RefractionStatGridStyle? style]) async {
      await tester.pumpWidget(
        buildTestApp(
          RefractionStatGrid(
            style: style,
            items: [
              for (final tone in RefractionStatTone.values)
                RefractionStatGridItem(
                  value: Text(tone.name),
                  label: const Text('Figure'),
                  tone: tone,
                ),
            ],
          ),
        ),
      );
      return [
        for (final tone in RefractionStatTone.values)
          DefaultTextStyle.of(tester.element(find.text(tone.name))).style.color,
      ];
    }

    expect(await valueColors(), [
      colors.primaryText,
      colors.successText,
      colors.destructiveText,
      colors.warningText,
    ]);
    expect(
      await valueColors(
        const RefractionStatGridStyle(
          valueStyle: TextStyle(color: own),
          valueColors: {RefractionStatTone.caution: own},
        ),
      ),
      [own, colors.successText, colors.destructiveText, own],
    );
  });

  testWidgets('is a list for a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(
        RefractionStatGrid(items: stats(2), semanticLabel: 'This month'),
      ),
    );
    final list = tester.getSemantics(find.bySemanticsLabel('This month'));
    expect(list.getSemanticsData().role, SemanticsRole.list);
    final item = tester.getSemantics(find.text('V0'));
    expect(item.getSemanticsData().role, SemanticsRole.listItem);
    semantics.dispose();
  });

  expectReadableInEveryTheme(
    'cards in every tone',
    () => RefractionStatGrid(
      variant: RefractionStatGridVariant.card,
      layout: RefractionStatGridLayout.labelFirst,
      columns: RefractionStatGrid.auto,
      items: [
        for (final tone in RefractionStatTone.values)
          RefractionStatGridItem(
            value: const Text('1,284'),
            label: const Text('Orders'),
            description: const Text('+3% vs last month'),
            tone: tone,
          ),
      ],
    ),
  );

  testWidgets('the first stat is at the right from right to left', (
    tester,
  ) async {
    await tester.pumpWidget(
      _small(
        RefractionStatGrid(items: stats(2)),
        direction: TextDirection.rtl,
        width: 600,
      ),
    );
    expect(
      tester.getTopLeft(find.text('V0')).dx,
      greaterThan(tester.getTopLeft(find.text('V1')).dx),
    );
  });

  testWidgets('long words stay inside at twice the text size', (tester) async {
    await tester.pumpWidget(
      _small(
        const RefractionStatGrid(
          variant: RefractionStatGridVariant.card,
          items: [
            RefractionStatGridItem(
              value: Text('Donaudampfschifffahrtsgesellschaftskapitaensmuetze'),
              label: Text('Donaudampfschifffahrtsgesellschaftskapitaensmuetze'),
            ),
          ],
        ),
        scale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
  });
}

Widget _small(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double width = 320,
  double scale = 1,
  bool still = false,
}) => MaterialApp(
  home: RefractionTheme(
    data: RefractionThemeData.light(),
    child: MediaQuery(
      data: MediaQueryData(
        textScaler: TextScaler.linear(scale),
        disableAnimations: still,
      ),
      child: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: SingleChildScrollView(
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(width: width, child: child),
            ),
          ),
        ),
      ),
    ),
  ),
);
