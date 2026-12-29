import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  final colors = RefractionThemeData.minimalLight().colors;

  Widget app(Widget child, {TextDirection direction = TextDirection.ltr}) =>
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: Directionality(
            textDirection: direction,
            child: Scaffold(body: Center(child: child)),
          ),
        ),
      );

  Future<TestGesture> hover(WidgetTester tester, Finder finder) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(finder));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    return mouse;
  }

  RefractionNavItem chats({
    int count = 0,
    bool selected = false,
    bool collapsed = false,
    String? semanticLabel,
    RefractionNavCountLabel? countLabel,
    Widget? liveDot,
    VoidCallback? onTap,
  }) => countLabel == null
      ? RefractionNavItem(
          label: 'Chats',
          icon: const Icon(Icons.chat_bubble_outline),
          activeIcon: const Icon(Icons.chat_bubble),
          count: count,
          selected: selected,
          collapsed: collapsed,
          semanticLabel: semanticLabel,
          liveDot: liveDot,
          onTap: onTap ?? () {},
        )
      : RefractionNavItem(
          label: 'Chats',
          count: count,
          countLabel: countLabel,
          onTap: () {},
        );

  final item = find.byType(RefractionNavItem);

  /// What a screen reader gets for the whole control.
  final node = find.descendant(of: item, matching: find.byType(MergeSemantics));

  for (final (count, shown, spoken) in [
    (0, null, 'Chats'),
    (-3, null, 'Chats'),
    (2, '2', 'Chats, 2 unread'),
    (99, '99', 'Chats, 99 unread'),
    (128, '99+', 'Chats, 99+ unread'),
  ]) {
    for (final collapsed in [false, true]) {
      testWidgets(
        'a label reads the way its words do, at the start of the row',
        (tester) async {
          await tester.pumpWidget(
            app(
              RefractionNavItem(label: 'Chats', onTap: () {}),
              direction: TextDirection.rtl,
            ),
          );

          final label = tester.widget<Text>(find.text('Chats'));
          expect(label.textDirection, TextDirection.ltr);
          expect(label.textAlign, TextAlign.right);
        },
      );

      testWidgets('with an address it is a link to it', (tester) async {
        await tester.pumpWidget(
          app(RefractionNavItem(label: 'Shop', href: '/shop', onTap: () {})),
        );
        final data = tester.getSemantics(find.text('Shop')).getSemanticsData();
        expect(data.linkUrl, Uri.parse('/shop'));
        expect(data.flagsCollection.isLink, isTrue);
      });

      testWidgets('a cap below 1 is taken as 99, as on the web', (
        tester,
      ) async {
        await tester.pumpWidget(
          app(
            RefractionNavItem(
              label: 'Chats',
              count: 120,
              maxCount: 0,
              onTap: () {},
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.text('99+'), findsOneWidget);
      });

      testWidgets('$count is $shown, collapsed: $collapsed', (tester) async {
        await tester.pumpWidget(app(chats(count: count, collapsed: collapsed)));
        expect(
          find.descendant(of: item, matching: find.byType(Text)),
          findsNWidgets((collapsed ? 0 : 1) + (shown == null ? 0 : 1)),
        );
        if (shown != null) expect(find.text(shown), findsOneWidget);
        expect(
          tester.getSemantics(node),
          isSemantics(label: spoken, isButton: true, isSelected: false),
        );
      });
    }
  }

  testWidgets('the words for the count and the whole name can be given', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(chats(count: 120, countLabel: (count, shown) => '$count von $shown')),
    );
    expect(tester.getSemantics(node), isSemantics(label: 'Chats, 120 von 99+'));
    await tester.pumpWidget(
      app(
        chats(
          count: 2,
          semanticLabel: 'Chats, live',
          liveDot: const RefractionLiveDot(live: false, label: 'Live'),
        ),
      ),
    );
    expect(find.byType(RefractionLiveDot), findsOneWidget);
    expect(tester.getSemantics(node), isSemantics(label: 'Chats, live'));
  });

  testWidgets('the selected one says so and has a bar and its own icon', (
    tester,
  ) async {
    await tester.pumpWidget(app(chats(selected: true)));
    expect(tester.getSemantics(node), isSemantics(isSelected: true));
    expect(find.byIcon(Icons.chat_bubble), findsOneWidget);
    final bar = find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          (widget.decoration as BoxDecoration).color == colors.primary,
    );
    expect(tester.getSize(bar), const Size(4, 28));
    await tester.pumpWidget(app(chats()));
    expect(bar, findsNothing);
    expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
  });

  testWidgets('is pressed by tap and Enter, and shows the focus', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(app(chats(onTap: () => taps++)));
    await tester.tap(item);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(taps, 2);
    final box = tester.widget<Container>(
      find.descendant(of: item, matching: find.byType(Container)).first,
    );
    final ring = (box.foregroundDecoration! as BoxDecoration).border! as Border;
    expect(ring.top.color, colors.ring);
  });

  testWidgets('without onTap it is disabled', (tester) async {
    await tester.pumpWidget(
      app(const RefractionNavItem(label: 'Chats', onTap: null)),
    );
    expect(
      tester.getSemantics(node),
      isSemantics(hasEnabledState: true, isEnabled: false),
    );
  });

  for (final direction in TextDirection.values) {
    testWidgets('collapsed, its label opens beside it: ${direction.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          chats(
            collapsed: true,
            count: 2,
            liveDot: const RefractionLiveDot(live: false),
          ),
          direction: direction,
        ),
      );
      expect(tester.getSize(item), const Size(44, 44));
      expect(find.text('Chats'), findsNothing);
      await hover(tester, item);
      final label = tester.getRect(find.text('Chats'));
      final target = tester.getRect(item);
      expect(label.center.dy, moreOrLessEquals(target.center.dy, epsilon: 1));
      if (direction == TextDirection.ltr) {
        expect(label.left, greaterThan(target.right));
      } else {
        expect(label.right, lessThan(target.left));
      }
    });
  }

  testWidgets('expanded, it has no tooltip, and keeps the focus', (
    tester,
  ) async {
    await tester.pumpWidget(app(chats(collapsed: true)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final focus = FocusManager.instance.primaryFocus;
    await tester.pumpWidget(app(chats()));
    await tester.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus, focus);
    expect(find.text('Chats'), findsOneWidget);
  });

  testWidgets('its own style wins over the theme, and the theme over the '
      'tokens', (tester) async {
    Future<(Color?, double)> look(
      List<RefractionComponentStyle<dynamic>> themed, [
      RefractionNavItemStyle? own,
    ]) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.minimalLight().copyWith(
              componentStyles: themed,
            ),
            child: Scaffold(
              body: Center(
                child: RefractionNavItem(
                  label: 'Chats',
                  onTap: () {},
                  style: own,
                ),
              ),
            ),
          ),
        ),
      );
      return (
        tester.widget<Text>(find.text('Chats')).style!.color,
        tester.getSize(item).height,
      );
    }

    expect(await look(const []), (colors.mutedForeground, 44.0));
    const themed = <RefractionComponentStyle<dynamic>>[
      RefractionNavStyle(foreground: Color(0xFF112233)),
      RefractionNavItemStyle(height: 50),
    ];
    expect(await look(themed), (const Color(0xFF112233), 50.0));
    expect(
      await look(
        themed,
        const RefractionNavItemStyle(
          entry: RefractionNavStyle(foreground: Color(0xFF445566)),
          height: 60,
        ),
      ),
      (const Color(0xFF445566), 60.0),
    );
  });

  testWidgets('it lights up under the pointer, and more while pressed', (
    tester,
  ) async {
    await tester.pumpWidget(app(chats()));
    Color? fill() =>
        (tester
                    .widget<AnimatedContainer>(
                      find.descendant(
                        of: item,
                        matching: find.byType(AnimatedContainer),
                      ),
                    )
                    .decoration
                as BoxDecoration?)
            ?.color;
    expect(fill()!.a, 0);
    final mouse = await hover(tester, item);
    expect(fill(), colors.muted);
    await mouse.down(tester.getCenter(item));
    await tester.pump();
    expect(fill(), isNot(colors.muted));
    await mouse.up();
    await tester.pump();
    expect(fill(), colors.muted);
  });

  testWidgets('a count is a round mark, smaller on the corner of the icon', (
    tester,
  ) async {
    final badge = find.byType(RefractionBadge);
    await tester.pumpWidget(app(chats(count: 2)));
    // A figure of the test font is as wide as it is high; that of a real one
    // leaves the mark round.
    Size least() => tester
        .widgetList<ConstrainedBox>(
          find.ancestor(of: badge, matching: find.byType(ConstrainedBox)),
        )
        .first
        .constraints
        .smallest;
    expect(tester.getSize(badge).height, 20);
    expect(least(), const Size(20, 20));
    await tester.pumpWidget(app(chats(count: 2, collapsed: true)));
    expect(tester.getSize(badge).height, 16);
    expect(least(), const Size(16, 16));
    expect(
      tester.renderObject<RenderParagraph>(find.text('2')).text.style!.fontSize,
      11,
    );
  });

  testWidgets('the edge of a count on the icon has the colour behind it, also '
      'under the pointer', (tester) async {
    await tester.pumpWidget(app(chats(count: 2, collapsed: true)));
    Color edge() {
      final box = tester.widget<AnimatedContainer>(
        find
            .ancestor(
              of: find.byType(RefractionBadge),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      return (box.decoration! as BoxDecoration).boxShadow!.single.color;
    }

    expect(edge(), colors.background);
    await hover(tester, item);
    expect(edge(), colors.muted);
  });

  testWidgets('its style sets the icon, the bar and the time of a change', (
    tester,
  ) async {
    const blue = Color(0xFF0000FF);
    for (final style in [
      const RefractionNavItemStyle(
        entry: RefractionNavStyle(iconSize: 30, duration: Duration(seconds: 1)),
        iconSize: 18,
        indicatorColor: blue,
        indicatorWidth: 6,
      ),
      // The old names still work.
      const RefractionNavItemStyle(
        entry: RefractionNavStyle(iconSize: 18, duration: Duration(seconds: 1)),
        // ignore: deprecated_member_use_from_same_package
        barColor: blue,
        // ignore: deprecated_member_use_from_same_package
        barWidth: 6,
      ),
    ]) {
      await tester.pumpWidget(
        app(
          RefractionNavItem(
            label: 'Chats',
            icon: const Icon(Icons.chat_bubble),
            selected: true,
            onTap: () {},
            style: style,
          ),
        ),
      );
      expect(tester.getSize(find.byIcon(Icons.chat_bubble)).height, 18);
      expect(
        tester
            .getSize(
              find.byWidgetPredicate(
                (widget) =>
                    widget is DecoratedBox &&
                    (widget.decoration as BoxDecoration).color == blue,
              ),
            )
            .width,
        6,
      );
      expect(
        tester
            .widget<AnimatedContainer>(
              find.descendant(
                of: item,
                matching: find.byType(AnimatedContainer),
              ),
            )
            .duration,
        const Duration(seconds: 1),
      );
    }
  });

  testWidgets('its name is as large as the text of the page', (tester) async {
    await tester.pumpWidget(app(chats()));
    final text = tester.widget<Text>(find.text('Chats')).style!;
    expect(text.fontSize, 14);
    expect(text.fontWeight, FontWeight.w500);
  });

  expectReadableInEveryTheme(
    'nav items',
    () => Column(
      children: [
        for (final selected in [false, true])
          RefractionNavItem(
            label: selected ? 'Chats' : 'Calls',
            icon: const Icon(Icons.chat_bubble_outline),
            selected: selected,
            onTap: () {},
          ),
        // Each text on its own, so that the count is measured too.
        const RefractionBadge(child: Text('99+')),
      ],
    ),
  );

  test('an entry under the pointer or pressed is readable in every theme', () {
    double contrast(Color a, Color b) {
      final (x, y) = (a.computeLuminance() + 0.05, b.computeLuminance() + 0.05);
      return x > y ? x / y : y / x;
    }

    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      final colors = data.colors;
      for (final fill in [
        colors.muted,
        Color.lerp(colors.muted, colors.foreground, 0.06)!,
      ]) {
        expect(
          contrast(colors.foreground, fill),
          greaterThanOrEqualTo(4.5),
          reason: name,
        );
      }
    }
  });
}
