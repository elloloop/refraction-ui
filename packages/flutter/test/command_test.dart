import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/menu_look.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

RefractionCommandGroup _group(
  String heading,
  List<String> labels, [
  void Function(String)? choose,
]) => RefractionCommandGroup(
  heading: heading,
  items: [
    for (final label in labels)
      RefractionCommandItem(
        label: label,
        icon: const Icon(Icons.circle_outlined),
        shortcut: 'Ctrl+K',
        onSelected: () => choose?.call(label),
      ),
  ],
);

/// The box of the palette, which clips its rows to its corners.
BoxDecoration paletteSurface(WidgetTester tester) =>
    tester
            .widget<Container>(
              find.byWidgetPredicate(
                (widget) =>
                    widget is Container &&
                    widget.clipBehavior == Clip.antiAlias,
              ),
            )
            .decoration!
        as BoxDecoration;

void main() {
  Finder row(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(MenuRow));
  bool active(WidgetTester tester, String label) =>
      tester.widget<MenuRow>(row(label)).active;

  expectReadableInEveryTheme(
    'a palette with and without results',
    () => Column(
      children: [
        RefractionCommand(
          groups: [
            _group('Suggestions', ['Calendar', 'Contacts']),
            _group('Settings', ['Profile']),
          ],
        ),
        const RefractionCommand(groups: []),
      ],
    ),
  );

  expectReadableInEveryTheme(
    'a command menu',
    () => RefractionCommandMenu(
      groups: [
        _group('Suggestions', ['Calendar', 'Contacts']),
      ],
    ),
  );

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const fromTheme = Color(0xFF445566);
    final data = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionCommandStyle(placeholderColor: fromTheme, fieldHeight: 61),
      ],
    );
    Color? hint() => tester
        .widget<TextField>(find.byType(TextField))
        .decoration!
        .hintStyle!
        .color;
    Future<void> pump(RefractionThemeData? theme, RefractionCommandStyle? s) =>
        tester.pumpWidget(
          themed(
            RefractionCommand(
              groups: [
                _group('Suggestions', ['Calendar']),
              ],
              style: s,
            ),
            theme: theme,
          ),
        );

    await pump(null, null);
    expect(hint(), RefractionThemeData.minimalLight().colors.placeholder);
    final heading = tester.getTopLeft(find.text('Suggestions')).dy;
    await pump(data, null);
    expect(hint(), fromTheme);
    expect(
      tester.getTopLeft(find.text('Suggestions')).dy,
      isNot(moreOrLessEquals(heading)),
    );
    await pump(data, const RefractionCommandStyle(placeholderColor: own));
    expect(hint(), own);
  });

  testWidgets('the list follows the arrows, and starts again at the end', (
    tester,
  ) async {
    final labels = [for (var i = 0; i < 40; i++) 'Command $i'];
    await tester.pumpWidget(
      themed(RefractionCommand(groups: [_group('All', labels)])),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    final list = tester.getRect(find.byType(RefractionCommand));

    for (var i = 0; i < 25; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }
    expect(active(tester, 'Command 25'), isTrue);
    final shown = tester.getRect(row('Command 25'));
    expect(shown.top, greaterThanOrEqualTo(list.top));
    expect(shown.bottom, lessThanOrEqualTo(list.bottom));

    for (var i = 25; i < 40; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }
    expect(active(tester, 'Command 0'), isTrue);
    expect(
      tester.getRect(find.text('All')).top,
      greaterThanOrEqualTo(list.top),
    );
  });

  testWidgets('a mouse and the arrows share one highlighted row', (
    tester,
  ) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      themed(
        RefractionCommand(
          groups: [
            _group('All', ['One', 'Two', 'Three'], chosen.add),
          ],
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await hover(tester, find.text('Two'));
    expect(active(tester, 'One'), isFalse);
    expect(active(tester, 'Two'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(active(tester, 'Two'), isFalse);
    expect(active(tester, 'Three'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(chosen, ['Three']);
  });

  testWidgets('a disabled command is passed by and cannot be chosen', (
    tester,
  ) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      themed(
        RefractionCommand(
          groups: [
            RefractionCommandGroup(
              items: [
                for (final label in ['One', 'Two', 'Three'])
                  RefractionCommandItem(
                    label: label,
                    disabled: label != 'Two' && label != 'Three',
                    onSelected: () => chosen.add(label),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
    expect(active(tester, 'One'), isFalse);
    expect(active(tester, 'Two'), isTrue);

    await tester.tap(find.text('One'));
    expect(chosen, isEmpty);
    await tester.tap(find.byType(TextField));
    await hover(tester, find.text('One'));
    expect(active(tester, 'Two'), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(active(tester, 'Three'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(active(tester, 'Two'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(chosen, ['Two']);
  });

  testWidgets('a search looks at the value, or asks the filter', (
    tester,
  ) async {
    Future<void> pump([RefractionCommandFilter? filter]) => tester.pumpWidget(
      themed(
        RefractionCommand(
          filter: filter,
          groups: [
            RefractionCommandGroup(
              items: [
                RefractionCommandItem(
                  label: 'Appearance',
                  value: 'Appearance dark mode',
                  onSelected: () {},
                ),
                RefractionCommandItem(label: 'Sound', onSelected: () {}),
              ],
            ),
          ],
        ),
      ),
    );

    await pump();
    await tester.enterText(find.byType(TextField), 'DARK');
    await tester.pump();
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Sound'), findsNothing);

    await pump((value, search) => value.startsWith(search));
    await tester.enterText(find.byType(TextField), 'So');
    await tester.pump();
    expect(find.text('Appearance'), findsNothing);
    expect(find.text('Sound'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'so');
    await tester.pump();
    expect(find.text('Sound'), findsNothing);
  });

  testWidgets('the line for no results is yours, in words and color', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    await tester.pumpWidget(
      themed(
        const RefractionCommand(
          groups: [],
          emptyLabel: 'Nothing here',
          style: RefractionCommandStyle(emptyForeground: own),
        ),
      ),
    );
    final line = tester.widget<RichText>(
      find.descendant(
        of: find.text('Nothing here'),
        matching: find.byType(RichText),
      ),
    );
    expect(line.text.style!.color, own);
  });

  testWidgets('Escape asks to be closed, or is for what is around', (
    tester,
  ) async {
    final heard = <bool>[];
    var around = 0;
    Future<void> pump({ValueChanged<bool>? onOpenChanged}) => tester.pumpWidget(
      themed(
        CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): () => around++,
          },
          child: RefractionCommand(
            onOpenChanged: onOpenChanged,
            groups: [
              _group('All', ['One']),
            ],
          ),
        ),
      ),
    );

    await pump(onOpenChanged: heard.add);
    await tester.tap(find.byType(TextField));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(heard, [false]);
    expect(around, 0);

    await pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(heard, [false]);
    expect(around, 1);
  });

  testWidgets('lines between groups go while somebody searches', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        RefractionCommand(
          showSeparators: true,
          groups: [
            _group('Pages', ['Home', 'Help']),
            _group('Settings', ['Sound']),
            _group('People', ['Hanna']),
          ],
        ),
      ),
    );
    expect(find.byType(Divider), findsNWidgets(2));
    await tester.enterText(find.byType(TextField), 'h');
    await tester.pump();
    expect(find.text('Hanna'), findsOneWidget);
    expect(find.byType(Divider), findsNothing);
  });

  testWidgets('the list has a limit, unless all of it has one', (tester) async {
    addTearDown(tester.view.reset);
    final labels = [for (var i = 0; i < 40; i++) 'Command $i'];
    double height(Type type) => tester.getSize(find.byType(type)).height;
    Future<void> pump({
      double? maxHeight,
      RefractionCommandStyle? style,
      double window = 1000,
    }) {
      tester.view.physicalSize = Size(800, window);
      tester.view.devicePixelRatio = 1;
      return tester.pumpWidget(
        themed(
          RefractionCommand(
            groups: [_group('All', labels)],
            maxHeight: maxHeight,
            style: style,
          ),
        ),
      );
    }

    await pump();
    expect(height(SingleChildScrollView), 300);
    await pump(window: 400);
    expect(height(SingleChildScrollView), 200);
    await pump(style: const RefractionCommandStyle(listHeight: 140));
    expect(height(SingleChildScrollView), 140);
    await pump(maxHeight: 420);
    expect(height(RefractionCommand), 420);
  });

  testWidgets('its edge and shadow can be other than those of a menu', (
    tester,
  ) async {
    const shade = [BoxShadow(color: Color(0xFF112233), blurRadius: 5)];
    await tester.pumpWidget(
      themed(
        const RefractionCommand(
          groups: [],
          style: RefractionCommandStyle(borderWidth: 3, shadow: shade),
        ),
      ),
    );
    final box = tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(RefractionCommand),
            matching: find.byType(Container),
          ),
        )
        .map((box) => box.decoration)
        .whereType<BoxDecoration>()
        .firstWhere((look) => look.boxShadow != null);
    expect(box.boxShadow, shade);
    expect((box.border! as Border).top.width, 3);
  });

  testWidgets('a screen reader is told the field and the highlighted row', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        RefractionCommand(
          semanticLabel: 'Commands',
          groups: [
            _group('All', ['One', 'Two']),
          ],
        ),
      ),
    );
    expect(find.bySemanticsLabel(RegExp('Commands')), findsOneWidget);
    await tester.tap(find.byType(TextField));
    tester.takeAnnouncements();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(tester.takeAnnouncements().map((said) => said.message), ['Two']);
    semantics.dispose();
  });

  testWidgets('the search key of a phone chooses the highlighted row', (
    tester,
  ) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      themed(
        RefractionCommand(
          groups: [
            _group('All', ['One', 'Two'], chosen.add),
          ],
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'tw');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.search);
    expect(chosen, ['Two']);
  });

  testWidgets('a command needs no icon', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionCommand(
          groups: [
            RefractionCommandGroup(
              items: [RefractionCommandItem(label: 'Plain', onSelected: () {})],
            ),
          ],
        ),
      ),
    );
    expect(
      find.descendant(of: row('Plain'), matching: find.byType(Icon)),
      findsNothing,
    );
  });

  testWidgets('a palette in the page has no edge or shadow unless asked', (
    tester,
  ) async {
    final groups = [
      _group('All', ['One']),
    ];
    await tester.pumpWidget(themed(RefractionCommand(groups: groups)));
    expect(paletteSurface(tester).border, isNull);
    expect(paletteSurface(tester).boxShadow, isNull);
    await tester.pumpWidget(
      themed(
        RefractionCommand(
          groups: groups,
          style: const RefractionCommandStyle(borderWidth: 2),
        ),
      ),
    );
    expect(paletteSurface(tester).border!.top.width, 2);
    await tester.pumpWidget(themed(RefractionCommandMenu(groups: groups)));
    expect(paletteSurface(tester).border, isNotNull);
  });

  testWidgets('a command menu in a popover draws no second edge', (
    tester,
  ) async {
    final popover = RefractionPopoverController();
    addTearDown(popover.dispose);
    await tester.pumpWidget(
      themed(
        RefractionPopover(
          controller: popover,
          trigger: const Text('Open'),
          content: RefractionCommandMenu(
            groups: [
              _group('All', ['One']),
            ],
          ),
        ),
      ),
    );
    popover.open();
    await tester.pumpAndSettle();
    final surface = paletteSurface(tester);
    expect(surface.border, isNull);
    expect(surface.boxShadow, isNull);
  });

  testWidgets('the app can keep the text of the field', (tester) async {
    final asked = <String>[];
    var accept = true;
    var query = 'tw';
    await tester.pumpWidget(
      themed(
        StatefulBuilder(
          builder: (context, setState) => RefractionCommand(
            query: query,
            onQueryChanged: (text) {
              asked.add(text);
              if (accept) setState(() => query = text);
            },
            groups: [
              _group('All', ['One', 'Two']),
            ],
          ),
        ),
      ),
    );
    expect(row('One'), findsNothing);
    await tester.enterText(find.byType(TextField), 'on');
    await tester.pump();
    expect(row('One'), findsOneWidget);
    accept = false;
    await tester.enterText(find.byType(TextField), 'two');
    await tester.pumpAndSettle();
    expect(asked, ['on', 'two']);
    expect(row('One'), findsOneWidget);
    expect(row('Two'), findsNothing);
  });

  testWidgets('the field can be off, or take the focus at once', (
    tester,
  ) async {
    TextField field() => tester.widget<TextField>(find.byType(TextField));
    await tester.pumpWidget(
      themed(const RefractionCommand(groups: [], enabled: false)),
    );
    expect(field().enabled, isFalse);
    await tester.pumpWidget(themed(const SizedBox()));
    await tester.pumpWidget(
      themed(const RefractionCommand(groups: [], autofocus: true)),
    );
    await tester.pump();
    expect(field().focusNode!.hasFocus, isTrue);
  });

  testWidgets('a screen reader hears a named list and the marked row', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        RefractionCommand(
          groups: [
            _group('Files', ['One', 'Two']),
          ],
        ),
      ),
    );
    expect(find.bySemanticsLabel('Command suggestions'), findsOneWidget);
    expect(find.bySemanticsLabel('Files'), findsOneWidget);
    SemanticsNode node(String label) =>
        tester.getSemantics(find.bySemanticsLabel(RegExp('^$label')));
    expect(node('One'), isSemantics(isButton: true, isSelected: true));
    expect(node('Two'), isSemantics(isButton: true, isSelected: false));
    semantics.dispose();
  });

  testWidgets('right to left and with large text, a row keeps its order', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: RefractionCommand(
              groups: [
                _group('Files', ['A command with a name that needs two lines']),
              ],
            ),
          ),
        ),
        direction: TextDirection.rtl,
        width: 320,
      ),
    );
    expect(tester.takeException(), isNull);
    final label = find.text('A command with a name that needs two lines');
    // The icon leads and the keys end the row, from the right.
    expect(
      tester.getCenter(find.byIcon(Icons.circle_outlined)).dx,
      greaterThan(tester.getCenter(label).dx),
    );
    expect(
      tester.getCenter(find.text('Ctrl+K')).dx,
      lessThan(tester.getCenter(label).dx),
    );
  });
}
