import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/choice_mark.dart';
import 'package:refraction_ui/src/theme/hsl_color.dart';

import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  const colours = ['neutral', 'primary', 'destructive'];

  List<RefractionSwatchOption<String>> options(RefractionColors colors) => [
    RefractionSwatchOption(
      value: 'neutral',
      label: 'Neutral',
      color: colors.mutedForeground,
    ),
    RefractionSwatchOption(
      value: 'primary',
      label: 'Primary',
      color: colors.primary,
    ),
    RefractionSwatchOption(
      value: 'destructive',
      label: 'Destructive',
      color: colors.destructive,
    ),
  ];

  /// A picker that keeps what was chosen, as an app does.
  Widget picker({
    String value = 'primary',
    bool disabled = false,
    int count = 3,
    TextDirection direction = TextDirection.ltr,
    List<String>? chosen,
  }) {
    var current = value;
    final theme = RefractionThemeData.minimalLight();
    return MaterialApp(
      home: Directionality(
        textDirection: direction,
        child: RefractionTheme(
          data: theme,
          child: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => RefractionSwatchPicker<String>(
                label: 'Label colour',
                value: current,
                disabled: disabled,
                options: options(theme.colors).take(count).toList(),
                onChanged: (next) {
                  chosen?.add(next);
                  setState(() => current = next);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  SemanticsNode node(WidgetTester tester, String label) =>
      tester.getSemantics(find.bySemanticsLabel(label));

  bool isChecked(WidgetTester tester, String label) => isSemantics(
    isChecked: true,
  ).matches(node(tester, label), <dynamic, dynamic>{});

  String chosenOf(WidgetTester tester) =>
      colours.firstWhere((colour) => isChecked(tester, _labelOf(colour)));

  testWidgets('names the group and each colour, and says which is chosen', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(picker());

    expect(node(tester, 'Label colour').role, SemanticsRole.radioGroup);
    expect(isChecked(tester, 'Primary'), isTrue);
    expect(isChecked(tester, 'Neutral'), isFalse);
    expect(
      node(tester, 'Neutral'),
      isSemantics(isInMutuallyExclusiveGroup: true, isEnabled: true),
    );
    // Only the chosen swatch carries the tick.
    expect(ticks(tester), hasLength(1));
    expect(find.byTooltip('Destructive'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('reports the colour a person taps', (tester) async {
    final handle = tester.ensureSemantics();
    final chosen = <String>[];
    await tester.pumpWidget(picker(chosen: chosen));

    await tester.tap(find.byTooltip('Destructive'));
    await tester.pump();
    expect(chosen, ['destructive']);
    expect(chosenOf(tester), 'destructive');

    // Tapping the chosen colour again reports nothing.
    await tester.tap(find.byTooltip('Destructive'));
    await tester.pump();
    expect(chosen, ['destructive']);
    handle.dispose();
  });

  testWidgets('shows the first colour as chosen when none has the value', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final chosen = <String>[];
    await tester.pumpWidget(picker(value: 'gone', chosen: chosen));
    expect(chosenOf(tester), 'neutral');

    // Choosing it makes the value real.
    await tester.tap(find.byTooltip('Neutral'));
    await tester.pump();
    expect(chosen, ['neutral']);
    handle.dispose();
  });

  testWidgets('moves the choice with the arrow keys, around both ends', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final chosen = <String>[];
    await tester.pumpWidget(picker(chosen: chosen));

    // Tab reaches the chosen swatch, not the first one.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(node(tester, 'Primary'), isSemantics(isFocused: true));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(chosen, ['destructive', 'neutral', 'destructive', 'primary']);
    expect(node(tester, 'Primary'), isSemantics(isFocused: true));
    handle.dispose();
  });

  testWidgets('moves the way an arrow points where text runs right to left', (
    tester,
  ) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      picker(direction: TextDirection.rtl, chosen: chosen),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(chosen, ['neutral']);
  });

  testWidgets('chooses the focused colour with the space bar', (tester) async {
    final chosen = <String>[];
    await tester.pumpWidget(picker(value: 'gone', chosen: chosen));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(chosen, ['neutral']);
  });

  testWidgets('rings the swatch the keyboard is on', (tester) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    final colors = RefractionThemeData.minimalLight().colors;
    await tester.pumpWidget(picker());

    Color? focusOf(String label) {
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byTooltip(label),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      return ((box.decoration as BoxDecoration).border as Border?)?.top.color;
    }

    expect(ringOf(tester, 'Primary'), colors.foreground);
    expect(focusOf('Primary'), isNull);
    expect(ringOf(tester, 'Neutral'), Colors.transparent);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focusOf('Primary'), colors.ring);
    // The ring that says which is chosen stays.
    expect(ringOf(tester, 'Primary'), colors.foreground);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(focusOf('Destructive'), colors.ring);
    expect(focusOf('Primary'), isNull);
    expect(ringOf(tester, 'Primary'), Colors.transparent);
  });

  testWidgets('offers nothing to choose when disabled', (tester) async {
    final handle = tester.ensureSemantics();
    final chosen = <String>[];
    await tester.pumpWidget(picker(disabled: true, chosen: chosen));

    await tester.tap(find.byTooltip('Destructive'));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(chosen, isEmpty);
    expect(
      node(tester, 'Destructive'),
      isSemantics(hasEnabledState: true, isEnabled: false),
    );
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.5);
    handle.dispose();
  });

  testWidgets('goes to the ends with Home and End', (tester) async {
    final chosen = <String>[];
    await tester.pumpWidget(picker(chosen: chosen));
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.end);
    await press(tester, LogicalKeyboardKey.home);
    expect(chosen, ['destructive', 'neutral']);
  });

  testWidgets('takes a finger beside a swatch, as the nearest one', (
    tester,
  ) async {
    final chosen = <String>[];
    await tester.pumpWidget(picker(chosen: chosen));
    // There are 12 pixels between the two.
    final swatch = tester.getRect(find.byTooltip('Destructive'));
    await tester.tapAt(swatch.centerLeft - const Offset(5, 0));
    expect(chosen, ['destructive']);
    await tester.pump();
    await tester.tapAt(swatch.centerLeft - const Offset(7, 0));
    expect(chosen, ['destructive', 'primary']);
  });

  testWidgets('has the name of its field', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        RefractionField(
          label: 'Colour of the label',
          child: RefractionSwatchPicker<int>(
            label: 'Colour',
            value: 1,
            onChanged: (_) {},
            options: const [
              RefractionSwatchOption(
                value: 1,
                label: 'Teal',
                color: Colors.teal,
              ),
            ],
          ),
        ),
      ),
    );
    expect(node(tester, 'Colour of the label').role, SemanticsRole.radioGroup);
    handle.dispose();
  });

  testWidgets('follows a list of colours that grows and shrinks', (
    tester,
  ) async {
    await tester.pumpWidget(picker(count: 3));
    expect(find.bySubtype<Tooltip>(), findsNWidgets(3));

    await tester.pumpWidget(picker(count: 1));
    expect(find.bySubtype<Tooltip>(), findsNWidgets(1));

    await tester.pumpWidget(picker(count: 3));
    expect(find.bySubtype<Tooltip>(), findsNWidgets(3));
  });

  expectReadableInEveryTheme(
    'a swatch picker under its label',
    () => Column(
      children: [
        const Text('Label colour'),
        RefractionSwatchPicker<int>(
          label: 'Label colour',
          value: 1,
          onChanged: (_) {},
          options: const [
            RefractionSwatchOption(
              value: 1,
              label: 'Teal',
              color: Color(0xFF0D9488),
            ),
            RefractionSwatchOption(
              value: 2,
              label: 'Amber',
              color: Color(0xFFF59E0B),
            ),
          ],
        ),
      ],
    ),
  );

  testWidgets('the tick is seen on every colour, in every theme', (
    tester,
  ) async {
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      for (final fill in [
        Colors.white,
        Colors.black,
        Colors.yellow,
        Colors.grey,
        data.colors.background,
        data.colors.primary,
      ]) {
        await tester.pumpWidget(
          themed(
            RefractionSwatchPicker<int>(
              label: 'Colour',
              value: 1,
              onChanged: (_) {},
              options: [
                RefractionSwatchOption(value: 1, label: 'It', color: fill),
              ],
            ),
            theme: data,
          ),
        );
        final tick = ticks(tester).single.color;
        final edge = Color.alphaBlend(edges(tester).single.color, fill);
        // Whatever the swatch, the edge sets the tick apart.
        expect(
          ColorMath.contrast(tick, edge),
          greaterThanOrEqualTo(3),
          reason: '$name, $fill',
        );
      }
    }
  });

  testWidgets('rings take no room, and swatches stand as on the web', (
    tester,
  ) async {
    await tester.pumpWidget(themed(picker()));
    final first = tester.getRect(find.byTooltip('Neutral'));
    final group = tester.getRect(find.byType(RefractionSwatchPicker<String>));
    expect(first.size, const Size(28, 28));
    expect(first.topLeft, group.topLeft);
    expect(tester.getRect(find.byTooltip('Primary')).left - first.right, 12);
  });

  testWidgets('the tick is the colour of the page, with a darker edge', (
    tester,
  ) async {
    final colors = RefractionThemeData.minimalLight().colors;
    await tester.pumpWidget(picker());
    expect(ticks(tester).single.color, colors.background);
    expect(ticks(tester).single.width, 3);
    expect(
      edges(tester).single.color,
      colors.foreground.withValues(alpha: 0.7),
    );
    expect(edges(tester).single.width, 5.5);
  });

  testWidgets('the name of a colour shows only after the pointer rests', (
    tester,
  ) async {
    await tester.pumpWidget(picker());
    await hover(tester, find.byTooltip('Neutral'));
    // The hover itself has let 400 ms pass.
    expect(find.text('Neutral'), findsNothing);
    await tester.pump(const Duration(milliseconds: 200));
    // The bubble and its words are both text widgets.
    expect(find.text('Neutral'), findsWidgets);
  });

  testWidgets('answers the pointer with a ring', (tester) async {
    await tester.pumpWidget(picker());
    Color line() => ringOf(tester, 'Neutral');
    expect(line(), Colors.transparent);
    await hover(tester, find.byTooltip('Neutral'));
    expect(line(), isNot(Colors.transparent));
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionSwatchPickerStyle(
          ringColor: brand,
          size: 40,
          borderRadius: BorderRadius.zero,
          duration: Duration(seconds: 1),
          disabledOpacity: 0.3,
        ),
      ],
    );
    Widget one(RefractionSwatchPickerStyle? style) =>
        RefractionSwatchPicker<int>(
          label: 'Colour',
          value: 1,
          disabled: true,
          onChanged: (_) {},
          style: style,
          options: const [
            RefractionSwatchOption(value: 1, label: 'Teal', color: Colors.teal),
          ],
        );
    Color ringColor() => ringOf(tester, 'Teal');

    await tester.pumpWidget(themed(one(null), theme: data));
    expect(ringColor(), brand);
    expect(look(drawnBox(tester)).borderRadius, BorderRadius.zero);
    expect(drawnBox(tester).duration, const Duration(seconds: 1));
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.3);
    expect(tester.getSize(find.byTooltip('Teal')), const Size(40, 40));

    await tester.pumpWidget(
      themed(
        one(const RefractionSwatchPickerStyle(ringColor: own)),
        theme: data,
      ),
    );
    expect(ringColor(), own);
    expect(tester.getSize(find.byTooltip('Teal')), const Size(40, 40));

    await tester.pumpWidget(themed(one(null)));
    expect(ringColor(), RefractionThemeData.minimalLight().colors.foreground);
  });
}

/// The ring around the swatch with [label].
Color ringOf(WidgetTester tester, String label) => ring(
  tester.widget(
    find.descendant(
      of: find.byTooltip(label),
      matching: find.byType(AnimatedContainer),
    ),
  ),
)!.color;

/// Every tick that is drawn.
Iterable<TickPainter> ticks(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((paint) => paint.foregroundPainter)
    .whereType();

/// The edges under the ticks.
Iterable<TickPainter> edges(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((paint) => paint.painter)
    .whereType();

String _labelOf(String colour) =>
    '${colour[0].toUpperCase()}${colour.substring(1)}';
