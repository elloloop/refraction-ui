import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

const _own = Color(0xFF0B7A4B);
const _themed = Color(0xFF7A0B4B);

Future<void> _pump(
  WidgetTester tester,
  Widget child,
  RefractionThemeData data,
) => tester.pumpWidget(
  MaterialApp(
    home: MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: RefractionTheme(
        data: data,
        child: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 320, child: child),
          ),
        ),
      ),
    ),
  ),
);

BoxDecoration _box(WidgetTester tester) =>
    tester
            .widget<AnimatedContainer>(
              find
                  .descendant(
                    of: find.byType(RefractionBrandNetworkCell),
                    matching: find.byType(AnimatedContainer),
                  )
                  .first,
            )
            .decoration!
        as BoxDecoration;

TextStyle _text(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!;

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('RefractionBrandNetworkCell renders glyph, domain, and body', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionBrandNetworkCell(
          glyph: 'G',
          domain: 'example.com',
          body: 'CELL_BODY',
        ),
      ),
    );

    expect(find.text('G'), findsOneWidget);
    expect(find.text('example.com'), findsOneWidget);
    expect(find.text('CELL_BODY'), findsOneWidget);
    expect(find.text('You are here'), findsNothing);
  });

  testWidgets('RefractionBrandNetworkCell renders badge when current', (
    WidgetTester tester,
  ) async {
    bool tapped = false;

    await tester.pumpWidget(
      buildTestApp(
        RefractionBrandNetworkCell(
          glyph: 'G',
          domain: 'example.com',
          body: 'CELL_BODY',
          current: true,
          linkLabel: 'VISIT_LINK',
          onTap: () {
            tapped = true;
          },
        ),
      ),
    );

    expect(find.text('You are here'), findsOneWidget);
    expect(find.text('VISIT_LINK'), findsOneWidget);

    await tester.tap(find.text('VISIT_LINK'));
    await tester.pump();
    expect(tapped, isTrue);
  });

  expectReadableInEveryTheme(
    'a brand cell',
    () => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          RefractionBrandNetworkCell(
            glyph: 'S',
            domain: 'studio.example',
            body: 'Where your team draws.',
            current: true,
            onTap: () {},
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 220,
            child: RefractionBrandNetworkCell(
              glyph: 'LIB',
              domain: 'a-very-long-name.workspace.example',
              body: 'Every finished picture, ready to use again.',
              current: true,
              onTap: () {},
            ),
          ),
        ],
      ),
    ),
  );

  testWidgets('own style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    RefractionBrandNetworkCell cell([RefractionBrandNetworkCellStyle? style]) =>
        RefractionBrandNetworkCell(
          glyph: 'S',
          domain: 'studio.example',
          body: 'Body',
          style: style,
        );
    final light = RefractionThemeData.light();
    final themed = light.copyWith(
      componentStyles: const [
        RefractionBrandNetworkCellStyle(
          background: _themed,
          borderWidth: 3,
          domainStyle: TextStyle(fontSize: 30),
        ),
      ],
    );

    await _pump(tester, cell(), light);
    expect(_box(tester).color, light.colors.card);
    expect(_box(tester).borderRadius, BorderRadius.circular(light.radiusLg));

    await _pump(tester, cell(), themed);
    expect(_box(tester).color, _themed);
    expect(_text(tester, 'studio.example').fontSize, 30);

    await _pump(
      tester,
      cell(
        const RefractionBrandNetworkCellStyle(
          background: _own,
          domainStyle: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      themed,
    );
    expect(_box(tester).color, _own);
    expect(_box(tester).border!.top.width, 3);
    expect(_text(tester, 'studio.example').fontWeight, FontWeight.w900);
    expect(_text(tester, 'studio.example').fontSize, 30);
  });

  testWidgets("a cell's own colors win over every style", (tester) async {
    await _pump(
      tester,
      const RefractionBrandNetworkCell(
        glyph: 'S',
        glyphBg: _own,
        glyphColor: _themed,
        domain: 'studio.example',
        body: 'Body',
        style: RefractionBrandNetworkCellStyle(
          glyphBackground: _themed,
          glyphForeground: _own,
        ),
      ),
      RefractionThemeData.light(),
    );
    final glyph = tester.widget<Container>(
      find.ancestor(of: find.text('S'), matching: find.byType(Container)).first,
    );
    expect((glyph.decoration! as BoxDecoration).color, _own);
    expect(_text(tester, 'S').color, _themed);
  });

  testWidgets('the keyboard reaches it, rings it and opens it', (tester) async {
    var opened = 0;
    await _pump(
      tester,
      RefractionBrandNetworkCell(
        glyph: 'S',
        domain: 'studio.example',
        body: 'Body',
        onTap: () => opened++,
      ),
      RefractionThemeData.light(),
    );
    AnimatedContainer cell() =>
        tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
    expect(cell().foregroundDecoration, isNull);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(cell().foregroundDecoration, isNotNull);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(opened, 1);
  });

  testWidgets('the outline of the current cell moves nothing', (tester) async {
    Future<Offset> domain({required bool current}) async {
      await _pump(
        tester,
        RefractionBrandNetworkCell(
          glyph: 'S',
          domain: 'studio.example',
          body: 'Body',
          current: current,
        ),
        RefractionThemeData.light(),
      );
      return tester.getTopLeft(find.text('studio.example'));
    }

    final resting = await domain(current: false);
    expect(await domain(current: true), resting);
    final line = _box(tester).border!.top;
    expect(line.color, RefractionThemeData.light().colors.primary);
    expect(line.width, 2);
    expect(line.strokeOutset, 1);
  });

  testWidgets('a screen reader hears the domain once', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      const RefractionBrandNetworkCell(
        glyph: 'S',
        domain: 'studio.example',
        body: 'Body',
      ),
      RefractionThemeData.light(),
    );
    expect(find.bySemanticsLabel(RegExp('studio')), findsOneWidget);
    expect(tester.getSemantics(find.text('Body')).label, 'Body');
    semantics.dispose();
  });

  testWidgets('the pointer changes the fill in the time the style says', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        RefractionBrandNetworkCell(
          glyph: 'S',
          domain: 'studio.example',
          body: 'Body',
          onTap: () {},
          style: const RefractionBrandNetworkCellStyle(
            hoverBackground: _own,
            duration: Duration(milliseconds: 20),
          ),
        ),
        width: 320,
      ),
    );
    await hover(tester, find.text('Body'));
    await tester.pump();
    expect(_box(tester).color, _own);
    expect(
      tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).duration,
      const Duration(milliseconds: 20),
    );
  });

  testWidgets('a cell that loses its link while hovered is left as it was', (
    tester,
  ) async {
    RefractionBrandNetworkCell cell(VoidCallback? onTap) =>
        RefractionBrandNetworkCell(
          glyph: 'S',
          domain: 'studio.example',
          body: 'Body',
          onTap: onTap,
          style: const RefractionBrandNetworkCellStyle(hoverBackground: _own),
        );
    await tester.pumpWidget(themed(cell(() {}), width: 320));
    await hover(tester, find.text('Body'));
    expect(_box(tester).color, _own);
    await tester.pumpWidget(themed(cell(null), width: 320));
    await tester.pump();
    expect(_box(tester).color, isNot(_own));
  });

  testWidgets('is a group named after the product, with one link', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const RefractionBrandNetworkCell(
        glyph: 'N',
        domain: 'notes.example',
        body: 'Notes',
        href: 'https://notes.example',
      ),
      RefractionThemeData.light(),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Visit → notes.example')),
      isSemantics(label: 'Visit → notes.example'),
    );
    expect(
      tester.widget<Text>(find.text('notes.example')).style?.letterSpacing,
      0,
    );
    handle.dispose();
  });

  testWidgets('the keyboard reaches the cell and opens the product', (
    tester,
  ) async {
    var opened = 0;
    await _pump(
      tester,
      RefractionBrandNetworkCell(
        glyph: 'N',
        domain: 'notes.example',
        body: 'Notes',
        onTap: () => opened++,
      ),
      RefractionThemeData.light(),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(opened, 1);
  });
}
