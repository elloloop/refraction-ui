import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'widget_test_helper.dart';

void main() {
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      themed(
        RefractionDropdownMenu(
          trigger: const Text('Open'),
          items: [
            RefractionDropdownItem(label: 'Edit', onSelected: () {}),
            RefractionDropdownItem(label: 'Copy', onSelected: () {}),
            RefractionDropdownItem(label: 'Delete', onSelected: () {}),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  String? focused() {
    String? label;
    final context = FocusManager.instance.primaryFocus?.context;
    void visit(Element element) {
      if (element.widget case Text(:final data?)) label ??= data;
      element.visitChildren(visit);
    }

    context?.visitChildElements(visit);
    return label;
  }

  testWidgets('the arrows go round the rows', (tester) async {
    await open(tester);
    Future<String?> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pump();
      return focused();
    }

    expect(await press(LogicalKeyboardKey.arrowUp), 'Delete');
    expect(await press(LogicalKeyboardKey.arrowDown), 'Edit');
    expect(await press(LogicalKeyboardKey.arrowDown), 'Copy');
    expect(await press(LogicalKeyboardKey.arrowUp), 'Edit');
    expect(await press(LogicalKeyboardKey.arrowUp), 'Delete');
  });

  testWidgets('a screen reader hears that the rows are a menu', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.role == SemanticsRole.menu,
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('a submenu is named after its row', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionDropdownMenu(
          trigger: const Text('Open'),
          items: [
            RefractionDropdownSubmenu(
              label: 'More',
              children: [
                RefractionDropdownItem(label: 'Archive', onSelected: () {}),
              ],
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.role == SemanticsRole.menu &&
            widget.properties.label == 'More',
      ),
      findsOneWidget,
    );
  });
}
