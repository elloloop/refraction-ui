import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget app(Widget child, {double width = 800}) => MaterialApp(
    home: RefractionTheme(
      data: RefractionThemeData.minimalLight(),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: width, child: child),
      ),
    ),
  );

  const action = SizedBox(key: Key('action'), width: 100, height: 32);
  final actionFinder = find.byKey(const Key('action'));

  testWidgets('reads its title as a heading', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      app(
        const RefractionPageHeader(
          kicker: Text('WORKSPACE'),
          title: Text('Members'),
          description: Text('Everyone here'),
          headingLevel: 2,
        ),
      ),
    );
    final title = tester.getSemantics(find.text('Members'));
    expect(title, isSemantics(label: 'Members', isHeader: true));
    expect(title.headingLevel, 2);
    final heights = [
      for (final text in ['WORKSPACE', 'Members', 'Everyone here'])
        tester.getTopLeft(find.text(text)).dy,
    ];
    expect(heights, orderedEquals([...heights]..sort()));
    semantics.dispose();
  });

  testWidgets('puts actions at the end, and under the text when narrow', (
    tester,
  ) async {
    const header = RefractionPageHeader(
      title: Text('Members'),
      actions: [action],
    );
    await tester.pumpWidget(app(header));
    expect(tester.getTopRight(actionFinder), const Offset(800, 0));

    await tester.pumpWidget(app(header, width: 320));
    expect(tester.getTopLeft(actionFinder).dx, 0);
    expect(
      tester.getTopLeft(actionFinder).dy,
      greaterThan(tester.getBottomLeft(find.text('Members')).dy),
    );
  });

  testWidgets('many actions wrap and leave room for the text', (tester) async {
    await tester.pumpWidget(
      app(
        RefractionPageHeader(
          title: const Text('Members'),
          actions: [
            for (var i = 0; i < 6; i++) const SizedBox(width: 100, height: 32),
          ],
        ),
        width: 600,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(Wrap)).width, lessThanOrEqualTo(328));
  });

  testWidgets('buttons sit side by side at their own width', (tester) async {
    await tester.pumpWidget(
      app(
        RefractionPageHeader(
          title: const Text('Members'),
          actions: [
            for (final label in ['Export', 'Invite'])
              RefractionButton(onPressed: () {}, child: Text(label)),
          ],
        ),
      ),
    );
    final buttons = find.byType(RefractionButton);
    expect(tester.getTopRight(buttons.last), const Offset(800, 0));
    expect(
      tester.getTopLeft(buttons.last).dx - tester.getTopRight(buttons.first).dx,
      8,
    );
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
    'a page header',
    () => Column(
      spacing: 24,
      children: [
        const RefractionPageHeader(title: Text('Members')),
        RefractionPageHeader(
          kicker: const Text('Settings'),
          title: const Text('Members'),
          description: const Text('Who may open this workspace, and as what.'),
          actions: [
            RefractionButton(onPressed: () {}, child: const Text('Invite')),
          ],
        ),
      ],
    ),
  );

  testWidgets('its style goes before the theme, and the theme before tokens', (
    tester,
  ) async {
    const header = Text('Members');
    await tester.pumpWidget(styled(const RefractionPageHeader(title: header)));
    expect(styleOf(tester, 'Members').fontSize, 20);

    const themed = RefractionPageHeaderStyle(
      titleStyle: TextStyle(fontSize: 24, letterSpacing: 1),
    );
    await tester.pumpWidget(
      styled(const RefractionPageHeader(title: header), themed),
    );
    expect(styleOf(tester, 'Members').fontSize, 24);

    await tester.pumpWidget(
      styled(
        const RefractionPageHeader(
          title: header,
          style: RefractionPageHeaderStyle(titleStyle: TextStyle(fontSize: 28)),
        ),
        themed,
      ),
    );
    expect(styleOf(tester, 'Members').fontSize, 28);
    expect(styleOf(tester, 'Members').letterSpacing, 1);
  });

  testWidgets('a title alone stands level with its actions', (tester) async {
    await tester.pumpWidget(
      styled(
        const RefractionPageHeader(
          title: Text('Members'),
          actions: [SizedBox(key: Key('action'), width: 80, height: 40)],
        ),
      ),
    );
    expect(
      tester.getCenter(find.text('Members')).dy,
      tester.getCenter(find.byKey(const Key('action'))).dy,
    );
  });
}
