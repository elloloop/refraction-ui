import 'dart:ui' show Tristate;

import 'package:example/widgetbook.directories.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// Goes with Tab through every example of the catalogue. What has the focus
/// must say what it is: a name in one place and the focus in another leaves
/// someone with a screen reader on a control that says nothing.
void main() {
  void visit(WidgetbookNode node, String path) {
    if (node is WidgetbookUseCase) {
      for (final size in const [Size(1000, 1200), Size(390, 700)]) {
        testWidgets('$path / ${node.name}, ${size.width.round()} wide', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            MaterialApp(
              home: RefractionTheme(
                data: RefractionThemeData.light(),
                child: Scaffold(body: Builder(builder: node.builder)),
              ),
            ),
          );
          await tester.pump(const Duration(seconds: 1));

          final nameless = <String>{};
          final seen = <FocusNode>{};
          for (var stop = 0; stop < 60; stop++) {
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pump();
            final focus = FocusManager.instance.primaryFocus;
            if (focus == null || !seen.add(focus)) break;
            for (final node in _focused(tester)) {
              final data = node.getSemanticsData();
              final said = [data.label, data.value, data.hint, data.tooltip];
              if (said.every((text) => text.trim().isEmpty)) {
                nameless.add(
                  '${focus.context?.widget.runtimeType} at ${focus.rect}',
                );
              }
            }
          }
          expect(nameless, isEmpty);
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 10));
          handle.dispose();
        });
      }
      return;
    }
    for (final child in node.children ?? const <WidgetbookNode>[]) {
      visit(child, '$path / ${node.name}');
    }
  }

  for (final node in directories) {
    visit(node, '');
  }
}

List<SemanticsNode> _focused(WidgetTester tester) => find.semantics
    .byPredicate(
      (node) =>
          // A merged node is told with the one it is merged into.
          !node.isMergedIntoParent &&
          node.getSemanticsData().flagsCollection.isFocused == Tristate.isTrue,
    )
    .evaluate()
    .toList();
