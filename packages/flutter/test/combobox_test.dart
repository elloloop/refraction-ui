import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/menu_look.dart';
import 'package:refraction_ui/src/internal/picker_surface.dart';

import 'choice_helper.dart';
import 'open_sweep.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

void main() {
  const fruit = [
    RefractionComboboxItem(value: 'apple', label: 'Apple'),
    RefractionComboboxItem(value: 'banana', label: 'Banana'),
    RefractionComboboxItem(value: 'blackberry', label: 'Blackberry'),
    RefractionComboboxItem(value: 'cherry', label: 'Cherry'),
  ];
  final many = [
    for (var i = 0; i < 60; i++)
      RefractionComboboxItem(value: '$i', label: 'Row $i'),
  ];
  final chosen = <String?>[];
  setUp(chosen.clear);

  Widget combobox({
    List<RefractionComboboxItem<String>> items = fruit,
    String? value,
    bool disabled = false,
    RefractionComboboxStyle? style,
  }) => RefractionCombobox<String>(
    items: items,
    value: value,
    disabled: disabled,
    style: style,
    placeholder: 'Choose a fruit',
    searchPlaceholder: 'Search fruit',
    emptyText: 'No such fruit',
    onChanged: chosen.add,
  );

  final field = find.byType(RefractionCombobox<String>);
  final list = find.byType(PickerListSurface);

  Future<void> open(WidgetTester tester) async {
    await tester.tap(field);
    await tester.pumpAndSettle();
  }

  /// The row that Enter would choose.
  String? active(WidgetTester tester) {
    for (final row in tester.widgetList<MenuRow>(find.byType(MenuRow))) {
      if (!row.active) continue;
      return tester
          .widget<Text>(
            find.descendant(
              of: find.byWidget(row),
              matching: find.byType(Text),
            ),
          )
          .data;
    }
    return null;
  }

  testWidgets('shows the placeholder, or the label of its value', (
    tester,
  ) async {
    await tester.pumpWidget(themed(combobox(), width: 240));
    expect(find.text('Choose a fruit'), findsOneWidget);
    expect(
      tester.getSize(field).height,
      RefractionThemeData.minimalLight().controlHeightMd,
    );
    await tester.pumpWidget(themed(combobox(value: 'cherry'), width: 240));
    expect(find.text('Cherry'), findsOneWidget);
  });

  testWidgets('the last row shows with the room under it', (tester) async {
    await tester.pumpWidget(themed(combobox(items: many), width: 240));
    await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(active(tester), 'Row 59');
    final scroll = tester.widget<ListView>(find.byType(ListView)).controller!;
    expect(scroll.offset, scroll.position.maxScrollExtent);
  });

  testWidgets('a press chooses, closes it and gives the focus back', (
    tester,
  ) async {
    await tester.pumpWidget(themed(combobox(), width: 240));
    await open(tester);
    expect(
      tester.widget<TextField>(find.byType(TextField)).focusNode?.hasFocus,
      isTrue,
    );
    await tester.tap(find.text('Banana'));
    await tester.pumpAndSettle();
    expect(chosen, ['banana']);
    expect(list, findsNothing);
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(list, findsOneWidget);
  });

  testWidgets('typing narrows the list and Enter chooses the first', (
    tester,
  ) async {
    await tester.pumpWidget(themed(combobox(), width: 240));
    await open(tester);
    await tester.enterText(find.byType(TextField), 'BL');
    await tester.pumpAndSettle();
    expect(find.byType(MenuRow), findsOneWidget);
    expect(active(tester), 'Blackberry');
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(chosen, ['blackberry']);

    // The next time it starts anew.
    await open(tester);
    expect(find.byType(MenuRow), findsNWidgets(4));
  });

  testWidgets('the action key of a keyboard on screen chooses', (tester) async {
    await tester.pumpWidget(themed(combobox(), width: 240));
    await open(tester);
    await tester.enterText(find.byType(TextField), 'che');
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(chosen, ['cherry']);
  });

  testWidgets('says when nothing is found', (tester) async {
    await tester.pumpWidget(themed(combobox(), width: 240));
    await open(tester);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No such fruit'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.enter);
    expect(chosen, isEmpty);
    expect(list, findsOneWidget);
  });

  testWidgets('opens, moves, chooses and closes by keyboard', (tester) async {
    await tester.pumpWidget(themed(combobox(value: 'banana'), width: 240));
    await press(tester, LogicalKeyboardKey.tab);
    final from = FocusManager.instance.primaryFocus;
    for (final key in [
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowUp,
    ]) {
      await press(tester, key);
      await tester.pumpAndSettle();
      expect(active(tester), 'Banana', reason: key.keyLabel);
      await press(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(list, findsNothing);
      expect(FocusManager.instance.primaryFocus, from);
    }
    expect(chosen, isEmpty);

    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    for (final (key, on) in [
      (LogicalKeyboardKey.arrowDown, 'Blackberry'),
      (LogicalKeyboardKey.end, 'Cherry'),
      (LogicalKeyboardKey.arrowDown, 'Apple'),
      (LogicalKeyboardKey.arrowUp, 'Cherry'),
      (LogicalKeyboardKey.home, 'Apple'),
    ]) {
      await press(tester, key);
      expect(active(tester), on, reason: key.keyLabel);
    }
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(chosen, ['apple']);
  });

  testWidgets('Tab closes it and goes on to the next field', (tester) async {
    final next = FocusNode();
    addTearDown(next.dispose);
    await tester.pumpWidget(
      themed(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            combobox(),
            TextButton(
              focusNode: next,
              onPressed: () {},
              child: const Text('Next'),
            ),
          ],
        ),
        width: 240,
      ),
    );
    await open(tester);
    await press(tester, LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(list, findsNothing);
    expect(next.hasFocus, isTrue);
  });

  testWidgets('a press outside closes it, one on its search box does not', (
    tester,
  ) async {
    await tester.pumpWidget(themed(combobox(), width: 240));
    await open(tester);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(list, findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(list, findsNothing);
    expect(chosen, isEmpty);
  });

  testWidgets('the pointer moves the one active row', (tester) async {
    await tester.pumpWidget(themed(combobox(), width: 240));
    await open(tester);
    await hover(tester, find.text('Cherry'));
    expect(active(tester), 'Cherry');
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(active(tester), 'Blackberry');
  });

  testWidgets('disabled, it does not open, and closes when it was', (
    tester,
  ) async {
    await tester.pumpWidget(themed(combobox(disabled: true), width: 240));
    await tester.tap(field, warnIfMissed: false);
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(list, findsNothing);

    await tester.pumpWidget(themed(combobox(), width: 240));
    await open(tester);
    await tester.pumpWidget(themed(combobox(disabled: true), width: 240));
    await tester.pumpAndSettle();
    expect(list, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long list opens at the choice, inside a small window', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final alignment in [Alignment.topCenter, Alignment.bottomCenter]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        themed(
          Align(
            alignment: alignment,
            child: SizedBox(
              width: 200,
              child: combobox(items: many, value: '40'),
            ),
          ),
        ),
      );
      await open(tester);
      final trigger = tester.getRect(field);
      final panel = tester.getRect(list);
      expect(panel.top, greaterThanOrEqualTo(0));
      expect(panel.bottom, lessThanOrEqualTo(400));
      expect(panel.width, trigger.width);
      alignment == Alignment.topCenter
          ? expect(panel.top, trigger.bottom + 4)
          : expect(panel.bottom, trigger.top - 4);
      final row = tester.getRect(find.text('Row 40').last);
      expect(row.top, greaterThan(panel.top));
      expect(row.bottom, lessThan(panel.bottom));
    }
  });

  testWidgets('a screen reader hears what it is', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(themed(combobox(value: 'apple'), width: 240));
    expect(
      tester.getSemantics(find.text('Apple')),
      isSemantics(
        value: 'Apple',
        isButton: true,
        hasExpandedState: true,
        isExpanded: false,
      ),
    );
    await open(tester);
    expect(
      tester.getSemantics(find.text('Apple').last),
      isSemantics(label: 'Apple', isButton: true, isSelected: true),
    );
    handle.dispose();
  });

  testWidgets("its style goes before the theme's, which goes before tokens", (
    tester,
  ) async {
    final tokens = RefractionThemeData.minimalLight();
    const own = Color(0xFF123456);
    const branded = Color(0xFF654321);
    Future<BoxDecoration> drawn({bool inTheme = false, bool ownOne = false}) {
      return tester
          .pumpWidget(
            themed(
              combobox(
                style: ownOne
                    ? const RefractionComboboxStyle(borderColor: own)
                    : null,
              ),
              width: 240,
              theme: inTheme
                  ? tokens.copyWith(
                      componentStyles: const [
                        RefractionComboboxStyle(
                          borderColor: branded,
                          background: branded,
                        ),
                      ],
                    )
                  : tokens,
            ),
          )
          .then((_) => tester.pumpAndSettle())
          .then((_) => look(drawnBox(tester, find.text('Choose a fruit'))));
    }

    expect((await drawn()).border!.top.color, tokens.colors.input);
    expect((await drawn(inTheme: true)).border!.top.color, branded);
    final both = await drawn(inTheme: true, ownOne: true);
    expect(both.border!.top.color, own);
    expect(both.color, branded);
  });

  testWidgets('it has words of its own', (tester) async {
    await tester.pumpWidget(
      themed(const RefractionCombobox<String>(items: fruit), width: 240),
    );
    expect(find.text('Select…'), findsOneWidget);
    await open(tester);
    expect(find.text('Search…'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No results.'), findsOneWidget);
  });

  testWidgets('a key that is held chooses once, and does not open it again', (
    tester,
  ) async {
    await tester.pumpWidget(themed(combobox(), width: 240));
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    expect(chosen, ['apple']);
    expect(list, findsNothing);
  });

  testWidgets('with an initial value it keeps the choice itself', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        RefractionCombobox<String>(
          items: fruit,
          initialValue: 'apple',
          onChanged: chosen.add,
        ),
        width: 240,
      ),
    );
    await open(tester);
    await tester.tap(find.text('Cherry'));
    await tester.pumpAndSettle();
    expect(chosen, ['cherry']);
    expect(find.text('Cherry'), findsOneWidget);
    expect(find.text('Apple'), findsNothing);
  });

  for (final types in [false, true]) {
    testWidgets('with no value at all it shows what was chosen, '
        '${types ? 'typed in' : 'pressed'}', (tester) async {
      await tester.pumpWidget(
        themed(
          types
              ? RefractionCombobox<String>.field(
                  items: fruit,
                  onChanged: chosen.add,
                )
              : RefractionCombobox<String>(items: fruit, onChanged: chosen.add),
          width: 240,
        ),
      );
      await open(tester);
      await tester.tap(find.text('Cherry'));
      await tester.pumpAndSettle();
      expect(chosen, ['cherry']);
      expect(find.text('Cherry'), findsOneWidget);
    });
  }

  testWidgets('a value that is taken away takes the choice with it', (
    tester,
  ) async {
    await tester.pumpWidget(themed(combobox(value: 'cherry'), width: 240));
    await open(tester);
    await tester.tap(find.text('Banana').last);
    await tester.pumpAndSettle();
    // Given a value, it shows that until it is given another.
    expect(find.text('Cherry'), findsOneWidget);
    await tester.pumpWidget(themed(combobox(), width: 240));
    expect(find.text('Choose a fruit'), findsOneWidget);
  });

  testWidgets('a screen reader hears the name and the choice apart', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        const RefractionCombobox<String>(
          items: fruit,
          value: 'cherry',
          semanticLabel: 'Fruit',
        ),
        width: 240,
      ),
    );
    final node = tester.getSemantics(find.text('Cherry')).getSemanticsData();
    expect(node.label, 'Fruit');
    expect(node.value, 'Cherry');
    handle.dispose();
  });

  testWidgets('the list widens to its longest label, to the window at most', (
    tester,
  ) async {
    const long = 'The second largest city on the northern shore of the lake';
    for (final (window, width) in [(1200.0, greaterThan(400)), (300.0, 284)]) {
      tester.view.physicalSize = Size(window, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        themed(
          combobox(
            items: const [RefractionComboboxItem(value: 'a', label: long)],
          ),
          width: 240,
        ),
      );
      await open(tester);
      expect(tester.getSize(list).width, width);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a list of short labels is as wide as its field', (tester) async {
    await tester.pumpWidget(themed(combobox(), width: 240));
    await open(tester);
    expect(tester.getSize(list).width, tester.getSize(field).width);
    final row = tester.getRect(find.byType(MenuRow).first);
    final surface = tester.getRect(list);
    // The edge and the room beside the rows, and nothing twice.
    expect(row.left - surface.left, 5);
    expect(surface.right - row.right, 5);
  });

  testWidgets('the list lines up and keeps off as it is asked to', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionCombobox<String>(
          items: fruit,
          align: RefractionPlacementAlign.end,
          sideOffset: 12,
        ),
        width: 100,
      ),
    );
    await open(tester);
    expect(tester.getRect(list).right, tester.getRect(field).right);
    expect(tester.getRect(list).top, tester.getRect(field).bottom + 12);
  });

  testWidgets('has the heights of a select, and a style can correct one', (
    tester,
  ) async {
    final theme = RefractionThemeData.minimalLight();
    for (final (size, height) in [
      (RefractionComboboxSize.sm, theme.controlHeightSm),
      (RefractionComboboxSize.defaultSize, theme.controlHeightMd),
      (RefractionComboboxSize.lg, 60.0),
    ]) {
      for (final types in [false, true]) {
        const style = RefractionComboboxStyle(
          sizes: {
            RefractionComboboxSize.lg: RefractionComboboxStyle(height: 60),
          },
        );
        await tester.pumpWidget(
          themed(
            types
                ? RefractionCombobox<String>.field(
                    items: fruit,
                    size: size,
                    style: style,
                  )
                : RefractionCombobox<String>(
                    items: fruit,
                    size: size,
                    style: style,
                  ),
            width: 240,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.getSize(field).height, height, reason: '$size $types');
      }
    }
  });

  testWidgets('what is disabled shows, and is not chosen', (tester) async {
    await tester.pumpWidget(
      themed(
        combobox(
          items: const [
            RefractionComboboxItem(
              value: 'apple',
              label: 'Apple',
              disabled: true,
            ),
            RefractionComboboxItem(value: 'banana', label: 'Banana'),
            RefractionComboboxItem(
              value: 'cherry',
              label: 'Cherry',
              disabled: true,
            ),
          ],
          value: 'apple',
        ),
        width: 240,
      ),
    );
    await open(tester);
    expect(active(tester), 'Banana');
    for (final key in [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.home,
      LogicalKeyboardKey.end,
    ]) {
      await press(tester, key);
      expect(active(tester), 'Banana', reason: key.keyLabel);
    }
    await tester.tap(find.text('Cherry'));
    await tester.pumpAndSettle();
    expect(chosen, isEmpty);
    expect(list, findsOneWidget);
  });

  testWidgets('it can search in its own way, and show more than a label', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        RefractionCombobox<String>(
          items: const [
            RefractionComboboxItem(
              value: 'apple',
              label: 'Apple',
              leading: Icon(Icons.circle),
            ),
            RefractionComboboxItem(value: 'banana', label: 'Banana'),
          ],
          filter: (item, query) => item.value.startsWith(query),
        ),
        width: 240,
      ),
    );
    await open(tester);
    expect(find.byIcon(Icons.circle), findsOneWidget);
    expect(
      tester.getCenter(find.byIcon(Icons.circle)).dx,
      lessThan(tester.getTopLeft(find.text('Apple')).dx),
    );
    // It is in both, but only one starts with it.
    await tester.enterText(find.byType(TextField), 'a');
    await tester.pumpAndSettle();
    expect(find.byType(MenuRow), findsOneWidget);
    expect(find.text('Apple'), findsOneWidget);
  });

  testWidgets('marks the letters that match when it is asked to', (
    tester,
  ) async {
    for (final marks in [false, true]) {
      await tester.pumpWidget(
        themed(
          RefractionCombobox<String>(
            key: ValueKey(marks),
            items: fruit,
            marksMatches: marks,
          ),
          width: 240,
        ),
      );
      await open(tester);
      expect(find.byType(RefractionHighlightText), findsNothing);
      await tester.enterText(find.byType(TextField), ' BERRY ');
      await tester.pumpAndSettle();
      expect(find.byType(MenuRow), findsOneWidget);
      if (!marks) {
        expect(find.byType(RefractionHighlightText), findsNothing);
        continue;
      }
      final marked = tester.widget<RefractionHighlightText>(
        find.byType(RefractionHighlightText),
      );
      expect(marked.text, 'Blackberry');
      expect(marked.terms, ['BERRY']);
      expect(marked.markStyle?.fontWeight, FontWeight.w600);
    }
  });

  testWidgets('it looks and sounds wrong, alone and in a field with an error', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final colors = RefractionThemeData.minimalLight().colors;
    const own = Color(0xFF123456);
    for (final types in [false, true]) {
      Widget choice({bool invalid = false, RefractionComboboxStyle? style}) =>
          types
          ? RefractionCombobox<String>.field(
              items: fruit,
              placeholder: 'Choose a fruit',
              semanticLabel: 'Fruit',
              invalid: invalid,
              style: style,
            )
          : RefractionCombobox<String>(
              items: fruit,
              placeholder: 'Choose a fruit',
              semanticLabel: 'Fruit',
              invalid: invalid,
              style: style,
            );
      for (final (widget, color) in [
        (choice(), colors.input),
        (choice(invalid: true), colors.destructiveText),
        (
          RefractionField(
            label: 'Fruit',
            error: 'Choose one.',
            child: choice(),
          ),
          colors.destructiveText,
        ),
        (
          choice(
            invalid: true,
            style: const RefractionComboboxStyle(invalidColor: own),
          ),
          own,
        ),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(themed(widget, width: 240));
        final words = find.text('Choose a fruit');
        expect(outline(drawnBox(tester, words)).color, color);
        final said = tester
            .getSemantics(types ? find.byType(EditableText) : words)
            .getSemanticsData();
        expect(said.label, contains('Fruit'));
        expect(
          said.validationResult,
          color == colors.input
              ? SemanticsValidationResult.none
              : SemanticsValidationResult.invalid,
        );
      }
    }
    handle.dispose();
  });

  testWidgets('a controller opens and closes it, and it says when', (
    tester,
  ) async {
    final controller = RefractionPopoverController();
    addTearDown(controller.dispose);
    final node = FocusNode();
    addTearDown(node.dispose);
    final said = <bool>[];
    await tester.pumpWidget(
      themed(
        RefractionCombobox<String>(
          items: fruit,
          controller: controller,
          focusNode: node,
          onOpenChanged: said.add,
        ),
        width: 240,
      ),
    );
    controller.open();
    await tester.pumpAndSettle();
    expect(list, findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).focusNode?.hasFocus,
      isTrue,
    );
    controller.close();
    await tester.pumpAndSettle();
    expect(list, findsNothing);
    expect(node.hasFocus, isTrue);
    await open(tester);
    expect(controller.isOpen, isTrue);
    await press(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(controller.isOpen, isFalse);
    expect(said, [true, false, true, false]);
  });

  testWidgets('the list is wide enough to read, and not higher than 300', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(themed(combobox(items: many), width: 90));
    await open(tester);
    expect(tester.getSize(list).width, 160);
    expect(tester.getSize(find.byType(ListView)).height, 300);
  });

  testWidgets('the search box starts where the rows do', (tester) async {
    await tester.pumpWidget(themed(combobox(), width: 240));
    await open(tester);
    expect(
      tester.getTopLeft(find.byType(EditableText)).dx,
      tester.getTopLeft(find.text('Apple')).dx,
    );
    expect(findLineIcon(RefractionIcons.search), findsNothing);
  });

  testWidgets(
    'its style says how much shows, and what nothing found looks like',
    (tester) async {
      const quiet = Color(0xFF123456);
      const style = RefractionComboboxStyle(
        disabledOpacity: 0.3,
        emptyColor: quiet,
      );
      await tester.pumpWidget(themed(combobox(style: style), width: 240));
      await open(tester);
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.text('No such fruit')).style?.color,
        quiet,
      );

      await tester.pumpWidget(
        themed(combobox(style: style, disabled: true), width: 240),
      );
      await tester.pumpAndSettle();
      final fade = find.ancestor(
        of: find.text('Choose a fruit'),
        matching: find.byType(Opacity),
      );
      expect(tester.widget<Opacity>(fade.first).opacity, 0.3);
    },
  );

  group('a field to type in', () {
    final input = find.byType(TextField);
    String typed(WidgetTester tester) =>
        tester.widget<TextField>(input).controller!.text;

    Widget typing({
      String? value,
      String? initialValue,
      bool disabled = false,
      ValueChanged<bool>? onOpenChanged,
    }) => RefractionCombobox<String>.field(
      items: fruit,
      value: value,
      initialValue: initialValue,
      disabled: disabled,
      placeholder: 'Search fruit',
      emptyText: 'No such fruit',
      onChanged: chosen.add,
      onOpenChanged: onOpenChanged,
    );

    testWidgets('shows the label of its value, and empties to be typed in', (
      tester,
    ) async {
      final opened = <bool>[];
      await tester.pumpWidget(
        themed(typing(value: 'banana', onOpenChanged: opened.add), width: 240),
      );
      expect(typed(tester), 'Banana');
      await tester.tap(input);
      await tester.pumpAndSettle();
      expect(typed(tester), '');
      expect(input, findsOneWidget);
      expect(list, findsOneWidget);
      expect(active(tester), 'Banana');

      await press(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(list, findsNothing);
      expect(typed(tester), 'Banana');
      final controller = tester.widget<TextField>(input).controller!;
      expect(controller.selection.textInside('Banana'), 'Banana');
      expect(opened, [true, false]);

      await tester.pumpWidget(themed(typing(value: 'cherry'), width: 240));
      expect(typed(tester), 'Cherry');
    });

    testWidgets('the keyboard opens it by coming to it, and Tab leaves it', (
      tester,
    ) async {
      final next = FocusNode();
      addTearDown(next.dispose);
      await tester.pumpWidget(
        themed(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              typing(value: 'banana'),
              TextButton(
                focusNode: next,
                onPressed: () {},
                child: const Text('Next'),
              ),
            ],
          ),
          width: 240,
        ),
      );
      await press(tester, LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(list, findsOneWidget);
      await press(tester, LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(list, findsNothing);
      expect(typed(tester), 'Banana');
      expect(next.hasFocus, isTrue);
      expect(chosen, isEmpty);
    });

    testWidgets('typing opens it, and Enter takes the first that matches', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(typing(initialValue: 'apple'), width: 240),
      );
      await tester.tap(input);
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      // Enter does nothing here, so a form around it can be sent.
      await press(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(list, findsNothing);
      await tester.enterText(input, 'b');
      await tester.pumpAndSettle();
      expect(typed(tester), 'b');
      expect(find.byType(MenuRow), findsNWidgets(2));
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(chosen, ['blackberry']);
      expect(list, findsNothing);
      expect(typed(tester), 'Blackberry');
    });

    testWidgets('its arrow opens and closes it', (tester) async {
      await tester.pumpWidget(themed(typing(), width: 240));
      final arrow = findLineIcon(RefractionIcons.chevronDown);
      await tester.tap(arrow);
      await tester.pumpAndSettle();
      expect(list, findsOneWidget);
      await tester.tap(arrow);
      await tester.pumpAndSettle();
      expect(list, findsNothing);
      expect(tester.widget<TextField>(input).focusNode!.hasFocus, isTrue);
    });

    testWidgets('it stays as it was while another window is used', (
      tester,
    ) async {
      final binding = tester.binding;
      final opened = <bool>[];
      await tester.pumpWidget(
        themed(typing(onOpenChanged: opened.add), width: 240),
      );
      await tester.tap(input);
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      final node = tester.widget<TextField>(input).focusNode!;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      node.unfocus();
      await tester.pump();
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      node.requestFocus();
      await tester.pumpAndSettle();
      expect(opened, [true, false]);
    });

    testWidgets('disabled, it takes no focus', (tester) async {
      await tester.pumpWidget(
        themed(typing(value: 'banana', disabled: true), width: 240),
      );
      await tester.tap(input, warnIfMissed: false);
      await press(tester, LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(list, findsNothing);
      expect(typed(tester), 'Banana');
    });

    testWidgets('a modifier leaves the arrows to the text', (tester) async {
      await tester.pumpWidget(themed(typing(), width: 240));
      await tester.tap(input);
      await tester.pumpAndSettle();
      expect(active(tester), 'Apple');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.end);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect(active(tester), 'Apple');
    });
  });

  expectReadableInEveryTheme(
    'a combobox to type in, empty, chosen and wrong',
    () => const Column(
      spacing: 4,
      children: [
        RefractionCombobox<String>.field(items: fruit),
        RefractionCombobox<String>.field(items: fruit, value: 'apple'),
        RefractionCombobox<String>(items: fruit, invalid: true),
      ],
    ),
  );

  expectReadableInEveryTheme(
    'a combobox, empty and chosen',
    () => Column(
      children: [
        combobox(),
        combobox(value: 'apple'),
      ],
    ),
  );

  expectReadableWhenOpen('an open combobox', () => combobox(value: 'banana'), (
    tester,
  ) async {
    await tester.tap(field);
    await tester.pump();
  });

  expectReadableWhenOpen('a combobox that finds nothing', combobox, (
    tester,
  ) async {
    await tester.tap(field);
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'zzz');
  });
}
