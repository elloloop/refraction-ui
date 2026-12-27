import 'package:example/layouts/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  Future<List<String>> pump(
    WidgetTester tester, {
    double width = 1280,
    RefractionThemeData? theme,
    DashboardLayoutState state = DashboardLayoutState.ready,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(width, 2400);
    addTearDown(tester.view.reset);
    final opened = <String>[];
    await tester.pumpWidget(
      RefractionTheme(
        data: theme ?? RefractionThemeData.light(),
        child: MaterialApp(
          home: DashboardLayout(state: state, onOpen: opened.add),
        ),
      ),
    );
    return opened;
  }

  final themes = {
    'light': RefractionThemeData.light(),
    'dark': RefractionThemeData.dark(),
  };
  for (final MapEntry(key: name, value: theme) in themes.entries) {
    for (final width in [390.0, 768.0, 1280.0]) {
      for (final state in DashboardLayoutState.values) {
        testWidgets('${state.name} fits $width px in $name', (tester) async {
          await pump(tester, width: width, theme: theme, state: state);
          expect(tester.takeException(), isNull);
          expect(
            find.descendant(
              of: find.byType(RefractionPageHeader),
              matching: find.text('Overview'),
            ),
            findsOneWidget,
          );
        });
      }
    }
  }

  testWidgets('leads from what needs attention to where it is settled', (
    tester,
  ) async {
    final opened = await pump(tester);
    await tester.tap(find.text('3 orders are past their dispatch date'));
    expect(opened, ['/orders?show=late']);
  });

  testWidgets('changes everything that depends on the period', (tester) async {
    final opened = await pump(tester, width: 390);
    expect(find.text('£24,486'), findsOneWidget);
    expect(find.text('Up 12% from £21,898'), findsOneWidget);
    // Few of something: how many more, not a percentage.
    expect(find.text('Up 5 from 21'), findsOneWidget);

    await tester.tap(find.text('7 days'));
    await tester.pumpAndSettle();
    expect(find.text('£6,800'), findsOneWidget);
    expect(find.text('Down 1% from £52.47'), findsOneWidget);
    expect(find.textContaining('Best: Sat 20, £1,380.'), findsOneWidget);

    await tester.tap(find.text('See all 131 orders'));
    expect(opened, ['/orders?period=7d']);
  });

  testWidgets('opens the latest orders and the pages behind the figures', (
    tester,
  ) async {
    final opened = await pump(tester);
    await tester.tap(find.text('Amara Diallo'));
    await tester.tap(find.text('Returns'));
    expect(opened, ['/orders/4821', '/returns?period=4w']);
  });

  testWidgets('shows no figure while loading, and keeps the labels', (
    tester,
  ) async {
    await pump(tester, state: DashboardLayoutState.loading);
    expect(find.text('Net sales'), findsOneWidget);
    expect(find.text('£24,486'), findsNothing);
    expect(find.text('7 days'), findsOneWidget);
  });

  testWidgets('offers one step instead of zeros before the first order', (
    tester,
  ) async {
    final opened = await pump(tester, state: DashboardLayoutState.empty);
    expect(find.text('7 days'), findsNothing);
    await tester.tap(find.text('Add a product'));
    expect(opened, ['/products/new']);
  });

  testWidgets('keeps what did load when sales fail, and tries again', (
    tester,
  ) async {
    await pump(tester, state: DashboardLayoutState.error);
    expect(find.text('Could not be loaded'), findsNWidgets(2));
    expect(find.text('474'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Sales could not be loaded'), findsNothing);
    expect(find.text('£24,486'), findsOneWidget);
  });
}
