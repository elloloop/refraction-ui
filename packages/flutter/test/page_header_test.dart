import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget app(
    Widget child, {
    double width = 800,
    TextDirection direction = TextDirection.ltr,
  }) => MaterialApp(
    home: RefractionTheme(
      data: RefractionThemeData.minimalLight(),
      child: Align(
        alignment: Alignment.topLeft,
        child: Directionality(
          textDirection: direction,
          child: SizedBox(width: width, child: child),
        ),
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

  testWidgets('actions stay beside the text as long as it has 256', (
    tester,
  ) async {
    const header = RefractionPageHeader(
      title: Text('Members'),
      actions: [action],
    );
    await tester.pumpWidget(app(header, width: 256 + 16 + 100));
    expect(tester.getTopRight(actionFinder), const Offset(372, 0));
    await tester.pumpWidget(app(header, width: 371));
    expect(tester.getTopLeft(actionFinder).dx, 0);
    await tester.pumpWidget(
      app(header, width: 372, direction: TextDirection.rtl),
    );
    expect(tester.getTopLeft(actionFinder), Offset.zero);
  });

  testWidgets('on a phone they stand beside the title whenever both fit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const header = RefractionPageHeader(
      title: Text('Jobs'),
      description: Text('2 waiting for you, and a few more words than fit'),
      actions: [action],
    );
    await tester.pumpWidget(app(header, width: 358));
    expect(tester.getTopRight(actionFinder), const Offset(358, 0));
    // With less than 192 for the description it goes below.
    await tester.pumpWidget(app(header, width: 300));
    expect(tester.getTopLeft(actionFinder).dx, 0);
    expect(tester.getTopLeft(actionFinder).dy, greaterThan(0));
  });

  testWidgets('many actions go below the text, on as many lines as they need', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        RefractionPageHeader(
          title: const Text('Members'),
          actions: [
            for (var i = 0; i < 6; i++)
              SizedBox(key: ValueKey(i), width: 100, height: 32),
          ],
        ),
        width: 600,
      ),
    );
    final below = tester.getBottomLeft(find.text('Members')).dy + 16;
    expect(
      [for (var i = 0; i < 6; i++) tester.getTopLeft(find.byKey(ValueKey(i)))],
      [
        for (var i = 0; i < 5; i++) Offset(i * 108, below),
        Offset(0, below + 40),
      ],
    );
  });

  testWidgets(
    'with fullWidthActions they fill a line of their own on a phone',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const header = RefractionPageHeader(
        title: Text('Members'),
        fullWidthActions: true,
        actions: [
          SizedBox(key: Key('first'), width: 60, height: 32),
          SizedBox(key: Key('second'), width: 100, height: 32),
        ],
      );
      final first = find.byKey(const Key('first'));
      final second = find.byKey(const Key('second'));

      tester.view.physicalSize = const Size(639, 800);
      await tester.pumpWidget(app(header, width: 600));
      // 600 less the actions and the gap leaves 432: half of it for each.
      expect(tester.getSize(first).width, 60 + 216);
      expect(tester.getSize(second).width, 100 + 216);
      expect(tester.getTopRight(second).dx, 600);
      expect(
        tester.getTopLeft(first).dy,
        tester.getBottomLeft(find.text('Members')).dy + 16,
      );

      tester.view.physicalSize = const Size(640, 800);
      await tester.pumpWidget(app(header, width: 600));
      expect(tester.getSize(first).width, 60);
      expect(tester.getTopRight(second), const Offset(600, 0));
    },
  );

  testWidgets('has the sizes of the web', (tester) async {
    await tester.pumpWidget(
      app(
        const RefractionPageHeader(
          kicker: Text('WORKSPACE'),
          title: Text('Members'),
          description: Text('Everyone here'),
        ),
      ),
    );
    expect(tester.getSize(find.text('WORKSPACE')).height, 16);
    expect(tester.getSize(find.text('Members')).height, 24);
    final kicker = tester
        .widget<RichText>(
          find.descendant(
            of: find.text('WORKSPACE'),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style!;
    expect(kicker.fontWeight, FontWeight.w600);
    expect(kicker.letterSpacing, moreOrLessEquals(0.05 * 11));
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

  testWidgets('writes its kicker in capitals across the whole width', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const RefractionPageHeader(kicker: Text('Team'), title: Text('A'))),
    );
    expect(find.text('TEAM'), findsOneWidget);
    expect(tester.getSize(find.byType(RefractionPageHeader)).width, 800);
  });

  testWidgets('its description is at most 65 characters wide', (tester) async {
    Future<double> widest(double fontSize) async {
      await tester.pumpWidget(
        app(
          RefractionPageHeader(
            title: const Text('A'),
            description: const SizedBox(
              key: Key('description'),
              width: double.infinity,
              height: 8,
            ),
            style: RefractionPageHeaderStyle(
              descriptionStyle: TextStyle(fontSize: fontSize),
            ),
          ),
          width: 800,
        ),
      );
      return tester.getSize(find.byKey(const Key('description'))).width;
    }

    // The test font draws each character as wide as it is high.
    expect(await widest(10), 650);
    expect(await widest(12), 780);
  });

  testWidgets('long words in large text fit a small phone', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 800)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      app(
        const SingleChildScrollView(
          child: RefractionPageHeader(
            kicker: Text(
              'Antidisestablishmentarianism and other very long words',
            ),
            title: Text(
              'Antidisestablishmentarianism and other very long words',
            ),
            description: Text(
              'Antidisestablishmentarianism and other very long words',
            ),
          ),
        ),
        width: 320,
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
