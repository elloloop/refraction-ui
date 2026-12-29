import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets(
    'RefractionNumberedSteps renders items with zero-padded ordinals',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionNumberedSteps(
            items: [
              RefractionNumberedStepItem(
                title: Text('FIRST_TITLE'),
                body: Text('FIRST_BODY'),
              ),
              RefractionNumberedStepItem(
                title: Text('SECOND_TITLE'),
                body: Text('SECOND_BODY'),
              ),
            ],
          ),
        ),
      );

      expect(find.text('01'), findsOneWidget);
      expect(find.text('FIRST_TITLE'), findsOneWidget);
      expect(find.text('FIRST_BODY'), findsOneWidget);

      expect(find.text('02'), findsOneWidget);
      expect(find.text('SECOND_TITLE'), findsOneWidget);
      expect(find.text('SECOND_BODY'), findsOneWidget);
    },
  );

  const items = [
    RefractionNumberedStepItem(title: Text('Connect'), body: Text('Sign in.')),
    RefractionNumberedStepItem(
      title: Text('Choose'),
      body: Text('Pick the folders that you want to share with your team.'),
    ),
    RefractionNumberedStepItem(title: Text('Share'), body: Text('Send it.')),
  ];

  expectReadableInEveryTheme(
    'numbered steps',
    () => const RefractionNumberedSteps(items: items),
  );

  testWidgets('there are fewer columns where the cards get too narrow', (
    tester,
  ) async {
    Future<int> columnsAt(double width) async {
      await tester.pumpWidget(
        themed(const RefractionNumberedSteps(items: items), width: width),
      );
      expect(tester.takeException(), isNull);
      final top = tester.getTopLeft(find.text('01')).dy;
      return [
        '01',
        '02',
        '03',
      ].where((n) => tester.getTopLeft(find.text(n)).dy == top).length;
    }

    expect(await columnsAt(700), 3);
    expect(await columnsAt(460), 2);
    expect(await columnsAt(300), 1);
  });

  testWidgets('four steps become two and two, never three and one', (
    tester,
  ) async {
    const four = RefractionNumberedSteps(
      items: [
        ...items,
        RefractionNumberedStepItem(title: Text('Done'), body: Text('Enjoy.')),
      ],
    );
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1000, 800);
    addTearDown(tester.view.reset);
    Future<List<Offset>> placesAt(double width) async {
      await tester.pumpWidget(themed(four, width: width));
      return [
        for (final number in ['01', '02', '03', '04'])
          tester.getTopLeft(find.text(number)),
      ];
    }

    final wide = await placesAt(900);
    expect({for (final place in wide) place.dy}, hasLength(1));
    // There is room for three.
    final narrow = await placesAt(700);
    expect(narrow[1].dy, narrow[0].dy);
    expect(narrow[2].dy, greaterThan(narrow[0].dy));
    expect(narrow[2].dx, narrow[0].dx);
    expect(narrow[3].dy, narrow[2].dy);
  });

  testWidgets('a list, whose titles are headings of the level you give', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        const RefractionNumberedSteps(
          items: items,
          headingLevel: 3,
          semanticLabel: 'How it works',
        ),
      ),
    );
    expect(find.bySemanticsLabel('How it works'), findsOneWidget);
    final step = tester.getSemantics(find.text('Connect'));
    expect(step.label, 'Connect');
    expect(step.headingLevel, 3);
    semantics.dispose();
  });

  testWidgets('the cards of a row are equally high', (tester) async {
    await tester.pumpWidget(
      themed(const RefractionNumberedSteps(items: items), width: 700),
    );
    final heights = {
      for (final element in find.byType(Container).evaluate())
        element.size!.height,
    };
    expect(heights, hasLength(1));
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionNumberedStepsStyle(
          background: brand,
          ordinalColor: brand,
          padding: EdgeInsets.all(30),
          gap: 40,
        ),
      ],
    );
    Container card() => tester.widget(find.byType(Container).first);
    Color? fill() => (card().decoration! as BoxDecoration).color;
    Color? ink() => tester.widget<Text>(find.text('01')).style?.color;

    await tester.pumpWidget(
      themed(const RefractionNumberedSteps(items: items), theme: data),
    );
    expect((fill(), ink()), (brand, brand));
    expect(card().padding, const EdgeInsets.all(30));
    Finder cardOf(String number) =>
        find.ancestor(of: find.text(number), matching: find.byType(Container));
    expect(
      tester.getTopLeft(cardOf('02')).dx - tester.getTopRight(cardOf('01')).dx,
      40,
    );

    await tester.pumpWidget(
      themed(
        const RefractionNumberedSteps(
          items: items,
          style: RefractionNumberedStepsStyle(background: own),
        ),
        theme: data,
      ),
    );
    expect((fill(), ink()), (own, brand));

    final plain = RefractionThemeData.light();
    await tester.pumpWidget(
      themed(const RefractionNumberedSteps(items: items), theme: plain),
    );
    expect((fill(), ink()), (plain.colors.card, plain.colors.primaryText));
  });

  testWidgets(
    'each word of a step is read by itself, in the web line heights',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        buildTestApp(
          const RefractionNumberedSteps(
            items: [
              RefractionNumberedStepItem(
                title: Text('One'),
                body: Text('Body'),
              ),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('One'), findsOneWidget);
      expect(find.bySemanticsLabel('Body'), findsOneWidget);
      expect(tester.getSize(find.text('01')).height, 20);
      semantics.dispose();
    },
  );

  testWidgets('the words can be selected', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: const Scaffold(
            body: RefractionNumberedSteps(
              items: [
                RefractionNumberedStepItem(title: Text('A'), body: Text('B')),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.byType(SelectionArea), findsOneWidget);
  });

  testWidgets('long words at large text, from the right, stay in the room', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: SizedBox(
                  width: 320,
                  child: RefractionNumberedSteps(
                    items: [
                      RefractionNumberedStepItem(
                        title: Text(
                          'Pneumonoultramicroscopicsilicovolcanoconiosis',
                        ),
                        body: Text('B'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
