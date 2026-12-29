import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

const _sections = [
  SidebarSection(
    title: 'Mail',
    items: [
      SidebarItem(label: 'Inbox', href: '/inbox', icon: Icon(Icons.inbox)),
      SidebarItem(label: 'Drafts', href: '/drafts', icon: Icon(Icons.edit)),
      SidebarItem(label: 'archive', href: '/archive'),
    ],
  ),
  SidebarSection(
    title: 'Settings',
    items: [
      SidebarItem(
        label: 'Notifications and everything that may interrupt you',
        href: '/notifications',
        icon: Icon(Icons.notifications),
      ),
    ],
  ),
];

void main() {
  final colors = RefractionThemeData.minimalLight().colors;

  Widget app({
    bool collapsed = false,
    ValueChanged<String>? onNavigate,
    TextDirection direction = TextDirection.ltr,
    RefractionSidebarStyle? style,
    List<RefractionComponentStyle<dynamic>> themed = const [],
  }) => MaterialApp(
    home: RefractionTheme(
      data: RefractionThemeData.minimalLight().copyWith(
        componentStyles: themed,
      ),
      child: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: Row(
            children: [
              RefractionSidebar(
                sections: _sections,
                currentPath: '/inbox',
                collapsed: collapsed,
                onNavigate: onNavigate,
                style: style,
              ),
              const Expanded(child: SizedBox.expand()),
            ],
          ),
        ),
      ),
    ),
  );

  Finder entry(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byType(AnimatedContainer),
  );
  BoxDecoration fill(WidgetTester tester, String label) =>
      tester.widget<AnimatedContainer>(entry(label).first).decoration!
          as BoxDecoration;
  Color? text(WidgetTester tester, String label) =>
      tester.widget<Text>(find.text(label)).style!.color;

  testWidgets('it shows its sections and goes where an item leads', (
    tester,
  ) async {
    final gone = <String>[];
    await tester.pumpWidget(app(onNavigate: gone.add));
    expect(find.text('MAIL'), findsOneWidget);
    expect(find.text('SETTINGS'), findsOneWidget);
    await tester.tap(find.text('Drafts'));
    expect(gone, ['/drafts']);
  });

  testWidgets('the current item has the fill, the weight and says so', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(onNavigate: (_) {}));
    expect(fill(tester, 'Inbox').color, colors.accent);
    expect(text(tester, 'Inbox'), colors.accentForeground);
    expect(fill(tester, 'Drafts').color!.a, 0);
    expect(text(tester, 'Drafts'), colors.foreground.withValues(alpha: 0.7));
    expect(
      tester.getSemantics(find.text('Inbox')),
      isSemantics(label: 'Inbox', isLink: true, isSelected: true),
    );
    expect(
      tester.getSemantics(find.text('Drafts')),
      isSemantics(label: 'Drafts', isLink: true, isSelected: false),
    );
    handle.dispose();
  });

  testWidgets('a page below an item marks the item, and nothing else', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionSidebar(
          sections: _sections,
          currentPath: '/inbox/42?reply=1',
        ),
      ),
    );
    expect(fill(tester, 'Inbox').color, colors.accent);
    expect(fill(tester, 'Drafts').color!.a, 0);
  });

  testWidgets('in a sheet it is as high as its items, and the sheet scrolls', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(400, 200)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final gone = <String>[];
    await tester.pumpWidget(
      themed(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => RefractionSheet.show<void>(
              context: context,
              side: RefractionSheetSide.left,
              content: RefractionSidebar(
                sections: _sections,
                currentPath: '/inbox',
                onNavigate: gone.add,
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final last = find.textContaining('Notifications');
    expect(tester.getTopLeft(last).dy, greaterThan(200));
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    await tester.tap(last);
    expect(gone, ['/notifications']);
  });

  testWidgets('a title is a heading, read as it was written', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app());
    expect(
      tester.getSemantics(find.text('MAIL')),
      isSemantics(label: 'Mail', isHeader: true),
    );
    handle.dispose();
  });

  testWidgets('it answers the pointer and the keyboard', (tester) async {
    final gone = <String>[];
    await tester.pumpWidget(app(onNavigate: gone.add));
    await hover(tester, find.text('Drafts'));
    expect(
      fill(tester, 'Drafts').color,
      colors.foreground.withValues(alpha: 0.05),
    );
    expect(text(tester, 'Drafts'), colors.foreground);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(gone, ['/drafts']);
  });

  testWidgets('collapsed it shows icons or a letter, and keeps the names', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(collapsed: true, onNavigate: (_) {}));
    expect(tester.getSize(find.byType(RefractionSidebar)).width, 64);
    expect(find.text('MAIL'), findsNothing);
    expect(find.text('Inbox'), findsNothing);
    expect(find.text('A'), findsOneWidget);
    expect(find.bySemanticsLabel('Inbox'), findsOneWidget);
    expect(find.bySemanticsLabel('archive'), findsOneWidget);
    await hover(tester, find.byIcon(Icons.inbox));
    expect(find.text('Inbox'), findsOneWidget, reason: 'the tooltip');
    handle.dispose();
  });

  testWidgets('nothing overflows on the way from one width to the other', (
    tester,
  ) async {
    await tester.pumpWidget(app(collapsed: true));
    await tester.pumpWidget(app());
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 40));
      expect(tester.takeException(), isNull);
    }
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(RefractionSidebar)).width, 256);
  });

  testWidgets('it takes the room it is given', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionSidebar(sections: _sections, currentPath: '/inbox'),
        width: 200,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getRect(entry('Inbox').first).width, 200 - 1 - 24);
  });

  testWidgets('from right to left the line is on the left', (tester) async {
    await tester.pumpWidget(app(direction: TextDirection.rtl));
    final sidebar = tester.getRect(find.byType(RefractionSidebar));
    expect(sidebar.right, 800);
    final item = tester.getRect(entry('Inbox').first);
    expect(item.right, 800 - 12);
    expect(item.left, sidebar.left + 1 + 12);
    expect(
      tester.getCenter(find.byIcon(Icons.inbox)).dx,
      greaterThan(tester.getCenter(find.text('Inbox')).dx),
    );
  });

  testWidgets('its own style wins over the theme, and the theme over the '
      'tokens', (tester) async {
    Future<(Color?, double, Color?)> look([
      List<RefractionComponentStyle<dynamic>> themed = const [],
      RefractionSidebarStyle? own,
    ]) async {
      await tester.pumpWidget(app(themed: themed, style: own));
      await tester.pumpAndSettle();
      final box = tester.widget<AnimatedContainer>(
        find
            .descendant(
              of: find.byType(RefractionSidebar),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      return (
        (box.decoration! as BoxDecoration).color,
        tester.getSize(entry('Drafts').first).height,
        text(tester, 'Drafts'),
      );
    }

    expect(await look(), (
      colors.background,
      44.0,
      colors.foreground.withValues(alpha: 0.7),
    ));
    const themed = <RefractionComponentStyle<dynamic>>[
      RefractionNavStyle(foreground: Color(0xFF112233)),
      RefractionSidebarStyle(background: Color(0xFFEEEEEE), itemHeight: 50),
    ];
    expect(await look(themed), (
      const Color(0xFFEEEEEE),
      50.0,
      const Color(0xFF112233),
    ));
    expect(
      await look(
        themed,
        const RefractionSidebarStyle(
          entry: RefractionNavStyle(foreground: Color(0xFF445566)),
          itemHeight: 60,
        ),
      ),
      (const Color(0xFFEEEEEE), 60.0, const Color(0xFF445566)),
    );
  });

  testWidgets('it has the colors that a theme has for a sidebar', (
    tester,
  ) async {
    const page = Color(0xFF101418);
    const ink = Color(0xFFE8EAED);
    const chosen = Color(0xFF20405F);
    const chosenInk = Color(0xFFD0E4FF);
    const line = Color(0xFF30363C);
    await tester.pumpWidget(
      themed(
        const RefractionSidebar(sections: _sections, currentPath: '/inbox'),
        theme: RefractionThemeData.minimalLight().copyWith(
          colors:
              colors.copyWith(
                    sidebarBackground: page,
                    sidebarForeground: ink,
                    sidebarAccent: chosen,
                    sidebarAccentForeground: chosenInk,
                    sidebarBorder: line,
                  )
                  as RefractionColors,
        ),
      ),
    );
    final box =
        tester
                .widget<AnimatedContainer>(
                  find
                      .descendant(
                        of: find.byType(RefractionSidebar),
                        matching: find.byType(AnimatedContainer),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;
    expect(box.color, page);
    expect((box.border! as BorderDirectional).end.color, line);
    expect(text(tester, 'Drafts'), ink.withValues(alpha: 0.7));
    expect(fill(tester, 'Inbox').color, chosen);
    expect(text(tester, 'Inbox'), chosenInk);
  });

  testWidgets(
    'a screen reader gets a navigation with headings, lists and links '
    'with their addresses',
    (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(onNavigate: (_) {}));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Sidebar')).role,
        SemanticsRole.navigation,
      );
      final heading = tester.getSemantics(find.text('MAIL')).getSemanticsData();
      expect(heading.label, 'Mail');
      expect(heading.headingLevel, 3);
      final link = tester.getSemantics(find.text('Drafts'));
      expect(link.getSemanticsData().linkUrl, Uri.parse('/drafts'));
      // The overlay of its tooltip may be a node without a role in between.
      var item = link.parent!;
      while (item.role == SemanticsRole.none && item.parent != null) {
        item = item.parent!;
      }
      expect(item.role, SemanticsRole.listItem);
      expect(item.parent!.role, SemanticsRole.list);
      handle.dispose();
    },
  );

  testWidgets('two entries may lead to one address', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionSidebar(
          sections: [
            SidebarSection(
              items: [
                SidebarItem(label: 'Home', href: '/'),
                SidebarItem(label: 'Start', href: '/'),
              ],
            ),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Start'), findsOneWidget);
  });

  testWidgets('a narrow window has no room for it beside the page, a drawer '
      'has', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app());
    expect(find.text('Inbox'), findsNothing);
    expect(tester.getSize(find.byType(RefractionSidebar)).width, 0);
    await tester.pumpWidget(
      themed(const Drawer(child: RefractionSidebar(sections: _sections))),
    );
    expect(find.text('Inbox'), findsOneWidget);
  });

  testWidgets('the lines of a wrapped label are 20 apart', (tester) async {
    await tester.pumpWidget(app());
    final style = tester
        .widget<Text>(find.textContaining('everything that may interrupt'))
        .style!;
    expect(style.height! * style.fontSize!, 20);
  });

  testWidgets('it has a name, and can have another', (tester) async {
    await tester.pumpWidget(app());
    expect(find.bySemanticsLabel('Sidebar'), findsOneWidget);
    await tester.pumpWidget(
      themed(
        const RefractionSidebar(sections: _sections, semanticLabel: 'Folders'),
      ),
    );
    expect(find.bySemanticsLabel('Folders'), findsOneWidget);
  });

  testWidgets('an item is lower for a mouse than for a finger', (tester) async {
    for (final (platform, height) in [
      (TargetPlatform.macOS, 36.0),
      (TargetPlatform.iOS, 44.0),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(platform),
          theme: ThemeData(platform: platform),
          home: RefractionTheme(
            data: RefractionThemeData.minimalLight(),
            child: const RefractionSidebar(sections: _sections),
          ),
        ),
      );
      expect(tester.getSize(entry('Drafts').first).height, height);
    }
  });

  testWidgets('its style sets the size of the icons', (tester) async {
    await tester.pumpWidget(
      app(style: const RefractionSidebarStyle(iconSize: 16)),
    );
    expect(tester.getSize(find.byIcon(Icons.inbox)).height, 16);
  });

  testWidgets('who does not have the role sees neither the item nor a section '
      'without items', (tester) async {
    Widget sidebar(List<String> roles) => themed(
      RefractionSidebar(
        userRoles: roles,
        sections: const [
          SidebarSection(
            title: 'Mail',
            items: [
              SidebarItem(
                label: 'Inbox',
                href: '/inbox',
                children: [
                  SidebarItem(
                    label: 'Rules',
                    href: '/inbox/rules',
                    roles: ['admin'],
                  ),
                ],
              ),
            ],
          ),
          SidebarSection(
            title: 'Admin',
            items: [
              SidebarItem(
                label: 'Members',
                href: '/members',
                roles: ['admin', 'owner'],
              ),
            ],
          ),
        ],
      ),
    );
    await tester.pumpWidget(sidebar(const []));
    expect(find.text('Inbox'), findsOneWidget);
    expect(findLineIcon(RefractionIcons.chevronDown), findsNothing);
    expect(find.text('Members'), findsNothing);
    expect(find.text('ADMIN'), findsNothing);
    await tester.pumpWidget(sidebar(const ['owner']));
    expect(find.text('Members'), findsOneWidget);
    expect(findLineIcon(RefractionIcons.chevronDown), findsNothing);
    await tester.pumpWidget(sidebar(const ['admin']));
    expect(findLineIcon(RefractionIcons.chevronDown), findsOneWidget);
  });

  group('an item with items below it', () {
    Widget sidebar(
      String path, {
      bool collapsed = false,
      TextDirection direction = TextDirection.ltr,
    }) => themed(
      direction: direction,
      RefractionSidebar(
        currentPath: path,
        collapsed: collapsed,
        onNavigate: (_) {},
        sections: const [
          SidebarSection(
            items: [
              SidebarItem(
                label: 'Orders',
                href: '/orders',
                icon: Icon(Icons.receipt),
                children: [
                  SidebarItem(label: 'Open', href: '/orders/open'),
                  SidebarItem(label: 'Late', href: '/orders/open/late'),
                ],
              ),
              SidebarItem(label: 'Home', href: '/'),
            ],
          ),
        ],
      ),
    );
    final button = findLineIcon(RefractionIcons.chevronDown);
    FontWeight? weight(WidgetTester tester, String label) =>
        tester.widget<Text>(find.text(label)).style!.fontWeight;

    testWidgets('shows them behind a button that says so', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(sidebar('/'));
      expect(find.text('Open'), findsNothing);
      expect(
        tester.getSemantics(button),
        isSemantics(label: 'Orders', isButton: true, isExpanded: false),
      );
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text('Open'), findsOneWidget);
      expect(tester.getSemantics(button), isSemantics(isExpanded: true));
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text('Open'), findsNothing);
      handle.dispose();
    });

    testWidgets('shows them by itself while the page is one of them', (
      tester,
    ) async {
      await tester.pumpWidget(sidebar('/'));
      await tester.pumpWidget(sidebar('/orders/open/late/7'));
      await tester.pumpAndSettle();
      // Of two that fit, the closest has the fill.
      expect(fill(tester, 'Late').color, colors.accent);
      expect(fill(tester, 'Open').color!.a, 0);
      // The one above has the weight only.
      expect(fill(tester, 'Orders').color!.a, 0);
      expect(weight(tester, 'Orders'), FontWeight.w600);
      expect(text(tester, 'Orders'), colors.foreground);
      // Until the reader hides them.
      await tester.tap(button);
      await tester.pumpWidget(sidebar('/orders/open/late/8'));
      expect(find.text('Late'), findsNothing);
    });

    testWidgets('is the current one on its own page', (tester) async {
      await tester.pumpWidget(sidebar('/orders'));
      expect(fill(tester, 'Orders').color, colors.accent);
      expect(find.text('Open'), findsOneWidget);
    });

    testWidgets('with icons only it stands for them', (tester) async {
      await tester.pumpWidget(sidebar('/orders/open', collapsed: true));
      expect(button, findsNothing);
      expect(
        (tester
                    .widget<AnimatedContainer>(
                      find
                          .ancestor(
                            of: find.byIcon(Icons.receipt),
                            matching: find.byType(AnimatedContainer),
                          )
                          .first,
                    )
                    .decoration!
                as BoxDecoration)
            .color,
        colors.accent,
      );
    });

    for (final direction in TextDirection.values) {
      testWidgets('their words start where its words do: ${direction.name}', (
        tester,
      ) async {
        await tester.pumpWidget(sidebar('/orders', direction: direction));
        final parent = tester.getRect(find.text('Orders'));
        final child = tester.getRect(find.text('Open'));
        if (direction == TextDirection.ltr) {
          expect(child.left, parent.left);
        } else {
          expect(child.right, parent.right);
        }
        expect(tester.takeException(), isNull);
      });
    }
  });

  test('a style that is merged keeps what it says itself', () {
    const mine = RefractionSidebarStyle(
      gap: 1,
      titleStyle: TextStyle(fontSize: 10),
    );
    const theirs = RefractionSidebarStyle(
      gap: 2,
      borderWidth: 0,
      titleStyle: TextStyle(fontSize: 20, letterSpacing: 0),
    );
    final merged = mine.merge(theirs);
    expect(merged.gap, 1);
    expect(merged.borderWidth, 0);
    expect(merged.titleStyle!.fontSize, 10);
    expect(merged.titleStyle!.letterSpacing, 0);
    expect(mine.merge(null), same(mine));
  });

  expectReadableInEveryTheme(
    'a sidebar',
    () => SizedBox(
      height: 400,
      child: Row(
        children: [
          for (final collapsed in [false, true])
            RefractionSidebar(
              sections: _sections,
              currentPath: '/inbox',
              collapsed: collapsed,
              onNavigate: (_) {},
            ),
        ],
      ),
    ),
  );
}
