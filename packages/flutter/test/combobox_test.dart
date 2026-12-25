import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/menu_look.dart';
import 'package:refraction_ui/src/internal/picker_surface.dart';
import 'choice_helper.dart';
import 'open_sweep.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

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
        label: 'Apple',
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
