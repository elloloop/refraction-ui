import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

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

  const footerColumns = [
    FooterColumn(
      title: 'Product',
      links: [
        FooterLink(label: 'Pricing', href: '/pricing'),
        FooterLink(label: 'Docs', href: '/docs'),
      ],
    ),
  ];

  group('RefractionFooter', () {
    testWidgets('renders columns, copyright, and social links', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionFooter(
            copyright: '© 2026 Acme',
            columns: footerColumns,
            socialLinks: [
              SocialLink(label: 'Twitter', href: 'https://x.com/acme'),
            ],
          ),
        ),
      );

      expect(find.text('Product'), findsOneWidget);
      expect(find.text('Pricing'), findsOneWidget);
      expect(find.text('Docs'), findsOneWidget);
      expect(find.text('© 2026 Acme'), findsOneWidget);
      expect(find.text('Twitter'), findsOneWidget);
    });

    testWidgets('emits hrefs for column and social links', (
      WidgetTester tester,
    ) async {
      final navigated = <String>[];
      await tester.pumpWidget(
        buildApp(
          RefractionFooter(
            copyright: '© 2026 Acme',
            columns: footerColumns,
            socialLinks: const [
              SocialLink(label: 'Twitter', href: 'https://x.com/acme'),
            ],
            onNavigate: navigated.add,
          ),
        ),
      );

      await tester.tap(find.text('Pricing'));
      expect(navigated, ['/pricing']);

      await tester.tap(find.text('Twitter'));
      expect(navigated, ['/pricing', 'https://x.com/acme']);
    });

    Color colorOf(WidgetTester tester, String label) =>
        DefaultTextStyle.of(tester.element(find.text(label))).style.color!;

    testWidgets('the name of an icon link stands by the icon', (tester) async {
      await tester.pumpWidget(
        buildApp(
          Center(
            child: RefractionFooter(
              socialLinks: const [
                SocialLink(
                  label: 'Mail',
                  href: 'mailto:a@example.com',
                  icon: SizedBox.square(key: Key('icon'), dimension: 20),
                ),
              ],
              onNavigate: (_) {},
            ),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byKey(const Key('icon'))));
      await tester.pumpAndSettle(const Duration(milliseconds: 400));

      final fill = RefractionThemeData.light().colors.primary;
      final bubble = find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color == fill,
      );
      expect(
        tester.getTopLeft(find.byKey(const Key('icon'))).dy -
            tester.getBottomLeft(bubble).dy,
        moreOrLessEquals(6, epsilon: 0.5),
      );
    });

    testWidgets('a link lights up under the pointer', (tester) async {
      final colors = RefractionThemeData.light().colors;
      await tester.pumpWidget(
        buildApp(RefractionFooter(columns: footerColumns, onNavigate: (_) {})),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('Docs')));
      await tester.pumpAndSettle();
      expect(colorOf(tester, 'Docs'), colors.foreground);
      expect(colorOf(tester, 'Pricing'), colors.mutedForeground);
    });

    testWidgets('Tab reaches a link and Enter follows it', (tester) async {
      final navigated = <String>[];
      await tester.pumpWidget(
        buildApp(
          RefractionFooter(columns: footerColumns, onNavigate: navigated.add),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(navigated, ['/docs']);
    });

    testWidgets('a screen reader hears headings, and links by name when they '
        'are icons', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        buildApp(
          RefractionFooter(
            columns: footerColumns,
            socialLinks: const [
              SocialLink(label: 'Mail', href: '/mail', icon: Icon(Icons.mail)),
            ],
            onNavigate: (_) {},
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Product')),
        isSemantics(label: 'Product', isHeader: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Mail')),
        isSemantics(label: 'Mail', isLink: true, hasTapAction: true),
      );
      handle.dispose();
    });

    testWidgets('two columns stand side by side on a phone, and it can be '
        'measured', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 700)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        buildApp(
          const SingleChildScrollView(
            // As a page does that keeps the footer at its bottom.
            child: IntrinsicHeight(
              child: RefractionFooter(
                copyright: '© 2026 Acme, all rights reserved in every place',
                columns: [
                  ...footerColumns,
                  FooterColumn(
                    title: 'Company',
                    links: [FooterLink(label: 'About', href: '/about')],
                  ),
                ],
                socialLinks: [
                  SocialLink(label: 'Mail', href: '/', icon: Icon(Icons.mail)),
                ],
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(find.text('Product')).dy,
        tester.getTopLeft(find.text('Company')).dy,
      );
    });

    testWidgets('stands as on the web: two columns on a phone, more as there '
        'is room, and the last row below a line', (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> pump(double width) async {
        tester.view.physicalSize = Size(width, 900);
        await tester.pumpWidget(
          buildApp(
            Align(
              alignment: Alignment.topCenter,
              child: RefractionFooter(
                year: 2031,
                columns: [
                  for (final title in ['A', 'B', 'C'])
                    FooterColumn(
                      title: title,
                      links: footerColumns.first.links,
                    ),
                ],
                onNavigate: (_) {},
              ),
            ),
          ),
        );
      }

      Offset at(String text) => tester.getTopLeft(find.text(text));

      await pump(320);
      expect(at('A'), const Offset(16, 33));
      // (320 - 2 * 16 - 32) / 2 = 128 for each of the two.
      expect(at('B'), const Offset(16 + 128 + 32, 33));
      expect(at('C').dx, 16);

      await pump(1312);
      expect(at('B').dy, at('C').dy);
      // Six fit into 1248 with 32 between them; three stay at the start.
      final share = (1248 - 5 * 32) / 6;
      expect(at('A').dx, closeTo(32, .01));
      expect(at('B').dx, closeTo(32 + share + 32, .01));
      expect(at('C').dx, closeTo(32 + 2 * (share + 32), .01));

      final links = find.text('Pricing');
      final title = tester.getRect(find.text('A'));
      final first = tester.getRect(links.first);
      final second = tester.getRect(find.text('Docs').first);
      expect(first.top - title.bottom, 12);
      expect(second.top - first.bottom, 10);
      final copyright = tester.getRect(
        find.text('© 2031 All rights reserved.'),
      );
      expect(copyright.top - second.bottom, 32 + 1 + 24);
      expect(
        tester.getRect(find.byType(RefractionFooter)).bottom - copyright.bottom,
        32,
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('under a finger the links of a column are 24 apart', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(const RefractionFooter(columns: footerColumns)),
      );
      expect(
        tester.getRect(find.text('Docs')).top -
            tester.getRect(find.text('Pricing')).bottom,
        24,
      );
      expect(
        tester.getRect(find.text('Pricing')).top -
            tester.getRect(find.text('Product')).bottom,
        12,
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('without columns the last row keeps the same room above and '
        'below', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const Align(
            alignment: Alignment.topCenter,
            child: RefractionFooter(year: 2031),
          ),
        ),
      );
      expect(tester.getSize(find.byType(RefractionFooter)).height, 86);
    });

    testWidgets(
      'a screen reader gets the footer, its lists and the addresses',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          buildApp(
            RefractionFooter(columns: footerColumns, onNavigate: (_) {}),
          ),
        );
        final footer = tester.getSemantics(find.bySemanticsLabel('Footer'));
        expect(footer.role, SemanticsRole.contentInfo);
        expect(
          tester
              .getSemantics(find.text('Product'))
              .getSemanticsData()
              .headingLevel,
          3,
        );
        final link = tester.getSemantics(find.text('Docs'));
        expect(link.getSemanticsData().linkUrl, Uri.parse('/docs'));
        expect(link.parent!.role, SemanticsRole.listItem);
        expect(link.parent!.parent!.role, SemanticsRole.list);
        handle.dispose();
      },
    );

    testWidgets('in the footer of a page shell it is no second landmark', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        buildApp(
          const SizedBox(
            child: RefractionPageShell(
              footer: RefractionPageShellFooter(
                children: [RefractionFooter(columns: footerColumns)],
              ),
              children: [],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel('Footer'), findsNothing);
      handle.dispose();
    });

    testWidgets('a style sets the time a change of color takes', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          RefractionFooter(
            columns: footerColumns,
            onNavigate: (_) {},
            style: const RefractionFooterStyle(
              duration: Duration(milliseconds: 40),
            ),
          ),
        ),
      );
      final link = tester.widget<AnimatedDefaultTextStyle>(
        find
            .ancestor(
              of: find.text('Docs'),
              matching: find.byType(AnimatedDefaultTextStyle),
            )
            .first,
      );
      expect(link.duration, const Duration(milliseconds: 40));
    });

    testWidgets('its own style wins over the theme, and the theme over the '
        'tokens', (tester) async {
      final light = RefractionThemeData.light();
      Future<(Color, double?)> look(
        List<RefractionComponentStyle<dynamic>> themed, [
        RefractionFooterStyle? own,
      ]) async {
        await tester.pumpWidget(
          MaterialApp(
            home: RefractionTheme(
              data: light.copyWith(componentStyles: themed),
              child: Scaffold(
                body: RefractionFooter(
                  style: own,
                  columns: footerColumns,
                  socialLinks: const [
                    SocialLink(
                      label: 'Mail',
                      href: '/',
                      icon: Icon(Icons.mail),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return (
          colorOf(tester, 'Docs'),
          IconTheme.of(tester.element(find.byIcon(Icons.mail))).size,
        );
      }

      expect(await look(const []), (light.colors.mutedForeground, 20.0));
      const themed = <RefractionComponentStyle<dynamic>>[
        RefractionFooterStyle(foreground: Color(0xFF112233), iconSize: 24),
      ];
      expect(await look(themed), (const Color(0xFF112233), 24.0));
      expect(
        await look(
          themed,
          const RefractionFooterStyle(foreground: Color(0xFF445566)),
        ),
        (const Color(0xFF445566), 24.0),
      );
    });

    expectReadableInEveryTheme(
      'a footer',
      () => RefractionFooter(
        copyright: '© 2026 Acme',
        columns: footerColumns,
        socialLinks: const [SocialLink(label: 'Forum', href: '/forum')],
        onNavigate: (_) {},
      ),
    );
  });
}
