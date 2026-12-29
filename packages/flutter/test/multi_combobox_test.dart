import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/field_frame.dart';
import 'package:refraction_ui/src/internal/multi_combobox_logic.dart';

import 'choice_helper.dart' show outline, drawnBox, ring;
import 'open_sweep.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart' show themed;

import 'line_icon_find.dart';

const ada = RefractionMultiComboboxOption(
  value: 'ada',
  label: 'Ada Lovelace',
  leading: Icon(Icons.person_outline),
);
const alan = RefractionMultiComboboxOption(value: 'alan', label: 'Alan Turing');
const grace = RefractionMultiComboboxOption(
  value: 'grace',
  label: 'Grace Hopper',
);
const away = RefractionMultiComboboxOption(
  value: 'away',
  label: 'Away',
  disabled: true,
);
const people = [ada, away, alan, grace];

void main() {
  final changes = <List<String>>[];
  final queries = <String>[];

  setUp(() {
    changes.clear();
    queries.clear();
  });

  Widget app(
    Widget child, {
    TextDirection direction = TextDirection.ltr,
    double scale = 1,
    Alignment alignment = Alignment.topCenter,
  }) => MaterialApp(
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(scale)),
      child: Directionality(
        textDirection: direction,
        child: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: app!,
        ),
      ),
    ),
    home: Scaffold(
      body: Align(
        alignment: alignment,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 320, child: child),
            const TextButton(onPressed: null, child: Text('outside')),
          ],
        ),
      ),
    ),
  );

  Widget box({
    List<RefractionMultiComboboxOption> options = people,
    List<RefractionMultiComboboxOption>? value,
    List<RefractionMultiComboboxOption> initial = const [],
    String? query,
    bool filtersOptions = true,
    bool loading = false,
    bool enabled = true,
    bool invalid = false,
    int? max,
    FocusNode? focusNode,
    RefractionMultiComboboxOption? Function(String)? onCreate,
  }) => RefractionMultiCombobox(
    semanticLabel: 'Reviewers',
    placeholder: 'Add people',
    options: options,
    value: value,
    initialValue: initial,
    query: query,
    filtersOptions: filtersOptions,
    loading: loading,
    enabled: enabled,
    invalid: invalid,
    max: max,
    focusNode: focusNode,
    onCreate: onCreate,
    onChanged: (next) => changes.add([for (final o in next) o.value]),
    onQueryChanged: queries.add,
  );

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pumpAndSettle();
  }

  List<String> said(WidgetTester tester) => [
    for (final a in tester.takeAnnouncements()) a.message,
  ];

  /// The row of the list, not the chip, holding [label].
  Finder row(String label) =>
      find.descendant(of: find.byType(ListView), matching: find.text(label));

  bool isActive(WidgetTester tester, String label) {
    final box = tester.widget<Container>(
      find.ancestor(of: row(label), matching: find.byType(Container)).first,
    );
    return (box.decoration! as BoxDecoration).color != null;
  }

  testWidgets('a press opens the list; choosing makes chips', (tester) async {
    await tester.pumpWidget(app(box()));
    expect(row('Alan Turing'), findsNothing);
    await open(tester);
    await tester.tap(row('Alan Turing'));
    await tester.pumpAndSettle();
    await tester.tap(row('Ada Lovelace'));
    await tester.pumpAndSettle();
    expect(changes, [
      ['alan'],
      ['alan', 'ada'],
    ]);
    expect(said(tester), [
      'Alan Turing added. 1 selected.',
      'Ada Lovelace added. 2 selected.',
    ]);
    // Chosen rows keep their place, checked, and choosing again drops them.
    expect(findLineIcon(RefractionIcons.check), findsNWidgets(2));
    await tester.tap(row('Alan Turing'));
    await tester.pumpAndSettle();
    expect(changes.last, ['ada']);
    expect(said(tester), ['Alan Turing removed. 1 selected.']);
  });

  testWidgets('is as wide as its room, however little is chosen', (
    tester,
  ) async {
    await tester.pumpWidget(app(box()));
    expect(tester.getSize(find.byType(RefractionMultiCombobox)).width, 320);
  });

  testWidgets('a chosen row is not bolder, and only it keeps a check place', (
    tester,
  ) async {
    await tester.pumpWidget(app(box(initial: [alan])));
    await open(tester);
    FontWeight? weight(String label) =>
        tester.widget<Text>(row(label)).style?.fontWeight;
    expect(weight('Alan Turing'), weight('Grace Hopper'));
    expect(
      tester.getSize(row('Grace Hopper')).width,
      greaterThan(tester.getSize(row('Alan Turing')).width),
    );
  });

  testWidgets('a chip is removed by its button', (tester) async {
    await tester.pumpWidget(app(box(initial: [ada, alan])));
    await tester.tap(findLineIcon(RefractionIcons.close).first);
    await tester.pumpAndSettle();
    expect(changes.single, ['alan']);
    expect(find.text('Ada Lovelace'), findsNothing);
  });

  testWidgets('a chip button shows hover and focus; bare field opens', (
    tester,
  ) async {
    await tester.pumpWidget(app(box(initial: [ada])));
    Color? fill() =>
        (tester
                    .widget<Container>(
                      find
                          .ancestor(
                            of: findLineIcon(RefractionIcons.close),
                            matching: find.byType(Container),
                          )
                          .first,
                    )
                    .decoration!
                as BoxDecoration)
            .color;
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(findLineIcon(RefractionIcons.close)));
    await tester.pumpAndSettle();
    expect(fill(), isNotNull);
    await mouse.removePointer();
    await tester.pumpAndSettle();

    await key(tester, LogicalKeyboardKey.tab);
    await key(tester, LogicalKeyboardKey.enter);
    expect(changes.single, isEmpty);

    final field = tester.getRect(find.byType(RefractionMultiCombobox));
    await tester.tapAt(field.centerRight - const Offset(10, 0));
    await tester.pumpAndSettle();
    expect(find.byType(ListView), findsOneWidget);
  });

  testWidgets('typing narrows, Enter chooses and clears the text', (
    tester,
  ) async {
    await tester.pumpWidget(app(box()));
    await open(tester);
    await type(tester, ' tur ');
    expect(row('Alan Turing'), findsOneWidget);
    expect(row('Ada Lovelace'), findsNothing);
    await key(tester, LogicalKeyboardKey.enter);
    expect(changes.single, ['alan']);
    expect(queries, [' tur ', '']);
    expect(row('Ada Lovelace'), findsOneWidget);
    await type(tester, 'zzz');
    expect(find.text('No results'), findsOneWidget);
    // Nothing is active, so Enter chooses nothing.
    await key(tester, LogicalKeyboardKey.enter);
    expect(changes, hasLength(1));
  });

  testWidgets('arrows move round the ends and past disabled rows', (
    tester,
  ) async {
    await tester.pumpWidget(app(box()));
    await tester.tap(find.byType(TextField));
    await key(tester, LogicalKeyboardKey.escape);
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(isActive(tester, 'Grace Hopper'), isTrue);
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(isActive(tester, 'Ada Lovelace'), isTrue);
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(isActive(tester, 'Alan Turing'), isTrue);
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(isActive(tester, 'Ada Lovelace'), isTrue);
    await key(tester, LogicalKeyboardKey.end);
    expect(isActive(tester, 'Grace Hopper'), isTrue);
    await key(tester, LogicalKeyboardKey.home);
    expect(isActive(tester, 'Ada Lovelace'), isTrue);
  });

  testWidgets('Escape closes, then clears; the field keeps the focus', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(app(box(focusNode: focus)));
    await open(tester);
    await type(tester, 'a');
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.byType(ListView), findsNothing);
    expect(queries, ['a']);
    await key(tester, LogicalKeyboardKey.escape);
    expect(queries, ['a', '']);
    expect(focus.hasPrimaryFocus, isTrue);
    // With nothing left to do, Escape is for whatever is around.
    await key(tester, LogicalKeyboardKey.escape);
    expect(queries, hasLength(2));
  });

  testWidgets('Backspace in an empty field removes the last chip', (
    tester,
  ) async {
    await tester.pumpWidget(app(box(initial: [ada, alan])));
    await tester.tap(find.byType(TextField));
    await type(tester, 'x');
    await key(tester, LogicalKeyboardKey.backspace);
    expect(changes, isEmpty);
    await type(tester, '');
    await key(tester, LogicalKeyboardKey.backspace);
    expect(changes.single, ['ada']);
  });

  testWidgets('a press outside closes it, and so does moving on', (
    tester,
  ) async {
    await tester.pumpWidget(app(box()));
    await open(tester);
    await tester.tapAt(const Offset(5, 500));
    await tester.pumpAndSettle();
    expect(find.byType(ListView), findsNothing);

    await open(tester);
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    expect(find.byType(ListView), findsNothing);
  });

  testWidgets('the on-screen action key chooses the active row', (
    tester,
  ) async {
    await tester.pumpWidget(app(box()));
    await open(tester);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(changes.single, ['ada']);
    expect(find.byType(ListView), findsOneWidget);
  });

  testWidgets('no more than max can be chosen', (tester) async {
    await tester.pumpWidget(app(box(max: 1, initial: [alan])));
    await open(tester);
    expect(find.text('Maximum of 1 selected'), findsOneWidget);
    await tester.tap(row('Grace Hopper'));
    await tester.pumpAndSettle();
    expect(changes, isEmpty);
    expect(said(tester), ['Maximum of 1 selected']);
    // A disabled row is simply dead.
    await tester.tap(row('Away'));
    await tester.tap(row('Alan Turing'));
    await tester.pumpAndSettle();
    expect(changes.single, isEmpty);
  });

  testWidgets('what matches no label can be created', (tester) async {
    final made = <String>[];
    await tester.pumpWidget(
      app(
        box(
          onCreate: (query) {
            made.add(query);
            return query == 'later'
                ? null
                : RefractionMultiComboboxOption(value: query, label: query);
          },
        ),
      ),
    );
    await open(tester);
    await type(tester, 'alan turing');
    expect(find.textContaining('Create'), findsNothing);
    await type(tester, ' Hedy ');
    await tester.tap(find.text('Create "Hedy"'));
    await tester.pumpAndSettle();
    expect(changes.single, ['Hedy']);
    await type(tester, 'later');
    await key(tester, LogicalKeyboardKey.enter);
    expect(made, ['Hedy', 'later']);
    expect(changes, hasLength(1));
    // Moving keeps to the row that creates.
    await type(tester, 'a');
    await key(tester, LogicalKeyboardKey.end);
    expect(isActive(tester, 'Create "a"'), isTrue);
  });

  testWidgets('results from a server are shown as given, with loading', (
    tester,
  ) async {
    await tester.pumpWidget(app(box(filtersOptions: false, loading: true)));
    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    await tester.pump();
    expect(row('Alan Turing'), findsOneWidget);
    expect(find.text('Loading…'), findsOneWidget);
    await tester.pumpWidget(
      app(box(filtersOptions: false, options: const [grace])),
    );
    await tester.pumpAndSettle();
    expect(find.text('Loading…'), findsNothing);
    expect(row('Alan Turing'), findsNothing);
    expect(row('Grace Hopper'), findsOneWidget);
  });

  testWidgets('the spinner holds still without motion', (tester) async {
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: box(loading: true, options: const []),
          ),
        ),
      ),
    );
    await open(tester);
    expect(find.text('Loading…'), findsOneWidget);
    expect(find.text('No results'), findsNothing);
  });

  testWidgets('the caller can hold the selection and the text', (tester) async {
    await tester.pumpWidget(app(box(value: const [], query: 'al')));
    await open(tester);
    expect(row('Alan Turing'), findsOneWidget);
    expect(row('Grace Hopper'), findsNothing);
    await tester.tap(row('Alan Turing'));
    await tester.pumpAndSettle();
    // Nothing shows until the caller says so.
    expect(findLineIcon(RefractionIcons.close), findsNothing);
    expect(said(tester), isEmpty);

    await tester.pumpWidget(app(box(value: const [alan], query: 'gr')));
    await tester.pumpAndSettle();
    expect(findLineIcon(RefractionIcons.close), findsOneWidget);
    expect(row('Grace Hopper'), findsOneWidget);
    expect(said(tester), ['Alan Turing added. 1 selected.']);
    await tester.pumpWidget(app(box(value: const [], query: 'gr')));
    expect(said(tester), ['Alan Turing removed. 0 selected.']);
    await tester.pumpWidget(app(box(value: const [ada, grace], query: 'gr')));
    expect(said(tester), ['2 selected.']);
    await tester.pumpWidget(app(box(value: const [ada, grace], query: 'gr')));
    expect(said(tester), isEmpty);
  });

  testWidgets('a mouse moving over a row makes it active', (tester) async {
    await tester.pumpWidget(app(box()));
    await open(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(row('Grace Hopper')));
    await tester.pumpAndSettle();
    expect(isActive(tester, 'Grace Hopper'), isTrue);
  });

  testWidgets('disabled it cannot open, and an open list closes', (
    tester,
  ) async {
    await tester.pumpWidget(app(box(initial: [ada])));
    await open(tester);
    await tester.pumpWidget(app(box(initial: [ada], enabled: false)));
    await tester.pumpAndSettle();
    expect(find.byType(ListView), findsNothing);
    await tester.tap(find.byType(TextField), warnIfMissed: false);
    await tester.tap(findLineIcon(RefractionIcons.close));
    await tester.pumpAndSettle();
    expect(find.byType(ListView), findsNothing);
    expect(changes, isEmpty);
  });

  testWidgets('a long list scrolls to the active row and builds lazily', (
    tester,
  ) async {
    final many = [
      for (var i = 0; i < 500; i++)
        RefractionMultiComboboxOption(value: '$i', label: 'Item $i'),
    ];
    await tester.pumpWidget(app(box(options: many)));
    await open(tester);
    expect(row('Item 400'), findsNothing);
    await key(tester, LogicalKeyboardKey.end);
    expect(isActive(tester, 'Item 499'), isTrue);
    await key(tester, LogicalKeyboardKey.home);
    expect(isActive(tester, 'Item 0'), isTrue);
    // 384 with the edge around it.
    expect(tester.getSize(find.byType(ListView)).height, 382);
  });

  for (final direction in TextDirection.values) {
    testWidgets('the list lines up with the field, $direction', (tester) async {
      await tester.pumpWidget(app(box(), direction: direction));
      await open(tester);
      final field = tester.getRect(find.byType(RefractionMultiCombobox));
      final list = tester.getRect(find.byType(ListView));
      expect(list.left, moreOrLessEquals(field.left, epsilon: 2));
      expect(list.width, moreOrLessEquals(field.width, epsilon: 2));
      expect(list.top, greaterThan(field.bottom));
    });
  }

  testWidgets('near the bottom the list opens above', (tester) async {
    await tester.pumpWidget(app(box(), alignment: Alignment.bottomCenter));
    await open(tester);
    final field = tester.getRect(find.byType(RefractionMultiCombobox));
    expect(tester.getRect(find.byType(ListView)).bottom, lessThan(field.top));
  });

  testWidgets('large text in a narrow window does not overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(240, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(box(initial: [ada, grace]), scale: 2.5));
    await open(tester);
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.byType(ListView)).right, lessThanOrEqualTo(240));
  });

  testWidgets('a screen reader hears names, roles and states', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(box(initial: [ada])));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Remove Ada Lovelace')),
      isSemantics(isButton: true, isEnabled: true, hasTapAction: true),
    );
    // The chips are one group, and the text beside them is not in it.
    final group = find.semantics.byLabel('Selected');
    expect(group, findsOne);
    final inGroup = find.semantics.descendant(
      of: group,
      matching: find.semantics.byPredicate((node) => node.label != ''),
    );
    expect(inGroup.evaluate().map((node) => node.label), [
      'Ada Lovelace',
      'Remove Ada Lovelace',
    ]);
    await open(tester);
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('Reviewers'))),
      isSemantics(isTextField: true, hasExpandedState: true, isExpanded: true),
    );
    expect(
      tester.getSemantics(row('Ada Lovelace')),
      isSemantics(isButton: true, isSelected: true, isEnabled: true),
    );
    expect(
      tester.getSemantics(row('Away')),
      isSemantics(isButton: true, isEnabled: false),
    );
    handle.dispose();
  });

  test('stepping finds nothing when nothing can be chosen', () {
    expect(stepEnabled(const [], -1, 1), -1);
    expect(stepEnabled(const [false, false], 0, 1), -1);
    expect(stepEnabled(const [true, false, true], -1, -1), 2);
  });

  test('options are compared by value', () {
    expect(
      const RefractionMultiComboboxOption(value: 'ada', label: 'Other'),
      ada,
    );
    expect(
      const RefractionMultiComboboxOption(value: 'ada', label: 'x').hashCode,
      ada.hashCode,
    );
  });

  testWidgets('the field keeps its cursor keys and what is composing', (
    tester,
  ) async {
    TextEditingValue value() =>
        tester.widget<EditableText>(find.byType(EditableText)).controller.value;
    Future<void> shifted(LogicalKeyboardKey pressed) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await key(tester, pressed);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    }

    Future<void> compose(String text) async {
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
          composing: TextRange(start: 0, end: text.length),
        ),
      );
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(app(box(initial: [ada])));
    await open(tester);
    for (final pressed in [
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.home,
    ]) {
      await type(tester, 'al');
      await shifted(pressed);
      expect(value().selection.extentOffset, 0);
    }
    await compose('al');
    await key(tester, LogicalKeyboardKey.enter);
    expect(changes, isEmpty);
  });

  testWidgets('is as tall as its content, not as its room', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: Scaffold(
            body: Center(child: const RefractionMultiCombobox(options: [])),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(RefractionMultiCombobox)).height,
      lessThan(60),
    );
  });

  testWidgets('with a line of chips it stays as high as an input', (
    tester,
  ) async {
    for (final initial in const [
      <RefractionMultiComboboxOption>[],
      [ada, alan],
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        themed(
          RefractionMultiCombobox(options: people, initialValue: initial),
          width: 640,
          theme: RefractionThemeData.minimalLight(),
        ),
      );
      expect(
        tester.getSize(find.byType(RefractionMultiCombobox)).height,
        RefractionThemeData.minimalLight().controlHeightMd,
        reason: '${initial.length} chosen',
      );
    }
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('the text goes on beside the last chip while there is room', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const RefractionMultiCombobox(
          options: people,
          initialValue: [ada, alan, grace],
        ),
      ),
    );
    double middle(Finder finder) => tester.getCenter(finder).dy;
    final last = middle(find.text('Grace Hopper'));
    expect(last, greaterThan(middle(find.text('Ada Lovelace')) + 20));
    expect(middle(find.byType(TextField)), moreOrLessEquals(last, epsilon: 1));
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('starts with the initial value under either name', (
    tester,
  ) async {
    await tester.pumpWidget(app(box(initial: [ada])));
    expect(find.text('Ada Lovelace'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      app(
        const RefractionMultiCombobox(
          options: people,
          // ignore: deprecated_member_use_from_same_package
          defaultValue: [alan],
        ),
      ),
    );
    expect(find.text('Alan Turing'), findsOneWidget);
  });

  testWidgets('a held Enter chooses once', (tester) async {
    await tester.pumpWidget(app(box()));
    await open(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(changes, [
      ['ada'],
    ]);
  });

  testWidgets('invalid, its outline and ring say so, and so does a reader', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final colors = RefractionThemeData.minimalLight().colors;
    await tester.pumpWidget(app(box()));
    expect(outline(drawnBox(tester)).color, isNot(colors.destructiveText));
    await tester.pumpWidget(app(box(invalid: true)));
    await tester.pumpAndSettle();
    expect(outline(drawnBox(tester)).color, colors.destructiveText);
    expect(
      tester
          .getSemantics(find.bySemanticsLabel(RegExp('Reviewers')))
          .getSemanticsData()
          .validationResult,
      SemanticsValidationResult.invalid,
    );
    await open(tester);
    expect(
      ring(
        tester.widget(
          find
              .descendant(
                of: find.byType(FieldFrame),
                matching: find.byType(AnimatedContainer),
              )
              .first,
        ),
      )?.color,
      colors.destructiveText,
    );
    handle.dispose();
  });

  testWidgets('a field with an error makes it invalid', (tester) async {
    await tester.pumpWidget(
      app(RefractionField(label: 'Reviewers', error: 'Add one', child: box())),
    );
    expect(
      outline(drawnBox(tester, find.byType(TextField))).color,
      RefractionThemeData.minimalLight().colors.destructiveText,
    );
  });

  testWidgets('disabled, its chips keep their fill', (tester) async {
    BoxDecoration chip() =>
        tester
                .widget<DecoratedBox>(
                  find
                      .descendant(
                        of: find
                            .ancestor(
                              of: find.text('Ada Lovelace'),
                              matching: find.byType(Stack),
                            )
                            .first,
                        matching: find.byType(DecoratedBox),
                      )
                      .first,
                )
                .decoration
            as BoxDecoration;
    await tester.pumpWidget(app(box(initial: [ada], enabled: false)));
    expect(chip().color, RefractionThemeData.minimalLight().colors.muted);
  });

  testWidgets('its panel is never narrower than 160', (tester) async {
    await tester.pumpWidget(
      app(Align(child: SizedBox(width: 90, child: box()))),
    );
    await open(tester);
    // 160 with the edge around it.
    expect(tester.getSize(find.byType(ListView)).width, 158);
  });

  testWidgets('a line about the list stands close to its rows', (tester) async {
    await tester.pumpWidget(app(box(max: 1, initial: [alan], loading: true)));
    await tester.tap(find.byType(TextField));
    await tester.pump();
    // The spinner goes on, so it never settles.
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(Divider), findsNothing);
    final list = tester.getRect(find.byType(ListView));
    final full = tester.getRect(find.text('Maximum of 1 selected'));
    final loading = tester.getRect(find.text('Loading…'));
    expect(list.top - full.bottom, moreOrLessEquals(4));
    expect(loading.top - list.bottom, moreOrLessEquals(4));
  });

  testWidgets('its style colors the invalid outline and the lines', (
    tester,
  ) async {
    const wrong = Color(0xFF112233);
    const line = Color(0xFF445566);
    const style = RefractionMultiComboboxStyle(
      invalidColor: wrong,
      emptyColor: line,
      disabledOpacity: 0.3,
    );
    await tester.pumpWidget(
      app(
        const RefractionMultiCombobox(options: [], invalid: true, style: style),
      ),
    );
    expect(outline(drawnBox(tester)).color, wrong);
    await open(tester);
    expect(tester.widget<Text>(find.text('No results')).style?.color, line);
    await tester.pumpWidget(
      app(
        const RefractionMultiCombobox(
          options: [],
          enabled: false,
          style: style,
        ),
      ),
    );
    expect(
      tester.widget<FieldFrame>(find.byType(FieldFrame)).disabledOpacity,
      0.3,
    );
  });

  testWidgets("its style goes before the theme's, which goes before tokens", (
    tester,
  ) async {
    final tokens = RefractionThemeData.minimalLight();
    const own = Color(0xFF123456);
    const branded = Color(0xFF654321);
    Future<FieldFrame> drawn({bool inTheme = false, bool ownOne = false}) {
      return tester
          .pumpWidget(
            themed(
              RefractionMultiCombobox(
                options: people,
                value: const [alan],
                style: ownOne
                    ? const RefractionMultiComboboxStyle(borderColor: own)
                    : null,
              ),
              width: 320,
              theme: inTheme
                  ? tokens.copyWith(
                      componentStyles: const [
                        RefractionMultiComboboxStyle(
                          borderColor: branded,
                          chipForeground: branded,
                        ),
                      ],
                    )
                  : tokens,
            ),
          )
          .then((_) => tester.widget<FieldFrame>(find.byType(FieldFrame)));
    }

    Color? chip() => tester.widget<Text>(find.text('Alan Turing')).style?.color;

    expect((await drawn()).borderColor, isNull);
    expect(chip(), tokens.colors.foreground);
    expect((await drawn(inTheme: true)).borderColor, branded);
    expect(chip(), branded);
    expect((await drawn(inTheme: true, ownOne: true)).borderColor, own);
    expect(chip(), branded);
  });

  expectReadableInEveryTheme(
    'a multi combobox, empty and with chips',
    () => const Column(
      children: [
        RefractionMultiCombobox(options: people, placeholder: 'Add people'),
        RefractionMultiCombobox(
          options: people,
          initialValue: [ada, alan, grace],
          placeholder: 'Add people',
        ),
      ],
    ),
  );

  for (final (name, child) in const [
    (
      'its rows',
      RefractionMultiCombobox(
        options: [ada, alan, grace],
        initialValue: [alan],
      ),
    ),
    ('nothing found', RefractionMultiCombobox(options: [])),
    ('loading', RefractionMultiCombobox(options: [], loading: true)),
    (
      'no more to choose',
      RefractionMultiCombobox(options: [ada], initialValue: [ada], max: 1),
    ),
  ]) {
    expectReadableWhenOpen('a multi combobox that shows $name', () => child, (
      tester,
    ) async {
      await tester.tap(find.byType(TextField));
      await tester.pump();
    });
  }
}
