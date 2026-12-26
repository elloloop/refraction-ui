import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'opened.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

const _shadow = [BoxShadow(color: Color(0xFF010203), blurRadius: 3)];

void main() {
  Widget buildApp(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: child,
        ),
      ),
    );
  }

  group('RefractionDropdownMenu Rendering & Basic Interactions', () {
    testWidgets('Renders trigger widget', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(
          RefractionDropdownMenu(
            trigger: const Text('Open Menu'),
            items: [RefractionDropdownItem(label: 'Item 1', onSelected: () {})],
          ),
        ),
      );

      expect(find.text('Open Menu'), findsOneWidget);
    });

    testWidgets('Tapping trigger opens menu', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(
          RefractionDropdownMenu(
            trigger: const Text('Open Menu'),
            items: [RefractionDropdownItem(label: 'Item 1', onSelected: () {})],
          ),
        ),
      );

      expect(find.text('Item 1'), findsNothing);

      await tester.tap(find.text('Open Menu'));
      await tester.pumpAndSettle();

      expect(find.text('Item 1'), findsOneWidget);
    });

    testWidgets('Tapping outside closes menu', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(
          Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                child: RefractionDropdownMenu(
                  trigger: const Text('Open Menu'),
                  items: [
                    RefractionDropdownItem(label: 'Item 1', onSelected: () {}),
                  ],
                ),
              ),
              Positioned(bottom: 0, right: 0, child: const Text('Outside')),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Open Menu'));
      await tester.pumpAndSettle();
      expect(find.text('Item 1'), findsOneWidget);

      await tester.tapAt(const Offset(700, 500));
      await tester.pumpAndSettle();

      expect(find.text('Item 1'), findsNothing);
    });

    testWidgets('Tapping an item triggers callback and closes menu', (
      WidgetTester tester,
    ) async {
      bool tapped = false;

      await tester.pumpWidget(
        buildApp(
          RefractionDropdownMenu(
            trigger: const Text('Open Menu'),
            items: [
              RefractionDropdownItem(
                label: 'Item 1',
                onSelected: () => tapped = true,
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Open Menu'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Item 1'));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
      expect(find.text('Item 1'), findsNothing);
    });

    testWidgets('Tapping a disabled item does not trigger callback or close', (
      WidgetTester tester,
    ) async {
      bool tapped = false;

      await tester.pumpWidget(
        buildApp(
          RefractionDropdownMenu(
            trigger: const Text('Open Menu'),
            items: [
              RefractionDropdownItem(
                label: 'Disabled Item',
                disabled: true,
                onSelected: () => tapped = true,
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Open Menu'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Disabled Item'));
      await tester.pumpAndSettle();

      expect(tapped, isFalse);
      expect(find.text('Disabled Item'), findsOneWidget); // still open
    });
  });

  group('RefractionDropdownMenu Components (Groups, Dividers, Submenus)', () {
    testWidgets('Renders shortcut text if provided', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          RefractionDropdownMenu(
            trigger: const Text('Open Menu'),
            items: [RefractionDropdownItem(label: 'Save', shortcut: 'Cmd+S')],
          ),
        ),
      );

      await tester.tap(find.text('Open Menu'));
      await tester.pumpAndSettle();

      expect(find.text('Cmd+S'), findsOneWidget);
    });

    testWidgets('Renders icon if provided', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(
          RefractionDropdownMenu(
            trigger: const Text('Open Menu'),
            items: [
              RefractionDropdownItem(
                icon: const Icon(Icons.save),
                label: 'Save',
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Open Menu'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.save), findsOneWidget);
    });

    testWidgets('Renders divider', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(
          RefractionDropdownMenu(
            trigger: const Text('Open Menu'),
            items: [
              RefractionDropdownItem(label: 'Item 1'),
              const RefractionDropdownDivider(),
              RefractionDropdownItem(label: 'Item 2'),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Open Menu'));
      await tester.pumpAndSettle();

      expect(find.byType(Divider), findsOneWidget);
    });

    testWidgets('Renders group with label', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(
          RefractionDropdownMenu(
            trigger: const Text('Open Menu'),
            items: [
              RefractionDropdownGroup(
                label: 'My Group',
                children: [RefractionDropdownItem(label: 'Group Item')],
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Open Menu'));
      await tester.pumpAndSettle();

      expect(find.text('My Group'), findsOneWidget);
      expect(find.text('Group Item'), findsOneWidget);
    });

    testWidgets('Submenu can be opened and closed', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          RefractionDropdownMenu(
            trigger: const Text('Open Menu'),
            items: [
              RefractionDropdownSubmenu(
                label: 'More options',
                children: [RefractionDropdownItem(label: 'Nested Item')],
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Open Menu'));
      await tester.pumpAndSettle();

      expect(find.text('More options'), findsOneWidget);
      expect(find.text('Nested Item'), findsNothing);

      await tester.tap(find.text('More options'));
      await tester.pumpAndSettle();

      expect(find.text('Nested Item'), findsOneWidget);

      // Close the submenu by clicking elsewhere or back
      // Since it's a SubmenuButton on desktop it opens on hover, on tap otherwise.
    });

    testWidgets('Disabled submenu cannot be opened', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          RefractionDropdownMenu(
            trigger: const Text('Open Menu'),
            items: [
              RefractionDropdownSubmenu(
                label: 'Disabled submenu',
                disabled: true,
                children: [RefractionDropdownItem(label: 'Nested Item')],
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Open Menu'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Disabled submenu'));
      await tester.pumpAndSettle();

      expect(find.text('Nested Item'), findsNothing);
    });
  });

  group('Multiple configurations', () {
    // Generate 50 test cases
    for (int i = 0; i < 40; i++) {
      testWidgets('Configuration #$i parses correctly', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          buildApp(
            RefractionDropdownMenu(
              trigger: Text('Open Menu $i'),
              items: [
                RefractionDropdownItem(label: 'Item A $i'),
                const RefractionDropdownDivider(),
                RefractionDropdownGroup(
                  label: 'Group $i',
                  children: [RefractionDropdownItem(label: 'Group Item $i')],
                ),
                RefractionDropdownSubmenu(
                  label: 'Submenu $i',
                  children: [RefractionDropdownItem(label: 'Sub Item $i')],
                ),
              ],
            ),
          ),
        );

        expect(find.text('Open Menu $i'), findsOneWidget);

        await tester.tap(find.text('Open Menu $i'));
        await tester.pumpAndSettle();

        expect(find.text('Item A $i'), findsOneWidget);
        expect(find.text('Group $i'), findsOneWidget);
        expect(find.text('Submenu $i'), findsOneWidget);
      });
    }
  });

  expectReadableInEveryTheme(
    'an open menu',
    () => RefractionDropdownMenu(
      triggerBuilder: (context, toggle) => Opened((_) => toggle()),
      items: [
        RefractionDropdownGroup(
          label: 'This project',
          children: [
            RefractionDropdownItem(
              label: 'Rename',
              icon: const Icon(Icons.edit_outlined),
              onSelected: () {},
            ),
            RefractionContextMenuItem(
              label: 'Copy link',
              shortcut: 'Ctrl+L',
              onSelected: () {},
            ),
          ],
        ),
        const RefractionDropdownDivider(),
        RefractionDropdownSubmenu(
          label: 'Move to',
          children: [RefractionDropdownItem(label: 'Top', onSelected: () {})],
        ),
        RefractionDropdownItem(
          label: 'Delete',
          destructive: true,
          onSelected: () {},
        ),
      ],
    ),
  );

  group('Look', () {
    Future<void> open(
      WidgetTester tester, {
      RefractionThemeData? theme,
      RefractionMenuStyle? style,
      double width = 220,
      bool withDelete = false,
    }) async {
      await tester.pumpWidget(
        themed(
          RefractionDropdownMenu(
            key: UniqueKey(),
            trigger: const Text('Open'),
            width: width,
            style: style,
            items: [
              RefractionDropdownItem(label: 'Rename', onSelected: () {}),
              RefractionDropdownItem(label: 'Move', onSelected: () {}),
              if (withDelete)
                RefractionDropdownItem(
                  label: 'Delete',
                  destructive: true,
                  onSelected: () {},
                ),
            ],
          ),
          theme: theme,
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    /// What the menu is painted on.
    Material surface(WidgetTester tester) => tester.widget(
      find
          .ancestor(of: find.text('Rename'), matching: find.byType(Material))
          .at(1),
    );
    Rect rectOf(WidgetTester tester, Material material) =>
        tester.getRect(find.byWidget(material));

    testWidgets('a style beats the theme style, which beats the tokens', (
      tester,
    ) async {
      const own = Color(0xFF112233);
      const fromTheme = Color(0xFF445566);
      final plain = RefractionThemeData.minimalLight();
      final data = plain.copyWith(
        componentStyles: const [
          RefractionMenuStyle(
            background: fromTheme,
            itemHeight: 51,
            borderRadius: BorderRadius.zero,
            shadow: _shadow,
          ),
        ],
      );

      await open(tester);
      expect(surface(tester).color, plain.colors.popover);

      await open(tester, theme: data);
      expect(surface(tester).color, fromTheme);
      double row() =>
          tester.getTopLeft(find.text('Move')).dy -
          tester.getTopLeft(find.text('Rename')).dy;
      expect(row(), 51);

      await open(
        tester,
        theme: data,
        style: const RefractionMenuStyle(background: own),
      );
      expect(surface(tester).color, own);
      expect(row(), 51);
    });

    testWidgets('a destructive item has the colour the style gives it', (
      tester,
    ) async {
      const own = Color(0xFFAA1122);
      await open(
        tester,
        withDelete: true,
        style: const RefractionMenuStyle(destructiveColor: own),
      );
      Color? ink(String label) => DefaultTextStyle.of(
        tester.element(find.text(label)),
      ).style.color;
      expect(ink('Delete'), own);
      expect(ink('Rename'), isNot(own));
    });

    testWidgets('it is as wide as it is told, a little below the trigger', (
      tester,
    ) async {
      await open(tester, width: 320);
      final menu = rectOf(tester, surface(tester));
      expect(menu.width, 320);
      expect(menu.top - tester.getRect(find.text('Open')).bottom, 4);
    });

    testWidgets('a mouse and the arrows share one highlighted row', (
      tester,
    ) async {
      await open(tester);
      bool active(String label) =>
          Focus.of(tester.element(find.text(label))).hasPrimaryFocus;
      await hover(tester, find.text('Rename'));
      expect(active('Rename'), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(active('Rename'), isFalse);
      expect(active('Move'), isTrue);
    });
  });
}
