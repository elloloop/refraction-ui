import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance() + 0.05, b.computeLuminance() + 0.05);
  return x > y ? x / y : y / x;
}

void main() {
  /// What a screen reader gets for the whole chip.
  final node = find.descendant(
    of: find.byType(RefractionColorChip),
    matching: find.byType(MergeSemantics),
  );

  group('categories', () {
    test('a key has the same one here and on the web', () {
      // The numbers that the web package gives.
      expect(
        [
          for (final key in ['', 'Ada Lovelace', 'Grace Hopper', 'キー', '😀'])
            RefractionCategoryColors.categoryFor(key),
        ],
        [6, 7, 4, 5, 1],
      );
    });

    testWidgets('can be read on light and on dark themes', (tester) async {
      for (final theme in [
        RefractionThemeData.light(),
        RefractionThemeData.dark(),
      ]) {
        await tester.pumpWidget(themed(const SizedBox(), theme: theme));
        final context = tester.element(find.byType(SizedBox).last);
        for (var i = 1; i <= RefractionCategoryColors.count; i++) {
          final colors = RefractionCategoryColors.of(context, i);
          expect(
            _contrast(colors.foreground, colors.wash),
            greaterThanOrEqualTo(4.5),
          );
          expect(_contrast(colors.dot, colors.wash), greaterThanOrEqualTo(3));
        }
        expect(() => RefractionCategoryColors.of(context, 9), throwsRangeError);
      }
    });
  });

  testWidgets('without onEdit it is only text', (tester) async {
    await tester.pumpWidget(
      themed(const RefractionColorChip(label: 'Ada', hint: 'Host')),
    );
    expect(
      tester.getSemantics(node),
      isSemantics(label: 'Ada\nHost', isButton: false, hasTapAction: false),
    );
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
  });

  testWidgets('a blank hint draws nothing', (tester) async {
    await tester.pumpWidget(
      themed(const RefractionColorChip(label: 'Ada', hint: ' ')),
    );
    expect(find.text('·'), findsNothing);
  });

  testWidgets('with onEdit the whole chip is one button', (tester) async {
    var edits = 0;
    await tester.pumpWidget(
      themed(
        RefractionColorChip(
          label: 'Ada',
          dot: 2,
          wash: 3,
          hint: 'Host',
          onEdit: () => edits++,
        ),
      ),
    );
    expect(
      tester.getSemantics(node),
      isSemantics(
        label: 'Edit Ada',
        hint: 'Host',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(tester.getSize(node).height, 44);
    await tester.tap(find.text('Ada'));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.text('Edit Ada'), findsOneWidget, reason: 'the tooltip');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(edits, 2);
  });

  testWidgets('a tooltip of its own is read after the name', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionColorChip(
          label: 'Ada',
          editLabel: 'Rename Ada',
          editTooltip: 'Change the name',
          onEdit: () {},
        ),
      ),
    );
    expect(
      tester.getSemantics(node),
      isSemantics(label: 'Rename Ada', hint: 'Change the name'),
    );
    await hover(tester, find.text('Ada'));
    expect(find.text('Change the name'), findsOneWidget);
  });

  testWidgets('an empty tooltip turns it off', (tester) async {
    await tester.pumpWidget(
      themed(RefractionColorChip(label: 'Ada', editTooltip: '', onEdit: () {})),
    );
    await hover(tester, find.text('Ada'));
    expect(find.text('Edit Ada'), findsNothing);
  });

  testWidgets('a long label is cut short', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionColorChip(
          label: 'Ada ' * 20,
          hint: 'Host ' * 9,
          onEdit: () {},
        ),
        width: 160,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  expectReadableInEveryTheme(
    'every chip',
    () => Wrap(
      spacing: 8,
      children: [
        for (var i = 1; i <= RefractionCategoryColors.count; i++) ...[
          RefractionColorChip(label: 'Category $i', dot: i, hint: 'Host'),
          RefractionColorChip(label: 'Edit $i', dot: i, onEdit: () {}),
        ],
      ],
    ),
  );

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final theme = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionColorChipStyle(
          borderColor: brand,
          borderRadius: BorderRadius.zero,
          textStyle: TextStyle(fontSize: 15),
        ),
      ],
    );
    BoxDecoration outline() =>
        tester
                .widgetList<Container>(find.byType(Container))
                .firstWhere((box) => box.foregroundDecoration != null)
                .foregroundDecoration!
            as BoxDecoration;

    await tester.pumpWidget(
      themed(const RefractionColorChip(label: 'Ada'), theme: theme),
    );
    expect(outline().border, Border.all(color: brand));
    expect(outline().borderRadius, BorderRadius.zero);
    expect(tester.widget<Text>(find.text('Ada')).style?.fontSize, 15);

    await tester.pumpWidget(
      themed(
        const RefractionColorChip(
          label: 'Ada',
          style: RefractionColorChipStyle(borderColor: own),
        ),
        theme: theme,
      ),
    );
    expect(outline().border, Border.all(color: own));
    expect(outline().borderRadius, BorderRadius.zero);
  });
}
