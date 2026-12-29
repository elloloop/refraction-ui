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

  const tabs = [
    NavTab(label: 'Home', href: '/home', icon: Icon(Icons.home_outlined)),
    NavTab(label: 'Search', href: '/search', icon: Icon(Icons.search)),
    NavTab(
      label: 'Profile',
      href: '/profile',
      icon: Icon(Icons.person_outline),
    ),
  ];

  group('RefractionBottomNav', () {
    testWidgets('is a navigation of links with their addresses', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(RefractionBottomNav(tabs: tabs, onNavigate: (_) {})),
      );
      final home = tester.getSemantics(find.text('Home'));
      expect(home.getSemanticsData().linkUrl, Uri.parse('/home'));
      expect(home.parent!.role, SemanticsRole.navigation);
    });

    testWidgets('is as high as its tabs, their room and its line', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const Align(
            alignment: Alignment.bottomCenter,
            child: RefractionBottomNav(tabs: tabs),
          ),
        ),
      );
      // 52 of a tab, 6 above and below it, and 1 of the line.
      expect(tester.getSize(find.byType(RefractionBottomNav)).height, 65);
    });

    testWidgets('as a header it has its line below', (tester) async {
      Future<Border> lineOf({required bool isHeader}) async {
        await tester.pumpWidget(
          buildApp(RefractionBottomNav(tabs: tabs, isHeader: isHeader)),
        );
        final bar = tester.widget<Container>(
          find
              .descendant(
                of: find.byType(RefractionBottomNav),
                matching: find.byType(Container),
              )
              .first,
        );
        return (bar.decoration! as BoxDecoration).border! as Border;
      }

      final header = await lineOf(isHeader: true);
      expect([header.top.width, header.bottom.width], [0, 1]);
      final docked = await lineOf(isHeader: false);
      expect([docked.top.width, docked.bottom.width], [1, 0]);
    });

    testWidgets('renders every tab label', (WidgetTester tester) async {
      await tester.pumpWidget(buildApp(const RefractionBottomNav(tabs: tabs)));

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Search'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('highlights the tab matching currentPath', (
      WidgetTester tester,
    ) async {
      final colors = RefractionThemeData.light().colors;
      await tester.pumpWidget(
        buildApp(const RefractionBottomNav(tabs: tabs, currentPath: '/search')),
      );

      final active = tester.widget<Text>(find.text('Search'));
      final inactive = tester.widget<Text>(find.text('Home'));
      expect(active.style!.color, colors.accentForeground);
      expect(active.style!.fontWeight, FontWeight.w600);
      expect(inactive.style!.color, colors.mutedForeground);
    });

    testWidgets('emits the tapped tab href through onNavigate', (
      WidgetTester tester,
    ) async {
      String? navigated;
      await tester.pumpWidget(
        buildApp(
          RefractionBottomNav(
            tabs: tabs,
            onNavigate: (href) => navigated = href,
          ),
        ),
      );

      await tester.tap(find.text('Profile'));
      expect(navigated, '/profile');
    });
  });

  testWidgets('the current tab says so, and the keyboard reaches each', (
    tester,
  ) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      buildApp(
        RefractionBottomNav(
          tabs: tabs,
          currentPath: '/home',
          onNavigate: chosen.add,
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Home')),
      isSemantics(label: 'Home', isLink: true, isSelected: true),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(chosen, ['/search']);
  });

  testWidgets('it has a name, and can have another', (tester) async {
    await tester.pumpWidget(buildApp(const RefractionBottomNav(tabs: tabs)));
    expect(find.bySemanticsLabel('Main navigation'), findsOneWidget);
    await tester.pumpWidget(
      buildApp(const RefractionBottomNav(tabs: tabs, semanticLabel: 'Shop')),
    );
    expect(find.bySemanticsLabel('Shop'), findsOneWidget);
  });

  testWidgets('without onNavigate its tabs answer nothing', (tester) async {
    await tester.pumpWidget(buildApp(const RefractionBottomNav(tabs: tabs)));
    expect(
      tester.getSemantics(find.text('Home')),
      isSemantics(hasEnabledState: true, isEnabled: false),
    );
  });

  testWidgets('it can be icons only, which still have their names', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        RefractionBottomNav(
          tabs: [
            tabs.first,
            const NavTab(label: 'More', href: '/more'),
          ],
          showLabels: false,
          onNavigate: (_) {},
        ),
      ),
    );
    expect(find.text('Home'), findsNothing);
    expect(find.bySemanticsLabel('Home'), findsOneWidget);
    // A tab without an icon would be empty.
    expect(find.text('More'), findsOneWidget);
  });

  testWidgets('a text size for every navigation is not one for its small '
      'names', (tester) async {
    Future<double?> size([RefractionBottomNavStyle? own]) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light().copyWith(
              componentStyles: const [
                RefractionNavStyle(textStyle: TextStyle(fontSize: 18)),
              ],
            ),
            child: Scaffold(
              body: RefractionBottomNav(tabs: tabs, style: own),
            ),
          ),
        ),
      );
      return tester.widget<Text>(find.text('Home')).style!.fontSize;
    }

    expect(await size(), 12);
    expect(
      await size(
        const RefractionBottomNavStyle(textStyle: TextStyle(fontSize: 13)),
      ),
      13,
    );
    expect(
      await size(
        const RefractionBottomNavStyle(
          entry: RefractionNavStyle(textStyle: TextStyle(fontSize: 10)),
        ),
      ),
      10,
    );
  });

  testWidgets('its style sets the size of the icons', (tester) async {
    await tester.pumpWidget(
      buildApp(
        const RefractionBottomNav(
          tabs: tabs,
          style: RefractionBottomNavStyle(iconSize: 28),
        ),
      ),
    );
    expect(tester.getSize(find.byIcon(Icons.search)).height, 28);
  });

  testWidgets('a page below a tab marks the tab, and nothing else', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        const RefractionBottomNav(
          tabs: [
            NavTab(label: 'Home', href: '/'),
            NavTab(label: 'Orders', href: '/orders'),
            NavTab(label: 'Ordering', href: '/ordering'),
          ],
          currentPath: '/orders/42',
        ),
      ),
    );
    for (final (label, selected) in [
      ('Home', false),
      ('Orders', true),
      ('Ordering', false),
    ]) {
      expect(
        tester.getSemantics(find.text(label)),
        isSemantics(label: label, isSelected: selected),
      );
    }
  });

  testWidgets('a tab shows what waits there and says it once', (tester) async {
    await tester.pumpWidget(
      buildApp(
        RefractionBottomNav(
          currentPath: '/home',
          tabs: [
            tabs.first,
            const NavTab(
              label: 'Chats',
              href: '/chats',
              icon: Icon(Icons.chat_bubble_outline),
              count: 3,
            ),
            NavTab(
              label: 'Calls',
              href: '/calls',
              count: 120,
              countLabel: (count, display) => '$count missed',
            ),
          ],
        ),
      ),
    );
    expect(find.byType(RefractionBadge), findsNWidgets(2));
    expect(
      tester.getSemantics(find.text('Chats')),
      isSemantics(label: 'Chats, 3 unread'),
    );
    expect(find.text('99+'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Calls')),
      isSemantics(label: 'Calls, 120 missed'),
    );
    // On the corner of the icon, and the icon stays in the middle of its tab.
    final icon = tester.getRect(find.byIcon(Icons.chat_bubble_outline));
    final badge = tester.getRect(find.byType(RefractionBadge).first);
    expect(badge.top, lessThan(icon.top));
    expect(badge.left, closeTo(icon.center.dx, 1));
    expect(icon.center.dx, closeTo(400, 1));
  });

  testWidgets('its own style wins over the theme, and the theme over the '
      'tokens', (tester) async {
    Future<(Color?, Color?)> look(
      List<RefractionComponentStyle<dynamic>> themed, [
      RefractionBottomNavStyle? own,
    ]) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light().copyWith(componentStyles: themed),
            child: Scaffold(
              body: RefractionBottomNav(tabs: tabs, style: own),
            ),
          ),
        ),
      );
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(RefractionBottomNav),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      return (
        (box.decoration as BoxDecoration).color,
        tester.widget<Text>(find.text('Home')).style!.color,
      );
    }

    final colors = RefractionThemeData.light().colors;
    expect(await look(const []), (colors.background, colors.mutedForeground));
    const themed = <RefractionComponentStyle<dynamic>>[
      RefractionNavStyle(foreground: Color(0xFF112233)),
      RefractionBottomNavStyle(background: Color(0xFFAABBCC)),
    ];
    expect(await look(themed), (
      const Color(0xFFAABBCC),
      const Color(0xFF112233),
    ));
    expect(
      await look(
        themed,
        const RefractionBottomNavStyle(
          background: Color(0xFFDDEEFF),
          entry: RefractionNavStyle(foreground: Color(0xFF445566)),
        ),
      ),
      (const Color(0xFFDDEEFF), const Color(0xFF445566)),
    );
  });

  expectReadableInEveryTheme(
    'a bottom nav',
    () => const RefractionBottomNav(tabs: tabs, currentPath: '/search'),
  );
}
