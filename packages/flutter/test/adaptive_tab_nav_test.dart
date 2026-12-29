import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

import 'widget_test_helper.dart';

const _items = [
  RefractionAdaptiveTabItem(value: 1, label: 'Home', icon: Icon(Icons.home)),
  RefractionAdaptiveTabItem(value: 2, label: 'Search'),
];

void main() {
  void window(WidgetTester tester, double width) {
    tester.view
      ..physicalSize = Size(width, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('it is a row of pills in a wide window', (tester) async {
    window(tester, 768);
    await tester.pumpWidget(
      themed(
        RefractionAdaptiveTabNav(items: _items, active: 1, onSelected: (_) {}),
      ),
    );
    expect(
      tester.getCenter(find.byIcon(Icons.home)).dy,
      closeTo(tester.getCenter(find.text('Home')).dy, 1),
    );
    expect(
      tester.getSize(find.byType(RefractionAdaptiveTabNav<int>)).width,
      lessThan(400),
    );
    expect(
      tester.getSemantics(find.text('Home')),
      isSemantics(isButton: true, isSelected: true, label: 'Home'),
    );
    expect(
      tester.getSemantics(find.text('Search')),
      isSemantics(isButton: true, isSelected: false),
    );
  });

  testWidgets('it is a bar at the bottom in a narrow one', (tester) async {
    window(tester, 767);
    await tester.pumpWidget(
      themed(
        RefractionAdaptiveTabNav<int>(
          items: _items,
          active: null,
          onSelected: (_) {},
          semanticLabel: 'Main',
        ),
      ),
    );
    expect(
      tester.getCenter(find.byIcon(Icons.home)).dy,
      lessThan(tester.getTopLeft(find.text('Home')).dy),
    );
    expect(
      tester.getSize(find.byType(RefractionAdaptiveTabNav<int>)).width,
      767,
    );
    expect(find.bySemanticsLabel('Main'), findsOneWidget);
  });

  for (final width in [320.0, 1024.0]) {
    testWidgets('right to left and in large text it fits $width', (
      tester,
    ) async {
      window(tester, width);
      await tester.pumpWidget(
        themed(
          MediaQuery(
            data: MediaQueryData(
              size: Size(width, 800),
              textScaler: const TextScaler.linear(2),
            ),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: RefractionAdaptiveTabNav(
                items: _items,
                active: 1,
                onSelected: (_) {},
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getCenter(find.text('Home')).dx,
        greaterThan(tester.getCenter(find.text('Search')).dx),
      );
    });
  }

  testWidgets('it has a name until it is given another', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionAdaptiveTabNav(items: _items, active: 1, onSelected: (_) {}),
      ),
    );
    expect(find.bySemanticsLabel('Main navigation'), findsOneWidget);
  });

  testWidgets('docked, a tab is as high as a finger needs, and its style sets '
      'the icon and the name', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionAdaptiveTabNav(
          items: const [
            RefractionAdaptiveTabItem(value: 1, label: 'Home'),
            RefractionAdaptiveTabItem(value: 2, label: 'Search'),
          ],
          active: 1,
          onSelected: (_) {},
          docked: true,
        ),
      ),
    );
    Size tab(String label) => tester.getSize(
      find.ancestor(
        of: find.text(label),
        matching: find.byType(AnimatedContainer),
      ),
    );
    expect(tab('Search').height, 44);

    await tester.pumpWidget(
      themed(
        RefractionAdaptiveTabNav(
          items: _items,
          active: 1,
          onSelected: (_) {},
          docked: true,
          style: const RefractionAdaptiveTabNavStyle(
            iconSize: 30,
            dockedTextStyle: TextStyle(fontSize: 11),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byIcon(Icons.home)).height, 30);
    expect(tester.widget<Text>(find.text('Home')).style!.fontSize, 11);
  });

  testWidgets('a press and the keyboard choose a section', (tester) async {
    window(tester, 1000);
    final chosen = <int>[];
    await tester.pumpWidget(
      themed(
        RefractionAdaptiveTabNav(
          items: _items,
          active: 1,
          onSelected: chosen.add,
        ),
      ),
    );
    await tester.tap(find.text('Search'));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(chosen, [2, 1]);
  });

  for (final docked in [true, false]) {
    testWidgets('a tab shows what waits there, docked: $docked', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          RefractionAdaptiveTabNav(
            docked: docked,
            items: const [
              RefractionAdaptiveTabItem(
                value: 1,
                label: 'Chats',
                icon: Icon(Icons.chat),
                count: 3,
              ),
              RefractionAdaptiveTabItem(value: 2, label: 'Search'),
            ],
            active: 2,
            onSelected: (_) {},
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Chats')),
        isSemantics(label: 'Chats, 3 unread'),
      );
      final badge = tester.getRect(find.byType(RefractionBadge));
      final label = tester.getRect(find.text('Chats'));
      if (docked) {
        expect(badge.bottom, lessThanOrEqualTo(label.top));
      } else {
        expect(badge.left, greaterThan(label.right));
      }
    });
  }

  testWidgets('a crowded bar shortens the names', (tester) async {
    await tester.pumpWidget(
      themed(
        width: 200,
        RefractionAdaptiveTabNav(
          docked: false,
          items: [
            for (var i = 0; i < 3; i++)
              RefractionAdaptiveTabItem(value: i, label: 'A long name $i'),
          ],
          active: 0,
          onSelected: (_) {},
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('docked, a tab is its icon, its name and the room around them', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        RefractionAdaptiveTabNav(
          docked: true,
          items: _items,
          active: 1,
          onSelected: (_) {},
        ),
      ),
    );
    expect(tester.getSemantics(find.text('Home')).rect.height, 52);
  });

  testWidgets('of two sections with one value only the first is current', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        RefractionAdaptiveTabNav(
          docked: false,
          items: const [
            RefractionAdaptiveTabItem(value: 1, label: 'a'),
            RefractionAdaptiveTabItem(value: 1, label: 'b'),
          ],
          active: 1,
          onSelected: (_) {},
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSemantics(find.text('a')), isSemantics(isSelected: true));
    expect(tester.getSemantics(find.text('b')), isSemantics(isSelected: false));
  });

  testWidgets('a short name is not cut while the row has room', (tester) async {
    await tester.pumpWidget(
      themed(
        width: 500,
        RefractionAdaptiveTabNav(
          docked: false,
          items: const [
            RefractionAdaptiveTabItem(value: 1, label: 'A very long name here'),
            RefractionAdaptiveTabItem(value: 2, label: 'Me'),
          ],
          active: 1,
          onSelected: (_) {},
        ),
      ),
    );
    for (final name in ['A very long name here', 'Me']) {
      expect(
        tester.renderObject<RenderParagraph>(find.text(name)).didExceedMaxLines,
        isFalse,
      );
    }
  });

  testWidgets('the navigation is a landmark, and docked its line adds to its '
      'height', (tester) async {
    Future<double> height(double line) async {
      await tester.pumpWidget(
        themed(
          RefractionAdaptiveTabNav(
            docked: true,
            items: _items,
            active: 1,
            onSelected: (_) {},
            style: RefractionAdaptiveTabNavStyle(borderWidth: line),
          ),
        ),
      );
      return tester.getSize(find.byType(RefractionAdaptiveTabNav<int>)).height;
    }

    final bare = await height(0);
    expect(await height(3), bare + 3);
    expect(
      tester.getSemantics(find.byType(RefractionAdaptiveTabNav<int>)),
      isSemantics(label: 'Main navigation', role: SemanticsRole.navigation),
    );
  });

  testWidgets('its own style wins over the theme, and the theme over the '
      'tokens', (tester) async {
    Future<(Color?, double)> look(
      List<RefractionComponentStyle<dynamic>> styles, [
      RefractionAdaptiveTabNavStyle? own,
    ]) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.minimalLight().copyWith(
              componentStyles: styles,
            ),
            child: Scaffold(
              body: Center(
                child: RefractionAdaptiveTabNav(
                  items: _items,
                  active: 1,
                  onSelected: (_) {},
                  docked: false,
                  style: own,
                ),
              ),
            ),
          ),
        ),
      );
      return (
        tester.widget<Text>(find.text('Search')).style!.color,
        tester.getSize(find.byType(RefractionAdaptiveTabNav<int>)).height,
      );
    }

    final colors = RefractionThemeData.minimalLight().colors;
    expect(await look(const []), (colors.mutedForeground, 44.0));
    const styles = <RefractionComponentStyle<dynamic>>[
      RefractionNavStyle(foreground: Color(0xFF112233)),
      RefractionAdaptiveTabNavStyle(tabHeight: 50),
    ];
    expect(await look(styles), (const Color(0xFF112233), 50.0));
    expect(
      await look(
        styles,
        const RefractionAdaptiveTabNavStyle(
          entry: RefractionNavStyle(foreground: Color(0xFF445566)),
          tabHeight: 60,
        ),
      ),
      (const Color(0xFF445566), 60.0),
    );
  });

  for (final docked in [false, true]) {
    expectReadableInEveryTheme(
      'an adaptive tab nav, docked: $docked',
      () => RefractionAdaptiveTabNav(
        items: _items,
        active: 1,
        onSelected: (_) {},
        docked: docked,
      ),
    );
  }
}
