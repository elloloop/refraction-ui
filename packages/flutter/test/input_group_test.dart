import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  Widget buildApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: child),
      ),
    );
  }

  group('RefractionInputGroup', () {
    testWidgets('text in a group starts at the padding, with no room for an '
        'outline of its own', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionInputGroup(
            children: [RefractionInput(placeholder: 'Amount')],
          ),
        ),
      );

      expect(
        tester.getTopLeft(find.byType(EditableText)).dx -
            tester.getTopLeft(find.byType(RefractionInputGroup)).dx,
        RefractionThemeData.light().spacingMd,
      );
    });

    testWidgets('the line before a disabled button is as faint as it is', (
      tester,
    ) async {
      final data = RefractionThemeData.light();
      await tester.pumpWidget(
        buildApp(
          const RefractionInputGroup(
            children: [
              RefractionInput(placeholder: 'Code'),
              RefractionInputGroupButton(onPressed: null, child: Text('Apply')),
            ],
          ),
        ),
      );

      final lines = tester
          .widgetList<Container>(
            find.ancestor(
              of: find.byType(RefractionInputGroupButton),
              matching: find.byType(Container),
            ),
          )
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .map((box) => box.border)
          .whereType<BorderDirectional>();
      expect(
        lines.single.start.color.a,
        closeTo(data.colors.input.a * data.disabledOpacity, 0.01),
      );
    });

    testWidgets('horizontal orientation lays children out in an expanded row', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionInputGroup(
            children: [
              RefractionInputGroupAddon(child: Text('\$')),
              RefractionInput(placeholder: 'Amount'),
            ],
          ),
        ),
      );

      expect(find.text('\$'), findsOneWidget);
      expect(find.text('Amount'), findsOneWidget);

      final rows = tester.widgetList<Row>(
        find.descendant(
          of: find.byType(RefractionInputGroup),
          matching: find.byType(Row),
        ),
      );
      final groupRow = rows.singleWhere(
        (row) =>
            row.children.length == 2 &&
            row.children.every((child) => child is Expanded),
      );
      expect(groupRow.children.length, 2);
    });

    testWidgets('vertical orientation stacks children in a column', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionInputGroup(
            orientation: RefractionInputGroupOrientation.vertical,
            children: [Text('First'), Text('Second')],
          ),
        ),
      );

      final column = tester.widget<Column>(
        find.descendant(
          of: find.byType(RefractionInputGroup),
          matching: find.byType(Column),
        ),
      );
      expect(column.children.length, 2);
    });

    testWidgets('addon paints the muted token surface', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(const RefractionInputGroupAddon(child: Text('kg'))),
      );

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(RefractionInputGroupAddon),
          matching: find.byType(Container),
        ),
      );
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, RefractionThemeData.light().colors.muted);
    });
  });

  testWidgets('the line between two parts takes room of its own', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        const RefractionInputGroup(
          children: [
            RefractionInputGroupAddon(child: Text('USD')),
            RefractionInput(placeholder: 'Amount'),
          ],
        ),
      ),
    );
    final addon = tester.getRect(find.byType(RefractionInputGroupAddon));
    final input = tester.getRect(find.byType(RefractionInput));
    expect(input.left - addon.right, closeTo(1, 0.01));
  });
}
