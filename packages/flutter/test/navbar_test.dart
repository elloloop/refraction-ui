import 'package:flutter/material.dart';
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

  const links = [
    NavLink(label: 'Home', href: '/'),
    NavLink(label: 'Pricing', href: '/pricing'),
    NavLink(label: 'Docs', href: '/docs'),
  ];

  group('RefractionNavbar', () {
    testWidgets('renders logo, links, and actions on a wide viewport', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionNavbar(
            logo: Text('Acme'),
            links: links,
            currentPath: '/pricing',
            actions: Text('Sign in'),
          ),
        ),
      );

      expect(find.text('Acme'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Pricing'), findsOneWidget);
      expect(find.text('Docs'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);

      final active = tester.widget<Text>(find.text('Pricing'));
      expect(active.style!.fontWeight, FontWeight.w600);
    });

    testWidgets('tapping a link emits its href', (WidgetTester tester) async {
      String? navigated;
      await tester.pumpWidget(
        buildApp(
          RefractionNavbar(
            links: links,
            onNavigate: (href) => navigated = href,
          ),
        ),
      );

      await tester.tap(find.text('Docs'));
      expect(navigated, '/docs');
    });

    testWidgets('mobile layout collapses the links but keeps logo/actions', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionNavbar(
            logo: Text('Acme'),
            links: links,
            actions: Text('Sign in'),
            forceMobileLayout: true,
          ),
        ),
      );

      expect(find.text('Acme'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Pricing'), findsNothing);
    });

    testWidgets('reserves the fixed h-14 height', (WidgetTester tester) async {
      await tester.pumpWidget(buildApp(const RefractionNavbar()));

      expect(tester.getSize(find.byType(RefractionNavbar)).height, 56.0);
    });
  });

  testWidgets('a link is one for a screen reader, with its icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        RefractionNavbar(
          links: const [
            NavLink(label: 'Home', href: '/', icon: Icons.home),
            NavLink(label: 'Docs', href: '/docs'),
          ],
          currentPath: '/',
          onNavigate: (_) {},
        ),
      ),
    );
    expect(find.byIcon(Icons.home), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Home')),
      isSemantics(label: 'Home', isLink: true, isSelected: true),
    );
  });

  testWidgets('a page below a link marks the link', (tester) async {
    await tester.pumpWidget(
      buildApp(
        const RefractionNavbar(links: links, currentPath: '/docs/install'),
      ),
    );
    expect(
      tester.getSemantics(find.text('Docs')),
      isSemantics(label: 'Docs', isSelected: true),
    );
    expect(
      tester.getSemantics(find.text('Home')),
      isSemantics(label: 'Home', isSelected: false),
    );
  });

  group('the menu of a narrow bar', () {
    final button = find.byType(RefractionIconButton);

    Future<List<String>> pumpNarrow(WidgetTester tester) async {
      final chosen = <String>[];
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(
              appBar: RefractionNavbar(
                logo: const Text('Acme'),
                links: links,
                currentPath: '/pricing',
                onNavigate: chosen.add,
              ),
              body: Center(
                child: TextButton(
                  onPressed: () => chosen.add('page'),
                  child: const Text('Page'),
                ),
              ),
            ),
          ),
        ),
      );
      return chosen;
    }

    testWidgets('opens under the bar and leads where a link leads', (
      tester,
    ) async {
      final chosen = await pumpNarrow(tester);
      expect(find.text('Pricing'), findsNothing);
      expect(tester.getSize(button), const Size(44, 44));
      expect(
        tester.getSemantics(button),
        isSemantics(
          label: 'Menu',
          isButton: true,
          hasExpandedState: true,
          isExpanded: false,
        ),
      );

      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(tester.getSemantics(button), isSemantics(isExpanded: true));
      for (final link in links) {
        final entry = tester.getRect(
          find.ancestor(
            of: find.text(link.label),
            matching: find.byType(AnimatedContainer),
          ),
        );
        expect(entry.height, greaterThanOrEqualTo(44));
        expect(entry.top, greaterThanOrEqualTo(56));
        expect(entry.width, greaterThan(350));
      }
      expect(
        tester.getSemantics(find.text('Pricing')),
        isSemantics(label: 'Pricing', isLink: true, isSelected: true),
      );

      await tester.tap(find.text('Docs'));
      await tester.pumpAndSettle();
      expect(chosen, ['/docs']);
      expect(find.text('Docs'), findsNothing);
    });

    testWidgets('closes on a press beside it', (tester) async {
      await pumpNarrow(tester);
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Page'));
      await tester.pumpAndSettle();
      expect(find.text('Docs'), findsNothing);
    });

    testWidgets('the keyboard goes through it and Escape leads back', (
      tester,
    ) async {
      final chosen = await pumpNarrow(tester);
      Future<void> press(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }

      bool onButton() => Focus.of(
        tester.element(
          find.descendant(of: button, matching: find.byType(Icon)),
        ),
      ).hasPrimaryFocus;

      await press(LogicalKeyboardKey.tab);
      expect(onButton(), isTrue);
      await press(LogicalKeyboardKey.enter);
      expect(find.text('Home'), findsOneWidget);
      await press(LogicalKeyboardKey.tab);
      await press(LogicalKeyboardKey.tab);
      expect(onButton(), isFalse);
      await press(LogicalKeyboardKey.escape);
      expect(find.text('Home'), findsNothing);
      expect(onButton(), isTrue);

      await press(LogicalKeyboardKey.enter);
      await press(LogicalKeyboardKey.tab);
      await press(LogicalKeyboardKey.enter);
      expect(chosen, ['/']);
      expect(find.text('Home'), findsNothing);
      expect(onButton(), isTrue);
    });

    testWidgets('goes when the window has room for the links', (tester) async {
      await pumpNarrow(tester);
      await tester.tap(button);
      await tester.pumpAndSettle();
      tester.view.physicalSize = const Size(1000, 800);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(button, findsNothing);
      expect(find.text('Docs'), findsOneWidget);
    });

    testWidgets('is left out without links, and on demand', (tester) async {
      for (final bar in const [
        RefractionNavbar(forceMobileLayout: true),
        RefractionNavbar(links: links, forceMobileLayout: true, hideMenu: true),
      ]) {
        await tester.pumpWidget(buildApp(bar));
        expect(button, findsNothing);
      }
      await tester.pumpWidget(
        buildApp(
          const RefractionNavbar(
            links: links,
            forceMobileLayout: true,
            menuLabel: 'Seiten',
          ),
        ),
      );
      expect(tester.getSemantics(button), isSemantics(label: 'Seiten'));
    });
  });

  testWidgets('its content is as wide as its style allows', (tester) async {
    Future<(double, double)> edges(double? maxWidth) async {
      await tester.pumpWidget(
        buildApp(
          RefractionNavbar(
            logo: const Text('Acme'),
            actions: const Text('Sign in'),
            style: RefractionNavbarStyle(maxWidth: maxWidth),
          ),
        ),
      );
      expect(tester.getSize(find.byType(RefractionNavbar)).width, 800);
      return (
        tester.getTopLeft(find.text('Acme')).dx,
        tester.getTopRight(find.text('Sign in')).dx,
      );
    }

    expect(await edges(null), (16.0, 784.0));
    expect(await edges(600), (116.0, 684.0));
  });

  testWidgets('it holds large text, and grows with it', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            textScaler: TextScaler.linear(2),
          ),
          child: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(
              body: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 360,
                  child: RefractionNavbar(
                    logo: const Text('Acme Corporation'),
                    links: links,
                    actions: const Text('Sign in'),
                    onNavigate: (_) {},
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final bar = tester.getRect(find.byType(RefractionNavbar));
    expect(bar.height, greaterThan(56));
    expect(
      tester.getRect(find.byType(RefractionIconButton)).right,
      lessThanOrEqualTo(bar.right),
    );
  });

  testWidgets('no link moves when another becomes current', (tester) async {
    Future<double> left(String path) async {
      await tester.pumpWidget(
        buildApp(RefractionNavbar(links: links, currentPath: path)),
      );
      await tester.pumpAndSettle();
      return tester.getTopLeft(find.text('Docs')).dx;
    }

    expect(await left('/'), await left('/pricing'));
  });

  testWidgets('it grows by a notch above it', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(400, 800),
            padding: EdgeInsets.only(top: 40),
          ),
          child: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(appBar: RefractionNavbar(logo: Text('Acme'))),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(RefractionNavbar)).height, 96);
    expect(tester.getCenter(find.text('Acme')).dy, closeTo(68, 1));
  });

  testWidgets('its own style wins over the theme, and the theme over the '
      'tokens', (tester) async {
    Future<(Color?, Color?)> look(
      List<RefractionComponentStyle<dynamic>> themed, [
      RefractionNavbarStyle? own,
    ]) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light().copyWith(componentStyles: themed),
            child: Scaffold(
              body: RefractionNavbar(links: links, style: own),
            ),
          ),
        ),
      );
      final box = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(RefractionNavbar),
              matching: find.byType(Container),
            )
            .first,
      );
      return (
        (box.decoration! as BoxDecoration).color,
        tester.widget<Text>(find.text('Home')).style!.color,
      );
    }

    final colors = RefractionThemeData.light().colors;
    expect(await look(const []), (colors.background, colors.mutedForeground));
    const themed = <RefractionComponentStyle<dynamic>>[
      RefractionNavStyle(foreground: Color(0xFF112233)),
      RefractionNavbarStyle(background: Color(0xFFAABBCC)),
    ];
    expect(await look(themed), (
      const Color(0xFFAABBCC),
      const Color(0xFF112233),
    ));
    expect(
      await look(
        themed,
        const RefractionNavbarStyle(
          background: Color(0xFFDDEEFF),
          entry: RefractionNavStyle(foreground: Color(0xFF445566)),
        ),
      ),
      (const Color(0xFFDDEEFF), const Color(0xFF445566)),
    );
  });

  expectReadableInEveryTheme(
    'a navbar',
    () => const RefractionNavbar(
      logo: Text('Acme'),
      links: links,
      currentPath: '/pricing',
      actions: Text('Sign in'),
    ),
  );
}
