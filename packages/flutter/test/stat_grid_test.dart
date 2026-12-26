import 'package:flutter/material.dart';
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
}
