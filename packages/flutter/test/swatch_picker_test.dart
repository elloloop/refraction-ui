import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/theme/hsl_color.dart';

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
    expect(find.byIcon(Icons.check), findsOneWidget);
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

    Color ringOf(String label) {
      final ring = tester.widget<Container>(
        find
            .descendant(
              of: find.byTooltip(label),
              matching: find.byType(Container),
            )
            .first,
      );
      return ((ring.decoration! as BoxDecoration).border! as Border).top.color;
    }

    expect(ringOf('Primary'), colors.foreground);
    expect(ringOf('Neutral'), Colors.transparent);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(ringOf('Primary'), colors.ring);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(ringOf('Destructive'), colors.ring);
    expect(ringOf('Primary'), Colors.transparent);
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

  testWidgets('follows a list of colours that grows and shrinks', (
    tester,
  ) async {
    await tester.pumpWidget(picker(count: 3));
    expect(find.byType(Tooltip), findsNWidgets(3));

    await tester.pumpWidget(picker(count: 1));
    expect(find.byType(Tooltip), findsNWidgets(1));

    await tester.pumpWidget(picker(count: 3));
    expect(find.byType(Tooltip), findsNWidgets(3));
  });

  /// The ring and the fill of the swatch with [label].
  List<BoxDecoration> drawn(WidgetTester tester, String label) => [
    for (final box in tester.widgetList<Container>(
      find.descendant(
        of: find.byTooltip(label),
        matching: find.byType(Container),
      ),
    ))
      box.decoration! as BoxDecoration,
  ];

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
        final tick = tester.widget<Icon>(find.byIcon(Icons.check)).color!;
        expect(
          ColorMath.contrast(tick, fill),
          greaterThanOrEqualTo(3),
          reason: '$name, $fill',
        );
      }
    }
  });

  testWidgets('answers the pointer with a ring', (tester) async {
    await tester.pumpWidget(picker());
    Color line() =>
        (drawn(tester, 'Neutral').first.border! as Border).top.color;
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
        RefractionSwatchPickerStyle(ringColor: brand, size: 40),
      ],
    );
    Widget one(RefractionSwatchPickerStyle? style) =>
        RefractionSwatchPicker<int>(
          label: 'Colour',
          value: 1,
          onChanged: (_) {},
          style: style,
          options: const [
            RefractionSwatchOption(value: 1, label: 'Teal', color: Colors.teal),
          ],
        );
    Color ringColor() =>
        (drawn(tester, 'Teal').first.border! as Border).top.color;

    await tester.pumpWidget(themed(one(null), theme: data));
    expect(ringColor(), brand);
    expect(tester.getSize(find.byTooltip('Teal')), const Size(48, 48));

    await tester.pumpWidget(
      themed(
        one(const RefractionSwatchPickerStyle(ringColor: own)),
        theme: data,
      ),
    );
    expect(ringColor(), own);
    expect(tester.getSize(find.byTooltip('Teal')), const Size(48, 48));

    await tester.pumpWidget(themed(one(null)));
    expect(ringColor(), RefractionThemeData.minimalLight().colors.foreground);
  });
}

String _labelOf(String colour) =>
    '${colour[0].toUpperCase()}${colour.substring(1)}';
