import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/link_address.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: child),
      ),
    );
  }

  const items = [
    BreadcrumbItem(label: 'Home', href: '/'),
    BreadcrumbItem(label: 'Docs', href: '/docs'),
    BreadcrumbItem(label: 'Breadcrumbs'),
  ];

  group('RefractionBreadcrumbs', () {
    testWidgets('renders all segments with separators', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(const RefractionBreadcrumbs(items: items)),
      );

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Docs'), findsOneWidget);
      expect(find.text('Breadcrumbs'), findsOneWidget);
      expect(find.text('/'), findsNWidgets(2));
    });

    testWidgets('tapping a link segment emits its href', (
      WidgetTester tester,
    ) async {
      String? navigated;
      await tester.pumpWidget(
        buildApp(
          RefractionBreadcrumbs(
            items: items,
            onNavigate: (href) => navigated = href,
          ),
        ),
      );

      await tester.tap(find.text('Docs'));
      expect(navigated, '/docs');
    });

    testWidgets('the final segment is emphasized and not tappable', (
      WidgetTester tester,
    ) async {
      String? navigated;
      await tester.pumpWidget(
        buildApp(
          RefractionBreadcrumbs(
            items: items,
            onNavigate: (href) => navigated = href,
          ),
        ),
      );

      final current = tester.widget<Text>(find.text('Breadcrumbs'));
      expect(current.style!.fontWeight, FontWeight.w500);

      await tester.tap(find.text('Breadcrumbs'));
      expect(navigated, isNull);
    });
  });

  group('RefractionBreadcrumbs from a path', () {
    List<String> labels(RefractionBreadcrumbs trail) => [
      for (final item in trail.items) item.label,
    ];

    test('names each part, and links to it', () {
      const trail = RefractionBreadcrumbs(pathname: '/settings/team-members');
      expect(labels(trail), ['Home', 'Settings', 'Team Members']);
      expect(
        [for (final item in trail.items) item.href],
        ['/', '/settings', '/settings/team-members'],
      );
      expect(labels(const RefractionBreadcrumbs(pathname: '/')), ['Home']);
      expect(labels(const RefractionBreadcrumbs(pathname: '')), isEmpty);
    });

    test('takes other names, and reads an encoded part', () {
      const trail = RefractionBreadcrumbs(
        pathname: '/men%C3%BC/caf%C3%A9-cr%C3%A8me/100%/%FF/a',
        labels: {
          'menü': 'Speisekarte',
          '/men%C3%BC/caf%C3%A9-cr%C3%A8me': 'Kaffee',
        },
      );
      expect(labels(trail), [
        'Home',
        'Speisekarte',
        'Kaffee',
        '100%',
        '%FF',
        'A',
      ]);
      expect(trail.items[1].href, '/men%C3%BC');
    });

    testWidgets('and shortens a long one', (tester) async {
      for (final (most, left) in [
        (1, ['Home', '...', 'D']),
        (3, ['Home', '...', 'C', 'D']),
        (5, ['Home', 'A', 'B', 'C', 'D']),
      ]) {
        await tester.pumpWidget(
          buildApp(
            RefractionBreadcrumbs(
              pathname: '/a/b/c/d',
              maxItems: most,
              separator: '>',
            ),
          ),
        );
        expect([
          for (final text in tester.widgetList<Text>(find.byType(Text)))
            if (text.data != '>') text.data,
        ], left);
      }
    });
  });

  testWidgets('a screen reader hears what the trail is and where it ends', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      buildApp(RefractionBreadcrumbs(items: items, onNavigate: (_) {})),
    );
    expect(find.semantics.byLabel('Breadcrumb'), findsOne);
    expect(
      tester.getSemantics(find.text('Breadcrumbs')),
      isSemantics(label: 'Breadcrumbs', isSelected: true, isLink: false),
    );
    semantics.dispose();
  });

  testWidgets('without onNavigate it can only be read', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      buildApp(const RefractionBreadcrumbs(items: items)),
    );
    expect(
      tester.getSemantics(find.text('Docs')),
      isSemantics(label: 'Docs', isLink: false, hasTapAction: false),
    );
    semantics.dispose();
  });

  testWidgets('6 stand beside a separator and 2 between two lines', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        const Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 180,
            child: RefractionBreadcrumbs(items: items),
          ),
        ),
      ),
    );
    final home = tester.getRect(find.text('Home'));
    final docs = tester.getRect(find.text('Docs'));
    final slash = tester.getRect(find.text('/').first);
    expect(slash.left - home.right, moreOrLessEquals(6));
    expect(docs.left - slash.right, moreOrLessEquals(6));
    // 2 above and below each, and 2 between the lines.
    expect(
      tester.getRect(find.text('Breadcrumbs')).top - docs.bottom,
      moreOrLessEquals(6),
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

  const trail = [
    BreadcrumbItem(label: 'Home', href: '/'),
    BreadcrumbItem(label: 'Archive'),
    BreadcrumbItem(label: 'Reports'),
  ];

  expectReadableInEveryTheme(
    'a trail',
    () => const RefractionBreadcrumbs(
      items: trail,
      // The glyph is lighter than text on purpose.
      separator: '',
    ),
  );

  testWidgets('its style goes before the theme, and the theme before tokens', (
    tester,
  ) async {
    const red = Color(0xFFB00020);
    const blue = Color(0xFF0040C0);
    await tester.pumpWidget(styled(const RefractionBreadcrumbs(items: trail)));
    expect(
      styleOf(tester, 'Home').color,
      RefractionColors.minimalLight.mutedForeground,
    );

    const themed = RefractionBreadcrumbsStyle(
      foreground: red,
      currentForeground: red,
    );
    await tester.pumpWidget(
      styled(const RefractionBreadcrumbs(items: trail), themed),
    );
    await tester.pumpAndSettle();
    expect(styleOf(tester, 'Home').color, red);

    await tester.pumpWidget(
      styled(
        const RefractionBreadcrumbs(
          items: trail,
          style: RefractionBreadcrumbsStyle(foreground: blue),
        ),
        themed,
      ),
    );
    await tester.pumpAndSettle();
    expect(styleOf(tester, 'Home').color, blue);
    expect(styleOf(tester, 'Reports').color, red);
  });

  testWidgets('a link is reached and followed by the keyboard', (tester) async {
    final semantics = tester.ensureSemantics();
    String? navigated;
    await tester.pumpWidget(
      styled(
        RefractionBreadcrumbs(
          items: trail,
          onNavigate: (href) => navigated = href,
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Home')),
      isSemantics(label: 'Home', isLink: true, hasTapAction: true),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(
      styleOf(tester, 'Home').color,
      RefractionColors.minimalLight.foreground,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(navigated, '/');
    semantics.dispose();
  });

  testWidgets('the ring has the corners of the theme, and a style the time', (
    tester,
  ) async {
    await tester.pumpWidget(
      styled(
        RefractionBreadcrumbs(
          items: trail,
          onNavigate: (_) {},
          style: const RefractionBreadcrumbsStyle(
            duration: Duration(seconds: 1),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    const colors = RefractionColors.minimalLight;
    expect(
      styleOf(tester, 'Home').color,
      isNot(anyOf(colors.mutedForeground, colors.foreground)),
    );
    await tester.pumpAndSettle();
    expect(styleOf(tester, 'Home').color, colors.foreground);
    final ring = tester.widget<DecoratedBox>(
      find
          .ancestor(of: find.text('Home'), matching: find.byType(DecoratedBox))
          .first,
    );
    expect(
      (ring.decoration as BoxDecoration).borderRadius,
      BorderRadius.circular(RefractionThemeData.minimalLight().radiusSm),
    );
  });

  testWidgets('a long trail wraps, and a long name ends in an ellipsis', (
    tester,
  ) async {
    await tester.pumpWidget(
      styled(
        const SizedBox(
          width: 160,
          child: RefractionBreadcrumbs(
            items: [
              BreadcrumbItem(label: 'Home', href: '/'),
              BreadcrumbItem(label: 'Documentation', href: '/docs'),
              BreadcrumbItem(label: 'How to write a very long page title'),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final last = find.text('How to write a very long page title');
    expect(
      tester.getTopLeft(last).dy,
      greaterThan(tester.getTopLeft(find.text('Home')).dy),
    );
    expect(tester.getTopRight(last).dx, lessThanOrEqualTo(160));
    // The separator is on the line of the step after it.
    expect(tester.getCenter(find.text('/').last).dy, tester.getCenter(last).dy);
  });

  testWidgets('a trail is a list of links to their addresses', (tester) async {
    debugLinkBrowser = _Browser();
    addTearDown(() => debugLinkBrowser = null);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      buildApp(
        const RefractionBreadcrumbs(
          items: [
            BreadcrumbItem(label: 'Home', href: '#home'),
            BreadcrumbItem(label: 'Docs'),
          ],
        ),
      ),
    );
    SemanticsNode nodeOf(SemanticsRole role) => find.semantics
        .byPredicate((node) => node.role == role)
        .evaluate()
        .first;
    expect(nodeOf(SemanticsRole.list).childrenCount, 2);
    expect(nodeOf(SemanticsRole.listItem).childrenCount, 1);
    final home = tester.getSemantics(find.text('Home')).getSemanticsData();
    expect(home.flagsCollection.isLink, isTrue);
    expect(home.linkUrl, Uri.parse('#home'));
    await tester.tap(find.text('Home'));
    expect((debugLinkBrowser! as _Browser).followed, ['#home']);
    semantics.dispose();
  });

  testWidgets('the ring stands off the name and its room', (tester) async {
    await tester.pumpWidget(
      buildApp(RefractionBreadcrumbs(items: items, onNavigate: (_) {})),
    );
    final ringed = find
        .ancestor(of: find.text('Home'), matching: find.byType(DecoratedBox))
        .first;
    expect(
      tester.getSize(ringed).height,
      tester.getSize(find.text('Home')).height + 4,
    );
  });
}

class _Browser implements LinkBrowser {
  final followed = <String>[];

  @override
  void follow(Uri address, {required bool newTab}) => followed.add('$address');

  @override
  void holdClicks() {}

  @override
  void pressedByKey() {}
}
