import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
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

  testWidgets('RefractionAccordion renders correctly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionAccordion(
          children: [
            RefractionAccordionItem(
              title: Text('Item 1'),
              content: Text('Content 1'),
            ),
          ],
        ),
      ),
    );

    expect(find.text('Item 1'), findsOneWidget);
  });

  testWidgets('RefractionAccordion toggles content', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionAccordion(
          children: [
            RefractionAccordionItem(
              title: Text('Item 1'),
              content: Text('Content 1'),
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.text('Item 1'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Item 1'));
    await tester.pumpAndSettle();
  });

  testWidgets('RefractionAccordion allowMultiple works', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionAccordion(
          allowMultiple: true,
          children: [
            RefractionAccordionItem(
              title: Text('Item 1'),
              content: Text('Content 1'),
            ),
            RefractionAccordionItem(
              title: Text('Item 2'),
              content: Text('Content 2'),
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.text('Item 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Item 2'));
    await tester.pumpAndSettle();
  });

  const two = [
    RefractionAccordionItem(title: Text('Item 1'), content: Text('Content 1')),
    RefractionAccordionItem(title: Text('Item 2'), content: Text('Content 2')),
  ];

  bool open(WidgetTester tester, String content) =>
      tester
          .widget<AnimatedCrossFade>(
            find.ancestor(
              of: find.text(content),
              matching: find.byType(AnimatedCrossFade),
            ),
          )
          .crossFadeState ==
      CrossFadeState.showSecond;

  testWidgets('Enter opens the title with the focus and shows its ring', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(const RefractionAccordion(children: two)),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final title = tester.widget<Container>(
      find
          .ancestor(of: find.text('Item 2'), matching: find.byType(Container))
          .first,
    );
    expect(title.foregroundDecoration, isNotNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(open(tester, 'Content 1'), isFalse);
    expect(open(tester, 'Content 2'), isTrue);
  });

  testWidgets('a screen reader hears whether an item is open', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(const RefractionAccordion(children: two)),
    );
    Matcher item({required bool expanded}) => isSemantics(
      label: 'Item 1',
      isButton: true,
      hasExpandedState: true,
      isExpanded: expanded,
      hasTapAction: true,
    );
    expect(tester.getSemantics(find.text('Item 1')), item(expanded: false));
    expect(find.bySemanticsLabel('Content 1'), findsNothing);
    await tester.tap(find.text('Item 1'));
    await tester.pumpAndSettle();
    expect(tester.getSemantics(find.text('Item 1')), item(expanded: true));
    expect(find.bySemanticsLabel('Content 1'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a long title wraps beside the chevron', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        SizedBox(
          width: 200,
          child: RefractionAccordion(
            children: [
              RefractionAccordionItem(
                title: Text('How do I change my plan? ' * 4),
                content: const Text('Content'),
              ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a system that asks for less motion gets none', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: RefractionTheme(
            data: RefractionThemeData.minimalLight(),
            child: const Scaffold(body: RefractionAccordion(children: two)),
          ),
        ),
      ),
    );
    expect(
      tester
          .widget<AnimatedCrossFade>(find.byType(AnimatedCrossFade).first)
          .duration,
      Duration.zero,
    );
  });

  testWidgets('an item can be open from the start', (tester) async {
    Future<List<bool>> open({required bool allowMultiple}) async {
      await tester.pumpWidget(
        buildTestApp(
          RefractionAccordion(
            key: ValueKey(allowMultiple),
            allowMultiple: allowMultiple,
            initialValue: const ['1', '2'],
            children: const [
              RefractionAccordionItem(title: Text('A'), content: Text('a')),
              RefractionAccordionItem(title: Text('B'), content: Text('b')),
              RefractionAccordionItem(title: Text('C'), content: Text('c')),
            ],
          ),
        ),
      );
      return [
        for (final fade in tester.widgetList<AnimatedCrossFade>(
          find.byType(AnimatedCrossFade),
        ))
          fade.crossFadeState == CrossFadeState.showSecond,
      ];
    }

    expect(await open(allowMultiple: true), [false, true, true]);
    expect(await open(allowMultiple: false), [false, true, false]);

    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    expect(tester.getSemantics(find.text('B')), isSemantics(isExpanded: false));
  });

  const named = [
    RefractionAccordionItem(value: 'a', title: Text('A'), content: Text('a')),
    RefractionAccordionItem(value: 'b', title: Text('B'), content: Text('b')),
  ];

  testWidgets('it opens the items it is told to and tells which are open', (
    tester,
  ) async {
    final heard = <List<String>>[];
    await tester.pumpWidget(
      buildTestApp(
        RefractionAccordion(
          initialValue: const ['b'],
          onChanged: heard.add,
          children: named,
        ),
      ),
    );
    expect(open(tester, 'b'), isTrue);
    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect((open(tester, 'a'), open(tester, 'b')), (true, false));
    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect(open(tester, 'a'), isFalse);
    expect(heard, [
      ['a'],
      <String>[],
    ]);
  });

  testWidgets('its owner can decide which items are open', (tester) async {
    final heard = <List<String>>[];
    Widget accordion(List<String> value) => buildTestApp(
      RefractionAccordion(
        allowMultiple: true,
        value: value,
        onChanged: heard.add,
        children: named,
      ),
    );
    await tester.pumpWidget(accordion(const ['a']));
    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    expect((open(tester, 'a'), open(tester, 'b')), (true, false));
    expect(heard.single, ['a', 'b']);
    await tester.pumpWidget(accordion(heard.single));
    await tester.pumpAndSettle();
    expect((open(tester, 'a'), open(tester, 'b')), (true, true));
  });

  testWidgets('one that is not collapsible keeps an item open', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionAccordion(
          collapsible: false,
          initialValue: ['a'],
          children: named,
        ),
      ),
    );
    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect(open(tester, 'a'), isTrue);
    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    expect((open(tester, 'a'), open(tester, 'b')), (false, true));
  });

  testWidgets('an item that is not enabled keeps its place and stays closed', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(
        const RefractionAccordion(
          style: RefractionAccordionStyle(disabledOpacity: 0.3),
          children: [
            RefractionAccordionItem(
              title: Text('A'),
              content: Text('a'),
              enabled: false,
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect(open(tester, 'a'), isFalse);
    expect(
      tester
          .widget<Opacity>(
            find
                .ancestor(of: find.text('A'), matching: find.byType(Opacity))
                .first,
          )
          .opacity,
      0.3,
    );
    expect(
      tester.getSemantics(find.text('A')),
      isSemantics(hasEnabledState: true, isEnabled: false),
    );
    handle.dispose();
  });

  testWidgets('a title is a heading and still a button', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(const RefractionAccordion(headingLevel: 2, children: two)),
    );
    final title = tester.getSemantics(find.text('Item 1'));
    expect(title.headingLevel, 2);
    expect(title, isSemantics(isHeader: true, isButton: true));
    handle.dispose();
  });

  testWidgets('a style sets how long it takes to open', (tester) async {
    const slow = Duration(milliseconds: 700);
    await tester.pumpWidget(
      buildTestApp(
        const RefractionAccordion(
          style: RefractionAccordionStyle(duration: slow),
          children: two,
        ),
      ),
    );
    expect(
      tester
          .widget<AnimatedCrossFade>(find.byType(AnimatedCrossFade).first)
          .duration,
      slow,
    );
  });

  testWidgets('its own style wins over the theme, and the theme over the '
      'tokens', (tester) async {
    final light = RefractionThemeData.minimalLight();
    Future<(Color?, double?)> look(
      List<RefractionComponentStyle<dynamic>> themed, [
      RefractionAccordionStyle? own,
    ]) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: light.copyWith(componentStyles: themed),
            child: Scaffold(
              body: RefractionAccordion(style: own, children: two),
            ),
          ),
        ),
      );
      // The chevron takes a moment to change its colour.
      await tester.pumpAndSettle();
      final chevron = tester.widget<RefractionIcon>(
        find.byType(RefractionIcon).first,
      );
      return (chevron.color, chevron.size);
    }

    expect(await look(const []), (light.colors.mutedForeground, 16.0));
    const themed = <RefractionComponentStyle<dynamic>>[
      RefractionAccordionStyle(
        chevronColor: Color(0xFF112233),
        chevronSize: 24,
      ),
    ];
    expect(await look(themed), (const Color(0xFF112233), 24.0));
    expect(
      await look(
        themed,
        const RefractionAccordionStyle(chevronColor: Color(0xFF445566)),
      ),
      (const Color(0xFF445566), 24.0),
    );
  });

  testWidgets('open content is a region named by its question', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(const RefractionAccordion(children: two)),
    );
    final title = find.text((two.first.title as Text).data!);
    expect(tester.getSemantics(title).getSemanticsData().controlsNodes, isNull);
    await tester.tap(title);
    await tester.pumpAndSettle();
    final id = tester
        .getSemantics(title)
        .getSemanticsData()
        .controlsNodes!
        .single;
    expect(
      tester.getSemantics(find.bySemanticsIdentifier(id)),
      isSemantics(label: (two.first.title as Text).data),
    );
    expect(
      tester.getSemantics(find.bySemanticsIdentifier(id)).role,
      SemanticsRole.region,
    );
    semantics.dispose();
  });

  testWidgets('two items of one name do not crash, and names keep state', (
    tester,
  ) async {
    const same = RefractionAccordionItem(
      value: 'a',
      title: Text('Same'),
      content: Text('Body'),
    );
    await tester.pumpWidget(
      buildTestApp(const RefractionAccordion(children: [same, same])),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Same'), findsNWidgets(2));
  });

  expectReadableInEveryTheme(
    'an accordion',
    () => const RefractionAccordion(children: two),
  );
}
