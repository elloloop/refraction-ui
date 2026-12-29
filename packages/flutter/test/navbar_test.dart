import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/nav_look.dart';

import 'theme_sweep.dart';

import 'line_icon_find.dart';

/// The button that opens the menu of a narrow bar.
final _menuButton = find.ancestor(
  of: find.byWidgetPredicate(
    (widget) =>
        widget is RefractionIcon &&
        (widget.shape == RefractionIcons.menu ||
            widget.shape == RefractionIcons.close),
  ),
  matching: find.byType(NavEntry),
);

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

    testWidgets('is h-14 and the line below it', (WidgetTester tester) async {
      await tester.pumpWidget(buildApp(const RefractionNavbar()));

      // The line below the 56 of the bar is not part of them.
      expect(tester.getSize(find.byType(RefractionNavbar)).height, 57.0);
    });
  });

  testWidgets('a link is one for a screen reader, with its icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        RefractionNavbar(
          links: const [
            NavLink(label: 'Home', href: '/', icon: Icon(Icons.home)),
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

  testWidgets('it is a navigation, and the links a list, also in the menu', (
    tester,
  ) async {
    for (final narrow in [false, true]) {
      await tester.pumpWidget(
        buildApp(
          RefractionNavbar(
            key: ValueKey(narrow),
            links: links,
            forceMobileLayout: narrow,
            onNavigate: (_) {},
          ),
        ),
      );
      if (narrow) {
        await tester.tap(findLineIcon(RefractionIcons.menu));
        await tester.pumpAndSettle();
      }
      final docs = tester.getSemantics(find.text('Docs'));
      expect(docs.getSemanticsData().linkUrl, Uri.parse('/docs'));
      final roles = <SemanticsRole>[];
      for (var node = docs.parent; node != null; node = node.parent) {
        roles.add(node.role);
      }
      expect(
        roles,
        containsAllInOrder([SemanticsRole.listItem, SemanticsRole.list]),
      );
      if (!narrow) expect(roles, contains(SemanticsRole.navigation));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'the menu button is named once, without a tooltip over its menu',
    (tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionNavbar(links: links, forceMobileLayout: true)),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(_menuButton));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Menu'), findsNothing);
    },
  );

  testWidgets('a long logo keeps to one line', (tester) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      buildApp(
        const RefractionNavbar(
          logo: Text('A company with a very long name indeed, and more'),
          links: links,
        ),
      ),
    );
    final text = find.textContaining('A company');
    expect(tester.getSize(text).height, lessThan(32));
    expect(
      DefaultTextStyle.of(tester.element(text)).overflow,
      TextOverflow.ellipsis,
    );
  });

  testWidgets('it lets the page show through unless told not to', (
    tester,
  ) async {
    expect(const RefractionNavbar().variant, RefractionNavbarVariant.blur);
  });

  testWidgets('who asked for less motion sees its colours change at once', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        const MediaQuery(
          data: MediaQueryData(size: Size(1024, 600), disableAnimations: true),
          child: RefractionNavbar(links: links),
        ),
      ),
    );
    for (final fill in tester.widgetList<AnimatedContainer>(
      find.byType(AnimatedContainer),
    )) {
      expect(fill.duration, Duration.zero);
    }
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
    final button = _menuButton;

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

    testWidgets('its upper line lies on the line of the bar', (tester) async {
      await pumpNarrow(tester);
      await tester.tap(button);
      await tester.pumpAndSettle();
      final panel = find.ancestor(
        of: find.text('Home'),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration! as BoxDecoration).border != null,
        ),
      );
      final decoration =
          tester.widget<Container>(panel).decoration! as BoxDecoration;
      expect((decoration.border! as Border).top.width, 1);
      expect(
        tester.getTopLeft(panel).dy,
        tester.getBottomLeft(find.byType(RefractionNavbar)).dy - 1,
      );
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
          find.descendant(of: button, matching: find.byType(RefractionIcon)),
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

  testWidgets('its content stays in the middle of a very wide window', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1480, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      buildApp(
        const RefractionNavbar(logo: Text('Acme'), actions: Text('Sign in')),
      ),
    );
    expect(tester.getTopLeft(find.text('Acme')).dx, 116);
    expect(tester.getTopRight(find.text('Sign in')).dx, 1364);
  });

  group('the links stand', () {
    Future<(double, double)> edges(
      WidgetTester tester, {
      Widget? logo,
      Widget? actions,
      TextDirection direction = TextDirection.ltr,
    }) async {
      await tester.pumpWidget(
        buildApp(
          Directionality(
            textDirection: direction,
            child: RefractionNavbar(
              logo: logo,
              actions: actions,
              links: const [NavLink(label: 'Docs', href: '/docs')],
            ),
          ),
        ),
      );
      final link = tester.getRect(find.text('Docs'));
      return (link.left, link.right);
    }

    testWidgets('at the edge of the page where nothing stands before or after '
        'them', (tester) async {
      expect((await edges(tester)).$1, 16);
      expect((await edges(tester, actions: const Text('Sign in'))).$1, 16);
      expect((await edges(tester, logo: const Text('Acme'))).$2, 784);
      expect((await edges(tester, direction: TextDirection.rtl)).$2, 784);
      expect(
        (await edges(
          tester,
          logo: const Text('Acme'),
          direction: TextDirection.rtl,
        )).$1,
        16,
      );
    });

    testWidgets('halfway between the logo and the actions', (tester) async {
      final (left, right) = await edges(
        tester,
        logo: const Text('Acme'),
        actions: const Text('Sign in'),
      );
      final before = left - tester.getRect(find.text('Acme')).right;
      final after = tester.getRect(find.text('Sign in')).left - right;
      expect(before, closeTo(after, 1));
    });
  });

  testWidgets('a variant says how much shows through', (tester) async {
    Future<BoxDecoration> bar(RefractionNavbarVariant variant) async {
      await tester.pumpWidget(
        buildApp(RefractionNavbar(links: links, variant: variant)),
      );
      return tester
              .widget<Container>(
                find
                    .descendant(
                      of: find.byType(RefractionNavbar),
                      matching: find.byType(Container),
                    )
                    .first,
              )
              .decoration!
          as BoxDecoration;
    }

    final fill = RefractionThemeData.light().colors.background;
    final blurred = find.byType(BackdropFilter);

    expect((await bar(RefractionNavbarVariant.solid)).color, fill);
    expect(blurred, findsNothing);

    final faint = (await bar(RefractionNavbarVariant.blur)).color!;
    expect(faint.a, closeTo(0.8, 0.01));
    expect(faint.withValues(alpha: 1), fill);
    expect(blurred, findsOneWidget);

    final gradient =
        (await bar(RefractionNavbarVariant.gradient)).gradient!
            as LinearGradient;
    expect(gradient.colors, [fill, faint]);
    expect(blurred, findsOneWidget);

    final none = await bar(RefractionNavbarVariant.transparent);
    expect(none.color, isNull);
    expect((none.border! as Border).bottom.color, Colors.transparent);
    // The line keeps its room, so that the links stay where they are.
    expect((none.border! as Border).bottom.width, 1);
    expect(blurred, findsNothing);
  });

  testWidgets('its style sets the gaps, the icons and the shadow of the menu', (
    tester,
  ) async {
    const shadow = [BoxShadow(blurRadius: 3)];
    Widget app({required bool narrow}) => buildApp(
      RefractionNavbar(
        logo: const Text('Acme'),
        links: const [
          NavLink(label: 'Home', href: '/', icon: Icon(Icons.home)),
        ],
        actions: const Text('Sign in'),
        onNavigate: (_) {},
        forceMobileLayout: narrow,
        style: const RefractionNavbarStyle(
          gap: 40,
          iconSize: 30,
          iconGap: 11,
          menuShadow: shadow,
        ),
      ),
    );
    await tester.pumpWidget(app(narrow: false));
    final icon = tester.getRect(find.byIcon(Icons.home));
    expect(icon.size, const Size(30, 30));
    expect(tester.getRect(find.text('Home')).left - icon.right, 11);

    await tester.pumpWidget(app(narrow: true));
    final button = tester.getRect(_menuButton);
    expect(button.left - tester.getRect(find.text('Sign in')).right, 40);
    // The icon, and not the room around it, ends where the page does.
    expect(
      tester.getRect(findLineIcon(RefractionIcons.menu)).size,
      const Size(24, 24),
    );
    expect(tester.getRect(findLineIcon(RefractionIcons.menu)).right, 784);

    await tester.tap(findLineIcon(RefractionIcons.menu));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration! as BoxDecoration).boxShadow == shadow,
      ),
      findsOneWidget,
    );
  });

  testWidgets('it has a name for a screen reader', (tester) async {
    await tester.pumpWidget(buildApp(const RefractionNavbar(links: links)));
    expect(find.bySemanticsLabel('Main navigation'), findsOneWidget);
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
    expect(tester.getRect(_menuButton).right, lessThanOrEqualTo(bar.right));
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
    expect(tester.getSize(find.byType(RefractionNavbar)).height, 97);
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
    expect(await look(const []), (
      colors.background.withValues(alpha: 0.8),
      colors.mutedForeground,
    ));
    const themed = <RefractionComponentStyle<dynamic>>[
      RefractionNavStyle(foreground: Color(0xFF112233)),
      RefractionNavbarStyle(background: Color(0xFFAABBCC)),
    ];
    expect(await look(themed), (
      const Color(0xFFAABBCC).withValues(alpha: 0.8),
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
      (const Color(0xFFDDEEFF).withValues(alpha: 0.8), const Color(0xFF445566)),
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
