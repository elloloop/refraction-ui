import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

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
    expect(text(tester, 'Drafts'), colors.mutedForeground);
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
    expect(fill(tester, 'Drafts').color, colors.muted);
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
    expect(tester.getSize(find.byType(RefractionSidebar)).width, 72);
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
    expect(tester.getSize(find.byType(RefractionSidebar)).width, 280);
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

    expect(await look(), (colors.card, 44.0, colors.mutedForeground));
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
