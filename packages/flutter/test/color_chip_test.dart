import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'line_icon_find.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance() + 0.05, b.computeLuminance() + 0.05);
  return x > y ? x / y : y / x;
}

void main() {
  /// The box of the chip itself; the dot is another one inside it.
  Container box(WidgetTester tester) => tester.widget<Container>(
    find
        .descendant(
          of: find.byType(RefractionColorChip),
          matching: find.byType(Container),
        )
        .first,
  );

  BoxDecoration surface(WidgetTester tester) =>
      box(tester).decoration! as BoxDecoration;

  Color outline(WidgetTester tester) =>
      (surface(tester).border! as Border).top.color;

  /// The ring of the focus, which is around the chip.
  Border? ring(WidgetTester tester) =>
      (tester
                      .widgetList<DecoratedBox>(
                        find.descendant(
                          of: find.byType(RefractionColorChip),
                          matching: find.byType(DecoratedBox),
                        ),
                      )
                      .first
                      .decoration
                  as BoxDecoration)
              .border
          as Border?;

  BoxDecoration dot(WidgetTester tester) =>
      tester
              .widget<Container>(
                find
                    .descendant(
                      of: find.byType(Row),
                      matching: find.byType(Container),
                    )
                    .first,
              )
              .decoration!
          as BoxDecoration;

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
      isSemantics(label: 'Ada, Host', isButton: false, hasTapAction: false),
    );
    expect(findLineIcon(RefractionIcons.edit), findsNothing);
  });

  testWidgets('a blank hint draws nothing', (tester) async {
    await tester.pumpWidget(
      themed(const RefractionColorChip(label: 'Ada', hint: ' ')),
    );
    expect(find.textContaining('·'), findsNothing);
    expect(find.text('Ada'), findsOneWidget);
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
    await tester.tap(find.byType(RefractionColorChip));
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

  testWidgets('a blank name or tooltip is as good as none', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionColorChip(
          label: 'Ada',
          editLabel: ' ',
          editTooltip: ' ',
          onEdit: () {},
        ),
      ),
    );
    expect(tester.getSemantics(node), isSemantics(label: 'Edit Ada', hint: ''));
    await hover(tester, find.text('Ada'));
    expect(find.text('Edit Ada'), findsNothing);
  });

  testWidgets('it is as high as on the web, with onEdit too', (tester) async {
    for (final onEdit in [null, () {}]) {
      await tester.pumpWidget(
        themed(RefractionColorChip(label: 'Ada', onEdit: onEdit)),
      );
      expect(tester.getSize(find.byType(RefractionColorChip)).height, 22);
      expect(
        tester.getTopLeft(find.byType(Row)) -
            tester.getTopLeft(find.byType(RefractionColorChip)),
        const Offset(11, 3),
      );
    }
  });

  testWidgets('a finger can press beside it, and it takes no more room', (
    tester,
  ) async {
    var edits = 0;
    await tester.pumpWidget(
      themed(
        SizedBox(
          height: 80,
          child: Center(
            child: RefractionColorChip(label: 'Ada', onEdit: () => edits++),
          ),
        ),
      ),
    );
    final chip = tester.getRect(find.byType(RefractionColorChip));
    await tester.tapAt(chip.topCenter - const Offset(0, 8));
    expect(edits, 1);
    await tester.tapAt(chip.topCenter - const Offset(0, 16));
    expect(edits, 1);
  });

  testWidgets('the mouse has the same room beside it', (tester) async {
    var edits = 0;
    await tester.pumpWidget(
      themed(
        SizedBox(
          height: 80,
          child: Center(
            child: RefractionColorChip(label: 'Ada', onEdit: () => edits++),
          ),
        ),
      ),
    );
    final chip = tester.getRect(find.byType(RefractionColorChip));
    await tester.tapAt(
      chip.topCenter - const Offset(0, 8),
      kind: PointerDeviceKind.mouse,
    );
    expect(edits, 1);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('a number that is no category is that of the label', (
    tester,
  ) async {
    Future<List<Color?>> painted(RefractionColorChip chip) async {
      await tester.pumpWidget(themed(chip));
      expect(tester.takeException(), isNull);
      return [
        for (final box in tester.widgetList<Container>(
          find.descendant(
            of: find.byType(RefractionColorChip),
            matching: find.byType(Container),
          ),
        ))
          (box.decoration! as BoxDecoration).color,
      ];
    }

    final own = await painted(const RefractionColorChip(label: 'Ada'));
    for (final number in [0, 9, -1]) {
      expect(
        await painted(
          RefractionColorChip(label: 'Ada', dot: number, wash: number),
        ),
        own,
      );
    }
  });

  testWidgets('the outline and the pencil answer the pointer', (tester) async {
    await tester.pumpWidget(
      themed(RefractionColorChip(label: 'Ada', dot: 2, onEdit: () {})),
    );
    final text = RefractionCategoryColors.of(
      tester.element(find.text('Ada')),
      2,
    ).foreground;
    double pencil() =>
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

    expect(outline(tester), Colors.transparent);
    expect(pencil(), 0.7);

    await hover(tester, find.text('Ada'));
    expect(outline(tester), text.withValues(alpha: 0.4));
    expect(pencil(), 1);
  });

  testWidgets('the ring of the focus stands outside, and the outline stays', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(RefractionColorChip(label: 'Ada', onEdit: () {})),
    );
    expect(ring(tester), isNull);
    final size = tester.getSize(find.byType(RefractionColorChip));

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final line = ring(tester)!.top;
    expect(line.width, 2);
    expect(line.strokeAlign, greaterThan(BorderSide.strokeAlignOutside));
    expect(outline(tester), Colors.transparent);
    expect(tester.getSize(find.byType(RefractionColorChip)), size);
  });

  testWidgets('with less motion it changes at once', (tester) async {
    Duration duration() =>
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).duration;
    final chip = RefractionColorChip(label: 'Ada', onEdit: () {});
    await tester.pumpWidget(themed(chip));
    expect(duration(), isNot(Duration.zero));
    await tester.pumpWidget(
      themed(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: chip,
        ),
      ),
    );
    expect(duration(), Duration.zero);
  });

  testWidgets('the hint is cut short before the label', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionColorChip(label: 'Ada Lovelace', hint: 'Host of it'),
        width: 260,
      ),
    );
    final words = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.textContaining('Ada Lovelace'),
        matching: find.byType(RichText),
      ),
    );
    expect(words.didExceedMaxLines, isTrue);
    expect(
      words
          .getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 12),
          )
          .single
          .right,
      lessThan(words.size.width),
      reason: 'the whole label is there',
    );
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
          RefractionColorChip(label: 'Category $i', dot: i),
          RefractionColorChip(label: 'Hint $i', dot: i, hint: 'Host'),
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
    await tester.pumpWidget(
      themed(const RefractionColorChip(label: 'Ada'), theme: theme),
    );
    expect(outline(tester), brand);
    expect(surface(tester).borderRadius, BorderRadius.zero);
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
    expect(outline(tester), own);
    expect(surface(tester).borderRadius, BorderRadius.zero);
  });

  testWidgets('a brand sets the colours of a category and the shape of its '
      'dot', (tester) async {
    const wash = Color(0xFFEEEEFF);
    const words = Color(0xFF111133);
    const mark = Color(0xFF5B3DF5);
    final theme = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionColorChipStyle(
          borderWidth: 2,
          dotBorderRadius: BorderRadius.all(Radius.circular(2)),
          washColors: {1: wash},
          foregroundColors: {1: words},
          dotColors: {1: mark},
        ),
      ],
    );
    await tester.pumpWidget(
      themed(const RefractionColorChip(label: 'Ada', dot: 1), theme: theme),
    );
    expect(surface(tester).color, wash);
    expect((surface(tester).border! as Border).top.width, 2);
    expect(tester.widget<Text>(find.text('Ada')).style?.color, words);
    expect(dot(tester).color, mark);
    expect(dot(tester).shape, BoxShape.rectangle);
    expect(dot(tester).borderRadius, BorderRadius.circular(2));

    // One field of the chip's own keeps the rest of the theme's.
    await tester.pumpWidget(
      themed(
        const RefractionColorChip(
          label: 'Ada',
          dot: 2,
          wash: 1,
          style: RefractionColorChipStyle(dotColors: {2: words}),
        ),
        theme: theme,
      ),
    );
    expect(surface(tester).color, wash);
    expect(dot(tester).color, words);
  });
}
