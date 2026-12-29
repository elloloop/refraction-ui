import 'package:flutter/services.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/menu_look.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

/// A row whose words were found by a search.
class _Found extends StatelessWidget {
  const _Found({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) => MenuRow(
    active: active,
    child: RefractionHighlightText(
      'Open recent',
      terms: const ['open'],
      markStyle: MenuLook.of(context).matchStyle(active: active),
    ),
  );
}

void main() {
  expectReadableInEveryTheme(
    'every row of a menu',
    () => Builder(
      builder: (context) => Container(
        width: 320,
        decoration: MenuLook.of(context).surface(),
        padding: MenuLook.of(context).padding,
        child: const Column(
          children: [
            MenuHeading('This project'),
            MenuRow(
              icon: Icon(Icons.edit),
              shortcut: 'Ctrl+R',
              child: Text('Rename'),
            ),
            MenuRow(active: true, shortcut: 'Ctrl+C', child: Text('Copy')),
            MenuSeparator(),
            MenuRow(destructive: true, shortcut: 'Del', child: Text('Remove')),
            MenuRow(
              destructive: true,
              active: true,
              shortcut: 'Ctrl+D',
              child: Text('Delete'),
            ),
            _Found(active: false),
            _Found(active: true),
            MenuEmpty('No results found.'),
          ],
        ),
      ),
    ),
  );

  testWidgets('a row shares the centre of its corners with the surface', (
    tester,
  ) async {
    late MenuLook look;
    await tester.pumpWidget(
      themed(
        Builder(
          builder: (context) {
            look = MenuLook.of(context);
            return const MenuRow(child: Text('Rename'));
          },
        ),
      ),
    );
    expect(
      look.itemBorderRadius.topLeft.x,
      look.borderRadius.topLeft.x - look.padding.left,
    );
    expect(tester.getSize(find.byType(MenuRow)).height, look.itemHeight);
  });

  Widget menu(List<Widget> rows) => themed(
    MenuAnchor(
      menuChildren: [
        Semantics(
          role: SemanticsRole.menu,
          container: true,
          explicitChildNodes: true,
          label: 'Actions',
          child: Column(mainAxisSize: MainAxisSize.min, children: rows),
        ),
      ],
      builder: (context, controller, _) =>
          TextButton(onPressed: controller.open, child: const Text('Open')),
    ),
  );

  testWidgets('a row is a menu item to a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      menu([
        MenuButtonRow(label: 'Rename', onPressed: () {}),
        MergeSemantics(
          child: Semantics(
            checked: true,
            child: MenuButtonRow(label: 'Wrap lines', onPressed: () {}),
          ),
        ),
        MergeSemantics(
          child: Semantics(
            checked: false,
            inMutuallyExclusiveGroup: true,
            child: MenuButtonRow(label: 'Half', onPressed: () {}),
          ),
        ),
        const MenuButtonRow(label: 'Move', submenu: [Text('Archive')]),
      ]),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    SemanticsRole roleOf(String label) =>
        tester.getSemantics(find.text(label)).getSemanticsData().role;
    expect(roleOf('Rename'), SemanticsRole.menuItem);
    expect(roleOf('Wrap lines'), SemanticsRole.menuItemCheckbox);
    expect(roleOf('Half'), SemanticsRole.menuItemRadio);
    expect(
      tester.getSemantics(find.text('Wrap lines')),
      isSemantics(isChecked: true),
    );
    expect(roleOf('Move'), SemanticsRole.menuItem);
    semantics.dispose();
  });

  testWidgets('a submenu does not open as the focus passes over its row', (
    tester,
  ) async {
    await tester.pumpWidget(
      menu([
        MenuButtonRow(label: 'Rename', onPressed: () {}),
        MenuButtonRow(
          label: 'Move',
          submenu: [MenuButtonRow(label: 'Archive', onPressed: () {})],
        ),
      ]),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    Focus.of(tester.element(find.text('Rename'))).requestFocus();
    await tester.pumpAndSettle();
    await press(LogicalKeyboardKey.arrowDown);
    expect(Focus.of(tester.element(find.text('Move'))).hasPrimaryFocus, isTrue);
    // Past the delay after which a submenu opens under the pointer.
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    expect(find.text('Archive'), findsNothing);
    for (final key in [
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.space,
    ]) {
      await press(key);
      expect(find.text('Archive'), findsOneWidget, reason: key.keyLabel);
      expect(
        Focus.of(tester.element(find.text('Archive'))).hasPrimaryFocus,
        isTrue,
        reason: key.keyLabel,
      );
      await press(LogicalKeyboardKey.arrowLeft);
      expect(find.text('Archive'), findsNothing, reason: key.keyLabel);
    }
  });

  testWidgets('a submenu opens under the pointer', (tester) async {
    await tester.pumpWidget(
      menu([
        const MenuButtonRow(label: 'Move', submenu: [Text('Archive')]),
      ]),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('Move')));
    // Settling would pass the delay by itself while the row's fill fades in.
    await tester.pump(const Duration(milliseconds: 99));
    expect(find.text('Archive'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Archive'), findsOneWidget);
  });

  testWidgets('a row is 20 pixels a line, a heading 16', (tester) async {
    await tester.pumpWidget(
      themed(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MenuHeading('This project'),
            MenuRow(child: Text('Rename')),
          ],
        ),
      ),
    );
    expect(tester.getSize(find.text('This project')).height, 16);
    expect(tester.getSize(find.text('Rename')).height, 20);
  });

  testWidgets('a submenu opens beside its row, either way', (tester) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        Directionality(
          textDirection: direction,
          child: themed(
            direction: direction,
            MenuAnchor(
              menuChildren: const [
                SizedBox(width: 160),
                MenuButtonRow(label: 'Move', submenu: [Text('Archive')]),
              ],
              builder: (context, controller, _) => TextButton(
                onPressed: controller.open,
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Move'));
      await tester.pumpAndSettle();
      final row = tester.getRect(
        find.descendant(
          of: find.byType(MenuRow),
          matching: find.byType(Container),
        ),
      );
      final sub = tester.getRect(
        find
            .ancestor(of: find.text('Archive'), matching: find.byType(Material))
            .first,
      );
      // The row is drawn inside its margin, which a rect of the box takes in.
      final look = MenuLook.of(tester.element(find.byType(MenuRow)));
      if (direction == TextDirection.ltr) {
        expect(sub.left, row.right - look.rowInset);
      } else {
        expect(sub.right, row.left + look.rowInset);
      }
      expect(sub.top, row.top - look.padding.top);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a separator stops at the borders of the menu', (tester) async {
    await tester.pumpWidget(themed(const MenuSeparator(), width: 200));
    final line = tester.getRect(find.byType(Divider));
    expect(line.width, 198);
    expect(line.height, 1);
  });
}
