import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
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

  const items = [
    RefractionMobileNavItem<String>(
      label: 'Home',
      icon: Icon(Icons.home_outlined),
      activeIcon: Icon(Icons.home),
      value: 'home',
    ),
    RefractionMobileNavItem<String>(
      label: 'Search',
      icon: Icon(Icons.search),
      value: 'search',
    ),
  ];

  group('RefractionMobileNav', () {
    testWidgets('an item with an address is a link, and can have a count', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          RefractionMobileNav<String>(
            items: const [
              RefractionMobileNavItem(
                label: 'Inbox',
                icon: Icon(Icons.inbox),
                value: 'inbox',
                href: '/inbox',
                count: 120,
              ),
            ],
            onSelect: (_) {},
          ),
        ),
      );
      expect(find.text('99+'), findsOneWidget);
      final inbox = tester.getSemantics(find.text('Inbox'));
      expect(inbox.label, 'Inbox, 99+ unread');
      expect(inbox.getSemanticsData().linkUrl, Uri.parse('/inbox'));
      expect(inbox.parent!.role, SemanticsRole.navigation);
    });

    testWidgets('is as high without names as with them', (tester) async {
      for (final showLabels in [true, false]) {
        await tester.pumpWidget(
          buildApp(
            Align(
              alignment: Alignment.bottomCenter,
              child: RefractionMobileNav<String>(
                items: items,
                showLabels: showLabels,
              ),
            ),
          ),
        );
        // 52 of an item, 6 above and below it, and 1 of the line.
        expect(
          tester.getSize(find.byType(RefractionMobileNav<String>)).height,
          65,
          reason: 'names: $showLabels',
        );
      }
    });

    testWidgets('renders icons and labels', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionMobileNav<String>(items: items)),
      );

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Search'), findsOneWidget);
      expect(find.byIcon(Icons.home_outlined), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets(
      'selected item uses the active icon and the color of the current entry',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildApp(
            const RefractionMobileNav<String>(
              items: items,
              selectedValue: 'home',
            ),
          ),
        );

        expect(find.byIcon(Icons.home), findsOneWidget);
        expect(find.byIcon(Icons.home_outlined), findsNothing);

        final label = tester.widget<Text>(find.text('Home'));
        expect(
          label.style!.color,
          RefractionThemeData.light().colors.accentForeground,
        );
      },
    );

    testWidgets('tapping an item emits its value', (WidgetTester tester) async {
      String? selected;
      await tester.pumpWidget(
        buildApp(
          RefractionMobileNav<String>(
            items: items,
            onSelect: (value) => selected = value,
          ),
        ),
      );

      await tester.tap(find.text('Search'));
      expect(selected, 'search');
    });

    testWidgets('showLabels false hides the labels', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionMobileNav<String>(items: items, showLabels: false),
        ),
      );

      expect(find.text('Home'), findsNothing);
      expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    });
  });

  testWidgets('without labels a screen reader still hears the names', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        const RefractionMobileNav<String>(
          items: items,
          selectedValue: 'home',
          showLabels: false,
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byIcon(Icons.home)),
      isSemantics(label: 'Home', isButton: true, isSelected: true),
    );
  });

  testWidgets('it has a name, and answers nothing without a callback', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(const RefractionMobileNav<String>(items: items)),
    );
    expect(find.bySemanticsLabel('Main navigation'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Home')),
      isSemantics(label: 'Home', hasEnabledState: true, isEnabled: false),
    );
  });

  testWidgets('its own style wins over the theme, and the theme over the '
      'tokens', (tester) async {
    Future<(Color?, Color?)> look(
      List<RefractionComponentStyle<dynamic>> themed, [
      RefractionMobileNavStyle? own,
    ]) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light().copyWith(componentStyles: themed),
            child: Scaffold(
              body: RefractionMobileNav<String>(items: items, style: own),
            ),
          ),
        ),
      );
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(RefractionMobileNav<String>),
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
      RefractionMobileNavStyle(background: Color(0xFFAABBCC)),
    ];
    expect(await look(themed), (
      const Color(0xFFAABBCC),
      const Color(0xFF112233),
    ));
    expect(
      await look(
        themed,
        const RefractionMobileNavStyle(
          background: Color(0xFFDDEEFF),
          entry: RefractionNavStyle(foreground: Color(0xFF445566)),
        ),
      ),
      (const Color(0xFFDDEEFF), const Color(0xFF445566)),
    );
  });

  testWidgets('right to left the first item stands at the right', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: RefractionMobileNav<String>(items: items),
        ),
      ),
    );
    expect(
      tester.getCenter(find.text('Home')).dx,
      greaterThan(tester.getCenter(find.text('Search')).dx),
    );
  });

  testWidgets('large text makes the bar higher', (tester) async {
    await tester.pumpWidget(
      buildApp(
        const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: RefractionMobileNav<String>(items: items),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(RefractionMobileNav<String>)).height,
      greaterThan(65),
    );
  });

  expectReadableInEveryTheme(
    'a mobile nav',
    () =>
        const RefractionMobileNav<String>(items: items, selectedValue: 'home'),
  );
}
