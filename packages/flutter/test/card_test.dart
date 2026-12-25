import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

const _own = Color(0xFF0B7A4B);
const _themed = Color(0xFF7A0B4B);

const _parts = Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    RefractionCardHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RefractionCardTitle('Invite your team'),
          RefractionCardDescription('Three of ten seats are left.'),
        ],
      ),
    ),
    RefractionCardContent(child: Text('Invitations stay valid for a week.')),
    RefractionCardFooter(child: Text('Sent by email')),
  ],
);

Future<void> _pump(
  WidgetTester tester,
  Widget child,
  RefractionThemeData data,
) => tester.pumpWidget(
  MaterialApp(
    home: RefractionTheme(
      data: data,
      child: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  ),
);

BoxDecoration _box(WidgetTester tester) =>
    tester
            .widget<Container>(
              find.descendant(
                of: find.byType(RefractionCard),
                matching: find.byType(Container),
              ),
            )
            .decoration!
        as BoxDecoration;

TextStyle _text(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!;

EdgeInsets _room(WidgetTester tester, Type part) =>
    tester
            .widget<Padding>(
              find
                  .descendant(
                    of: find.byType(part),
                    matching: find.byType(Padding),
                  )
                  .first,
            )
            .padding
        as EdgeInsets;

void main() {
  expectReadableInEveryTheme(
    'a card with every part',
    () => const Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        children: [
          RefractionCard(width: 360, child: _parts),
          SizedBox(height: 16),
          RefractionCard(
            width: 240,
            padding: EdgeInsets.all(16),
            child: RefractionCardTitle(
              'Everything that changed in the shared workspace settings',
            ),
          ),
        ],
      ),
    ),
  );

  testWidgets('own style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    final light = RefractionThemeData.light();
    final themed = light.copyWith(
      componentStyles: const [
        RefractionCardStyle(
          background: _themed,
          borderWidth: 3,
          padding: 10,
          titleStyle: TextStyle(fontSize: 30),
        ),
      ],
    );

    await _pump(tester, const RefractionCard(child: _parts), light);
    expect(_box(tester).color, light.colors.card);
    expect(_box(tester).borderRadius, BorderRadius.circular(light.radiusLg));
    expect(
      _room(tester, RefractionCardHeader),
      EdgeInsets.all(light.spacingXl),
    );
    expect(
      _text(tester, 'Invite your team').fontSize,
      light.resolvedTypography.title.fontSize,
    );

    await _pump(tester, const RefractionCard(child: _parts), themed);
    expect(_box(tester).color, _themed);
    expect(_box(tester).border!.top.width, 3);
    expect(_room(tester, RefractionCardHeader), const EdgeInsets.all(10));
    expect(_text(tester, 'Invite your team').fontSize, 30);

    await _pump(
      tester,
      const RefractionCard(
        style: RefractionCardStyle(
          background: _own,
          padding: 5,
          titleStyle: TextStyle(fontWeight: FontWeight.w900),
        ),
        child: _parts,
      ),
      themed,
    );
    expect(_box(tester).color, _own);
    expect(_box(tester).border!.top.width, 3);
    expect(_room(tester, RefractionCardHeader), const EdgeInsets.all(5));
    expect(
      _room(tester, RefractionCardContent),
      const EdgeInsets.fromLTRB(5, 0, 5, 5),
    );
    expect(_text(tester, 'Invite your team').fontWeight, FontWeight.w900);
    expect(_text(tester, 'Invite your team').fontSize, 30);
  });

  testWidgets('parameters of a part win over every style', (tester) async {
    await _pump(
      tester,
      const RefractionCard(
        style: RefractionCardStyle(
          padding: 5,
          titleStyle: TextStyle(fontSize: 30),
        ),
        child: RefractionCardHeader(
          padding: EdgeInsets.all(7),
          child: RefractionCardTitle('Seats', style: TextStyle(fontSize: 12)),
        ),
      ),
      RefractionThemeData.light(),
    );
    expect(_room(tester, RefractionCardHeader), const EdgeInsets.all(7));
    expect(_text(tester, 'Seats').fontSize, 12);
  });

  testWidgets('a card inside a card does not take its style', (tester) async {
    await _pump(
      tester,
      const RefractionCard(
        style: RefractionCardStyle(titleStyle: TextStyle(fontSize: 40)),
        child: RefractionCard(child: RefractionCardTitle('Inner')),
      ),
      RefractionThemeData.light(),
    );
    expect(_text(tester, 'Inner').fontSize, isNot(40));
  });

  group('the footer', () {
    Widget footer(
      Widget child, {
      MainAxisAlignment align = MainAxisAlignment.start,
      TextDirection direction = TextDirection.ltr,
    }) => Directionality(
      textDirection: direction,
      child: Align(
        alignment: Alignment.topLeft,
        child: RefractionCard(
          width: 300,
          style: const RefractionCardStyle(padding: 10),
          child: RefractionCardFooter(mainAxisAlignment: align, child: child),
        ),
      ),
    );
    const boxes = [
      SizedBox(key: Key('a'), width: 120, height: 20),
      SizedBox(key: Key('b'), width: 120, height: 20),
      SizedBox(key: Key('c'), width: 120, height: 20),
    ];
    Offset at(WidgetTester tester, String key) =>
        tester.getTopLeft(find.byKey(Key(key)));

    testWidgets('lets what does not fit go on to the next line', (
      tester,
    ) async {
      await _pump(
        tester,
        footer(const Wrap(children: boxes)),
        RefractionThemeData.light(),
      );
      expect(at(tester, 'b').dy, at(tester, 'a').dy);
      expect(at(tester, 'c').dx, at(tester, 'a').dx);
      expect(at(tester, 'c').dy, at(tester, 'a').dy + 20);

      await _pump(
        tester,
        footer(Text('A long sentence about this card. ' * 4)),
        RefractionThemeData.light(),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(Text)).width, lessThan(300));
    });

    testWidgets('puts what fits where it is told', (tester) async {
      Future<double> left(MainAxisAlignment align, TextDirection dir) async {
        await _pump(
          tester,
          footer(
            Row(children: [boxes.first]),
            align: align,
            direction: dir,
          ),
          RefractionThemeData.light(),
        );
        return at(tester, 'a').dx;
      }

      const ltr = TextDirection.ltr;
      final start = await left(MainAxisAlignment.start, ltr);
      final center = await left(MainAxisAlignment.center, ltr);
      final end = await left(MainAxisAlignment.end, ltr);
      expect(start, lessThan(center));
      expect(center, lessThan(end));
      expect(await left(MainAxisAlignment.end, TextDirection.rtl), start);
    });
  });

  testWidgets('a theme without lines draws none', (tester) async {
    await _pump(
      tester,
      const RefractionCard(child: Text('x')),
      RefractionThemeData.light().copyWith(borderWidth: 0),
    );
    expect(_box(tester).border, isNull);
  });

  testWidgets('a screen reader finds the title as a heading', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const RefractionCard(child: _parts),
      RefractionThemeData.light(),
    );
    expect(
      tester.getSemantics(find.text('Invite your team')),
      matchesSemantics(label: 'Invite your team', isHeader: true),
    );
    handle.dispose();
  });
}
