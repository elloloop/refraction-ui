import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  testWidgets('its words are as large as those around it', (tester) async {
    late TextStyle text;
    await tester.pumpWidget(
      themed(
        DefaultTextStyle(
          style: const TextStyle(fontSize: 19),
          child: RefractionPageShell(
            children: [
              RefractionPageShellSection(
                child: Builder(
                  builder: (context) {
                    text = DefaultTextStyle.of(context).style;
                    return const Text('Page');
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    expect(text.fontSize, 19);
  });

  void window(WidgetTester tester, double width) {
    tester.view
      ..physicalSize = Size(width, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  const inside = ValueKey('inside');
  const filled = SizedBox(key: inside, width: double.infinity, height: 20);

  Widget page({
    List<Widget> children = const [RefractionPageShellSection(child: filled)],
    bool navTransparent = false,
    bool navSticky = true,
    double navHeight = 64,
    double maxWidth = 1280,
    int footerColumns = 4,
    int? columns,
    RefractionPageShellStyle? style,
    RefractionThemeData? theme,
  }) => themed(
    theme: theme,
    RefractionPageShell(
      nav: const RefractionPageShellNav(child: Text('Acme')),
      navTransparent: navTransparent,
      navSticky: navSticky,
      navHeight: navHeight,
      maxWidth: maxWidth,
      footerColumns: footerColumns,
      style: style,
      footer: RefractionPageShellFooter(
        columns: columns,
        children: const [Text('One'), Text('Two'), Text('Three'), Text('Four')],
      ),
      children: children,
    ),
  );

  final nav = find.byType(RefractionPageShellNav);
  final colors = RefractionThemeData.minimalLight().colors;

  /// The fill and the border of the box closest around [text].
  BoxDecoration box(WidgetTester tester, Finder of) =>
      tester
              .widgetList<DecoratedBox>(
                find.ancestor(of: of, matching: find.byType(DecoratedBox)),
              )
              .first
              .decoration
          as BoxDecoration;

  testWidgets('every section has the same room, which grows with the page', (
    tester,
  ) async {
    for (final (width, gutter) in [
      (400.0, 16.0),
      (700.0, 24.0),
      (1100.0, 32.0),
    ]) {
      window(tester, width);
      await tester.pumpWidget(page());
      expect(
        tester.getRect(find.byKey(inside)),
        Rect.fromLTWH(gutter, 64 + 48, width - 2 * gutter, 20),
        reason: '$width',
      );
    }
  });

  testWidgets('a section is as wide as the page allows, or as it says', (
    tester,
  ) async {
    window(tester, 1600);
    double width() => tester.getSize(find.byKey(inside)).width;
    await tester.pumpWidget(page());
    expect(width(), 1280 - 64);
    expect(tester.getCenter(find.byKey(inside)).dx, 800);
    await tester.pumpWidget(page(maxWidth: 1000));
    expect(width(), 1000 - 64);
    await tester.pumpWidget(
      page(
        children: const [
          RefractionPageShellSection(maxWidth: 600, child: filled),
        ],
      ),
    );
    expect(width(), 600 - 64);
    await tester.pumpWidget(
      page(
        children: const [
          RefractionPageShellSection(
            fullWidth: true,
            padding: false,
            child: filled,
          ),
        ],
      ),
    );
    expect(width(), 1600);
  });

  testWidgets('a section can have a fill, and its text stays readable', (
    tester,
  ) async {
    window(tester, 1000);
    Future<(Color?, Color?)> look(
      RefractionPageSectionBackground background, [
      RefractionPageShellStyle? style,
    ]) async {
      await tester.pumpWidget(
        page(
          style: style,
          children: [
            RefractionPageShellSection(
              background: background,
              child: const Text('Words'),
            ),
          ],
        ),
      );
      final words = find.text('Words');
      final fill = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(RefractionPageShellSection),
              matching: find.byType(Container),
            ),
          )
          .single
          .color;
      return (fill, DefaultTextStyle.of(tester.element(words)).style.color);
    }

    expect(await look(RefractionPageSectionBackground.normal), (
      null,
      colors.foreground,
    ));
    expect(await look(RefractionPageSectionBackground.none), (
      null,
      colors.foreground,
    ));
    expect(await look(RefractionPageSectionBackground.muted), (
      colors.muted,
      colors.foreground,
    ));
    expect(await look(RefractionPageSectionBackground.primary), (
      colors.primary,
      colors.primaryForeground,
    ));
    const own = RefractionPageShellStyle(
      sectionMutedBackground: Color(0xFF111111),
      sectionPrimaryBackground: Color(0xFF222222),
      sectionPrimaryForeground: Color(0xFF333333),
    );
    expect(
      (await look(RefractionPageSectionBackground.muted, own)).$1,
      const Color(0xFF111111),
    );
    expect(await look(RefractionPageSectionBackground.primary, own), (
      const Color(0xFF222222),
      const Color(0xFF333333),
    ));
  });

  testWidgets('the bar has a line, stays on top, and can do without both', (
    tester,
  ) async {
    window(tester, 1000);
    const long = [RefractionPageShellSection(child: SizedBox(height: 2000))];
    Future<double> topAfterScrolling() async {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pump();
      return nav.evaluate().isEmpty ? -1000 : tester.getTopLeft(nav).dy;
    }

    await tester.pumpWidget(page(children: long));
    expect(tester.getSize(nav).height, 64);
    expect(
      box(tester, find.text('Acme')).border,
      Border(bottom: BorderSide(color: colors.border)),
    );
    expect(await topAfterScrolling(), 0);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      page(
        children: long,
        navSticky: false,
        navTransparent: true,
        navHeight: 80,
      ),
    );
    expect(tester.getSize(nav).height, 80);
    expect(box(tester, find.text('Acme')).border, const Border());
    expect(await topAfterScrolling(), lessThan(0));
  });

  testWidgets('the footer has four columns, and two on a narrow page', (
    tester,
  ) async {
    Offset at(String text) => tester.getTopLeft(find.text(text));
    window(tester, 1000);
    await tester.pumpWidget(page());
    expect(at('Four').dy, at('One').dy);
    expect(at('Two').dx - at('One').dx, (1000 - 2 * 24 + 32) / 4);

    await tester.pumpWidget(page(footerColumns: 3));
    expect(at('Three').dy, at('One').dy);
    expect(at('Four').dy, greaterThan(at('One').dy));

    await tester.pumpWidget(page(columns: 2));
    expect(at('Three').dx, at('One').dx);

    window(tester, 700);
    await tester.pumpWidget(page());
    expect(at('Two').dy, at('One').dy);
    expect(at('Three').dx, at('One').dx);

    await tester.pumpWidget(
      page(style: const RefractionPageShellStyle(footerGap: 10)),
    );
    expect(at('Two').dx - at('One').dx, (700 - 2 * 24 + 10) / 2);
  });

  testWidgets('a screen reader is told of the bar', (tester) async {
    final handle = tester.ensureSemantics();
    window(tester, 1000);
    await tester.pumpWidget(page());
    expect(find.semantics.byLabel('Main navigation'), findsOne);
    handle.dispose();
  });

  test('a style is filled up from another one', () {
    const other = RefractionPageShellStyle(
      navBackground: Color(0xFF000001),
      navBorderColor: Color(0xFF000002),
      sectionPaddingY: 1,
      footerBackground: Color(0xFF000003),
      footerBorderColor: Color(0xFF000004),
      borderWidth: 2,
      gutter: 3,
      gutterSm: 4,
      gutterLg: 5,
    );
    final merged = const RefractionPageShellStyle(gutter: 9).merge(other);
    expect(merged.gutter, 9);
    expect(merged.navBackground, other.navBackground);
    expect(merged.navBorderColor, other.navBorderColor);
    expect(merged.sectionPaddingY, 1);
    expect(merged.footerBackground, other.footerBackground);
    expect(merged.footerBorderColor, other.footerBorderColor);
    expect(merged.borderWidth, 2);
    expect(merged.gutterSm, 4);
    expect(merged.gutterLg, 5);
  });

  expectReadableInEveryTheme(
    'a page of sections',
    () => const SizedBox(
      height: 900,
      child: RefractionPageShell(
        nav: RefractionPageShellNav(child: Text('Acme')),
        footer: RefractionPageShellFooter(
          children: [Text('Product'), Text('Company')],
        ),
        children: [
          RefractionPageShellSection(child: Text('Normal')),
          RefractionPageShellSection(
            background: RefractionPageSectionBackground.muted,
            child: Text('Muted'),
          ),
          RefractionPageShellSection(
            background: RefractionPageSectionBackground.primary,
            child: Text('Primary'),
          ),
        ],
      ),
    ),
    size: const Size(900, 900),
  );

  testWidgets('long words in large text fit a small phone', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 800)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      page(
        children: const [
          RefractionPageShellSection(
            child: Text(
              'Antidisestablishmentarianism and other very long words',
            ),
          ),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
