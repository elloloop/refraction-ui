import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/choice_mark.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  group('RefractionChecklist Tests', () {
    final List<RefractionChecklistItemData> testItems = const [
      RefractionChecklistItemData(
        id: '1',
        label: 'Task One',
        description: 'Detail of Task One',
        checked: true,
      ),
      RefractionChecklistItemData(id: '2', label: 'Task Two'),
      RefractionChecklistItemData(id: '3', label: 'Task Three'),
    ];

    testWidgets('Renders items with labels and descriptions', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(body: RefractionChecklist(items: testItems)),
          ),
        ),
      );

      expect(find.text('Task One'), findsOneWidget);
      expect(find.text('Detail of Task One'), findsOneWidget);
      expect(find.text('Task Two'), findsOneWidget);
      expect(find.text('Task Three'), findsOneWidget);
    });

    testWidgets('Displays progress summary when showProgress is true', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(
              body: RefractionChecklist(items: testItems, showProgress: true),
            ),
          ),
        ),
      );

      // 1 out of 3 is checked, so it should display "1/3 completed"
      expect(find.text('1/3 completed'), findsOneWidget);
    });

    testWidgets('Tapping an item toggles checked state and fires callbacks', (
      WidgetTester tester,
    ) async {
      List<RefractionChecklistItemData> currentItems = List.from(testItems);
      String? toggledId;

      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  return RefractionChecklist(
                    items: currentItems,
                    onChange: (next) {
                      setState(() {
                        currentItems = next;
                      });
                    },
                    onItemToggle: (id) {
                      toggledId = id;
                    },
                  );
                },
              ),
            ),
          ),
        ),
      );

      // Tap the second task (Task Two, currently unchecked)
      await tester.tap(find.text('Task Two'));
      await tester.pumpAndSettle();

      expect(toggledId, equals('2'));
      expect(currentItems[1].checked, isTrue);

      // Tap it again -> should check back to false
      await tester.tap(find.text('Task Two'));
      await tester.pumpAndSettle();

      expect(currentItems[1].checked, isFalse);
    });

    /// The box around the row of [label], which holds its mark too.
    AnimatedContainer row(WidgetTester tester, String label) =>
        drawnBox(tester, find.text(label));

    expectReadableInEveryTheme(
      'a checklist',
      () => RefractionChecklist(items: testItems, showProgress: true),
    );

    testWidgets('an item is read once, with its description', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themed(RefractionChecklist(items: testItems)));
      expect(
        tester.getSemantics(find.text('Task One')),
        isSemantics(
          label: 'Task One\nDetail of Task One',
          hasCheckedState: true,
          isChecked: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('the keyboard reaches, rings and ticks an item', (
      tester,
    ) async {
      final toggled = <String>[];
      await tester.pumpWidget(
        themed(
          RefractionChecklist(
            defaultItems: testItems,
            onItemToggle: toggled.add,
          ),
        ),
      );
      final before = tester.getRect(find.byType(RefractionChecklist));
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.tab);
      // The ring lies inside the row, where no list cuts it off.
      expect(ring(row(tester, 'Task One')), isNull);
      expect(ring(row(tester, 'Task Two'))!.strokeOutset, 0);
      expect(tester.getRect(find.byType(RefractionChecklist)), before);

      await press(tester, LogicalKeyboardKey.space);
      expect(toggled, ['2']);
    });

    testWidgets('the pointer lights up one row', (tester) async {
      await tester.pumpWidget(themed(RefractionChecklist(items: testItems)));
      final colors = RefractionThemeData.minimalLight().colors;
      await hover(tester, find.text('Task Two'));
      expect(look(row(tester, 'Task Two')).color, colors.muted);
      expect(look(row(tester, 'Task Three')).color, Colors.transparent);
    });

    testWidgets('the line through a done item has the color of its text', (
      tester,
    ) async {
      final data = RefractionThemeData.refractionDark();
      await tester.pumpWidget(
        themed(RefractionChecklist(items: testItems), theme: data),
      );
      final style = tester.widget<Text>(find.text('Task One')).style!;
      expect(style.decoration, TextDecoration.lineThrough);
      expect(style.color, data.colors.mutedForeground);
      expect(style.decorationColor, style.color);
    });

    testWidgets('the progress is in line with the boxes', (tester) async {
      await tester.pumpWidget(
        themed(RefractionChecklist(items: testItems, showProgress: true)),
      );
      // The first animated box is the row, the second its mark.
      expect(
        tester.getTopLeft(find.text('1/3 completed')).dx,
        tester.getTopLeft(find.byType(AnimatedContainer).at(1)).dx,
      );
    });

    testWidgets('a style beats the theme style, which beats the tokens', (
      tester,
    ) async {
      const own = Color(0xFF112233);
      const brand = Color(0xFF445566);
      final data = RefractionThemeData.light().copyWith(
        componentStyles: const [
          RefractionCheckboxStyle(size: 20),
          RefractionChecklistStyle(
            foreground: brand,
            padding: EdgeInsets.all(20),
            checkbox: RefractionCheckboxStyle(checkedBackground: brand),
          ),
        ],
      );
      Color? ink() => tester.widget<Text>(find.text('Task Two')).style?.color;

      await tester.pumpWidget(
        themed(RefractionChecklist(items: testItems), theme: data),
      );
      expect(ink(), brand);
      expect(row(tester, 'Task Two').padding, const EdgeInsets.all(20));
      expect(look(drawnBoxes(tester).elementAt(1)).color, brand);
      // The boxes follow the theme's checkboxes.
      expect(
        tester.getSize(find.byType(AnimatedContainer).at(1)),
        const Size(20, 20),
      );

      await tester.pumpWidget(
        themed(
          RefractionChecklist(
            items: testItems,
            style: const RefractionChecklistStyle(foreground: own),
          ),
          theme: data,
        ),
      );
      expect(ink(), own);
      expect(row(tester, 'Task Two').padding, const EdgeInsets.all(20));

      await tester.pumpWidget(themed(RefractionChecklist(items: testItems)));
      expect(ink(), RefractionThemeData.minimalLight().colors.foreground);
    });

    testWidgets('an item that is off, and a list that is, take no press', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final toggled = <String>[];
      Widget list({bool disabled = false}) => themed(
        RefractionChecklist(
          items: const [
            RefractionChecklistItemData(id: 'badges', label: 'Print badges'),
            RefractionChecklistItemData(
              id: 'hand',
              label: 'Hand them out',
              checked: true,
              disabled: true,
            ),
          ],
          disabled: disabled,
          onItemToggle: toggled.add,
          style: const RefractionChecklistStyle(disabledOpacity: 0.3),
        ),
      );
      double opacity(String label) => tester
          .widget<Opacity>(
            find
                .ancestor(of: find.text(label), matching: find.byType(Opacity))
                .first,
          )
          .opacity;

      await tester.pumpWidget(list());
      await tester.tap(find.text('Hand them out'));
      await tester.tap(find.text('Print badges'));
      expect(toggled, ['badges']);
      expect(opacity('Hand them out'), 0.3);
      expect(opacity('Print badges'), 1);
      // What is done still shows.
      expect(
        tester.getSemantics(find.text('Hand them out')),
        isSemantics(hasEnabledState: true, isEnabled: false, isChecked: true),
      );

      await tester.pumpWidget(list(disabled: true));
      await tester.tap(find.text('Print badges'));
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.space);
      expect(toggled, ['badges']);
      handle.dispose();
    });

    testWidgets('has a name of its own', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themed(
          RefractionChecklist(
            items: testItems,
            semanticLabel: 'Before the trip',
          ),
        ),
      );
      expect(find.bySemanticsLabel('Before the trip'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a style sets the time a change takes, in the box too', (
      tester,
    ) async {
      const time = Duration(milliseconds: 10);
      await tester.pumpWidget(
        themed(
          RefractionChecklist(
            items: testItems,
            style: const RefractionChecklistStyle(duration: time),
          ),
        ),
      );
      for (final box in drawnBoxes(tester)) {
        expect(box.duration, time);
      }
    });

    testWidgets('a description stands two pixels below its label', (
      tester,
    ) async {
      await tester.pumpWidget(themed(RefractionChecklist(items: testItems)));
      expect(
        tester.getTopLeft(find.text('Detail of Task One')).dy -
            tester.getBottomLeft(find.text('Task One')).dy,
        closeTo(2, 0.01),
      );
    });
  });

  testWidgets('a Space held down turns it once', (tester) async {
    var turns = 0;
    await tester.pumpWidget(
      themed(
        RefractionChecklist(
          items: const [RefractionChecklistItemData(id: 'a', label: 'One')],
          onItemToggle: (_) => turns++,
        ),
      ),
    );
    await press(tester, LogicalKeyboardKey.tab);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(turns, 1);
  });

  testWidgets('the pointer on a ticked row leaves its box as it is', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionChecklist(
          items: [
            RefractionChecklistItemData(id: 'a', label: 'Done', checked: true),
          ],
        ),
      ),
    );
    final box = find.byType(CheckMark);
    Color? fill() => look(
      tester.widget(
        find.descendant(of: box, matching: find.byType(AnimatedContainer)),
      ),
    ).color;
    final before = fill();
    await hover(tester, find.text('Done'));
    await tester.pumpAndSettle();
    expect(fill(), before);
  });

  testWidgets('its lines are as high as the web has them', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionChecklist(
          items: [
            RefractionChecklistItemData(
              id: 'a',
              label: 'Title',
              description: 'Words',
            ),
          ],
        ),
      ),
    );
    expect(tester.getSize(find.text('Title')).height, 20);
    expect(tester.getSize(find.text('Words')).height, 16);
  });

  testWidgets('is a list, with no name it was not given', (tester) async {
    final handle = tester.ensureSemantics();
    Widget list({String? name}) => themed(
      RefractionChecklist(
        semanticLabel: name,
        items: const [RefractionChecklistItemData(id: 'a', label: 'One')],
      ),
    );
    SemanticsNode node() => tester.getSemantics(
      find
          .descendant(
            of: find.byType(RefractionChecklist),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Semantics &&
                  widget.properties.role == SemanticsRole.list,
            ),
          )
          .first,
    );
    await tester.pumpWidget(list());
    expect(node().role, SemanticsRole.list);
    expect(node().label, isEmpty);
    await tester.pumpWidget(list(name: 'Setup'));
    expect(node().label, 'Setup');
    handle.dispose();
  });

  testWidgets('a row keeps the focus when the list changes around it', (
    tester,
  ) async {
    final toggled = <String>[];
    Widget list(List<String> ids) => themed(
      RefractionChecklist(
        items: [
          for (final id in ids) RefractionChecklistItemData(id: id, label: id),
        ],
        onItemToggle: toggled.add,
      ),
    );
    await tester.pumpWidget(list(['a', 'b']));
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.tab);
    await tester.pumpWidget(list(['new', 'a', 'b']));
    await press(tester, LogicalKeyboardKey.space);
    expect(toggled, ['b']);
    // Ids that repeat are a mistake of the owner, not a reason to fail.
    await tester.pumpWidget(list(['a', 'a']));
    expect(tester.takeException(), isNull);
  });
}
