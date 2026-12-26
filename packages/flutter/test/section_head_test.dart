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

  testWidgets('RefractionSectionHead renders kicker, title, and lede', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionSectionHead(
          kicker: Text('KICKER_TEXT'),
          title: Text('TITLE_TEXT'),
          lede: Text('LEDE_TEXT'),
        ),
      ),
    );

    expect(find.text('KICKER_TEXT'), findsOneWidget);
    expect(find.text('TITLE_TEXT'), findsOneWidget);
    expect(find.text('LEDE_TEXT'), findsOneWidget);
  });

  testWidgets('RefractionSectionHead handles alignment options', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionSectionHead(
          title: Text('CENTER_TITLE'),
          align: RefractionSectionHeadAlign.center,
        ),
      ),
    );

    final centerFinder = find.byType(Center);
    expect(centerFinder, findsOneWidget);

    await tester.pumpWidget(
      buildTestApp(
        const RefractionSectionHead(
          title: Text('LEFT_TITLE'),
          align: RefractionSectionHeadAlign.left,
        ),
      ),
    );

    expect(find.byType(Center), findsNothing);
  });

  /// [child] in a theme that has [themed] as its own style.
  Widget styled(Widget child, [RefractionComponentStyle<dynamic>? themed]) =>
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight().copyWith(
            componentStyles: [?themed],
          ),
          child: Scaffold(
            body: Align(alignment: Alignment.topLeft, child: child),
          ),
        ),
      );

  TextStyle styleOf(WidgetTester tester, String text) => tester
      .widget<RichText>(
        find.descendant(of: find.text(text), matching: find.byType(RichText)),
      )
      .text
      .style!;

  expectReadableInEveryTheme(
    'a section head',
    () => const Column(
      spacing: 24,
      children: [
        RefractionSectionHead(
          kicker: Text('Features'),
          title: Text('Everything in one place'),
          lede: Text('Plan, write and publish without leaving the page.'),
        ),
        RefractionSectionHead(
          align: RefractionSectionHeadAlign.left,
          kicker: Text('Guides'),
          title: Text('Start here'),
          lede: Text('Ten minutes from nothing to a first page.'),
        ),
      ],
    ),
  );

  testWidgets('its style goes before the theme, and the theme before tokens', (
    tester,
  ) async {
    await tester.pumpWidget(
      styled(const RefractionSectionHead(title: Text('Start here'))),
    );
    expect(styleOf(tester, 'Start here').fontSize, 36);

    const themed = RefractionSectionHeadStyle(
      titleStyle: TextStyle(fontSize: 40, letterSpacing: 1),
    );
    await tester.pumpWidget(
      styled(const RefractionSectionHead(title: Text('Start here')), themed),
    );
    expect(styleOf(tester, 'Start here').fontSize, 40);

    await tester.pumpWidget(
      styled(
        const RefractionSectionHead(
          title: Text('Start here'),
          style: RefractionSectionHeadStyle(
            titleStyle: TextStyle(fontSize: 48),
          ),
        ),
        themed,
      ),
    );
    expect(styleOf(tester, 'Start here').fontSize, 48);
    expect(styleOf(tester, 'Start here').letterSpacing, 1);
  });

  testWidgets('its title is larger in a wide window', (tester) async {
    const head = RefractionSectionHead(
      title: Text('Start here'),
      style: RefractionSectionHeadStyle(
        wideTitleStyle: TextStyle(letterSpacing: 3),
      ),
    );
    Future<TextStyle> at(double width) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, 600);
      await tester.pumpWidget(styled(head));
      return styleOf(tester, 'Start here');
    }

    addTearDown(tester.view.reset);
    final narrow = await at(639);
    expect(narrow.fontSize, 30);
    expect(narrow.letterSpacing, isNot(3));
    final wide = await at(640);
    expect((wide.fontSize, wide.letterSpacing), (36, 3));
  });

  testWidgets('its title is a heading', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      styled(const RefractionSectionHead(title: Text('Start here'))),
    );
    final title = tester.getSemantics(find.text('Start here'));
    expect(title, isSemantics(label: 'Start here', isHeader: true));
    expect(title.getSemanticsData().headingLevel, 2);

    await tester.pumpWidget(
      styled(
        const RefractionSectionHead(title: Text('Start here'), headingLevel: 1),
      ),
    );
    expect(tester.getSemantics(find.text('Start here')).headingLevel, 1);
    semantics.dispose();
  });
}
