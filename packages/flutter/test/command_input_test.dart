import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget buildTestWidget({
    TextEditingController? controller,
    List<CommandTrigger> triggers = const [],
    Widget Function(
      BuildContext context,
      String trigger,
      String search,
      VoidCallback close,
    )?
    popoverBuilder,
    void Function(String trigger, String search)? onCommandCommit,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: RefractionTheme(
          data: RefractionThemeData.light(),
          child: RefractionCommandInput(
            controller: controller,
            placeholder: 'Type a command...',
            triggers: triggers,
            popoverBuilder: popoverBuilder,
            onCommandCommit: onCommandCommit,
          ),
        ),
      ),
    );
  }

  testWidgets('renders input correctly', (tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.byType(EditableText), findsOneWidget);
    expect(find.text('Type a command...'), findsOneWidget);
  });

  testWidgets('detects command trigger and shows popover', (tester) async {
    final triggers = [CommandTrigger(char: '@')];

    bool popoverShown = false;
    String detectedTrigger = '';
    String detectedSearch = '';

    await tester.pumpWidget(
      buildTestWidget(
        triggers: triggers,
        popoverBuilder: (context, trigger, search, close) {
          popoverShown = true;
          detectedTrigger = trigger;
          detectedSearch = search;
          return const Text('Popover Content');
        },
      ),
    );

    // Type '@'
    await tester.enterText(find.byType(EditableText), '@a');
    await tester.pumpAndSettle();

    // Manually updating selection to simulate typing
    final controller = tester
        .widget<EditableText>(find.byType(EditableText))
        .controller;
    controller.selection = const TextSelection.collapsed(offset: 2);
    await tester.pumpAndSettle();

    expect(popoverShown, isTrue);
    expect(detectedTrigger, equals('@'));
    expect(detectedSearch, equals('a'));
    expect(find.text('Popover Content'), findsOneWidget);
  });

  testWidgets('closes popover when trigger is erased', (tester) async {
    final triggers = [CommandTrigger(char: '/')];

    await tester.pumpWidget(
      buildTestWidget(
        triggers: triggers,
        popoverBuilder: (context, trigger, search, close) {
          return const Text('Command List');
        },
      ),
    );

    await tester.showKeyboard(find.byType(EditableText));
    await tester.pumpAndSettle();

    // Type trigger
    await tester.enterText(find.byType(EditableText), '/help');
    await tester.pumpAndSettle();

    // Manually updating selection to simulate typing
    final controller = tester
        .widget<EditableText>(find.byType(EditableText))
        .controller;
    controller.selection = const TextSelection.collapsed(offset: 5);
    await tester.pumpAndSettle();

    expect(find.text('Command List'), findsOneWidget);

    // Erase trigger
    await tester.enterText(find.byType(EditableText), '');
    await tester.pumpAndSettle();
    controller.selection = const TextSelection.collapsed(offset: 0);
    await tester.pumpAndSettle();

    expect(find.text('Command List'), findsNothing);
  });

  const at = CommandTrigger(char: '@');

  Widget people(
    BuildContext context,
    String trigger,
    String search,
    VoidCallback close,
  ) => Row(
    key: const Key('people'),
    children: [
      Text('$trigger$search'),
      TextButton(
        onPressed: () => RefractionCommandInput.replace(context, '@alan '),
        child: const Text('Pick'),
      ),
      TextButton(onPressed: close, child: const Text('Close')),
    ],
  );

  final popover = find.byKey(const Key('people'));
  final field = find.byType(RefractionCommandInput);

  void type(WidgetTester tester, String text, [int? caret]) =>
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: caret ?? text.length),
        ),
      );

  testWidgets('grows with its text, and Enter makes a line break in it', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      themed(
        RefractionCommandInput(controller: controller, triggers: const [at]),
        width: 400,
      ),
    );
    final height = tester.getSize(field).height;
    expect(height, RefractionThemeData.minimalLight().controlHeightMd);

    await tester.showKeyboard(field);
    type(tester, 'a\nb\nc');
    await tester.pumpAndSettle();
    expect(controller.text, 'a\nb\nc');
    expect(tester.getSize(field).height, greaterThan(height));
  });

  testWidgets('Enter tells the word, on every keyboard, and types nothing', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final commits = <(String, String)>[];
    // It needs no popover.
    await tester.pumpWidget(
      themed(
        RefractionCommandInput(
          controller: controller,
          triggers: const [at],
          onCommandCommit: (trigger, search) => commits.add((trigger, search)),
        ),
      ),
    );
    await tester.showKeyboard(field);
    type(tester, 'ask @ada');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(commits, [('@', 'ada')]);

    // A phone types a line break.
    type(tester, 'ask @adam');
    type(tester, 'ask @adam\n');
    expect(commits, [('@', 'ada'), ('@', 'adam')]);
    expect(controller.text, 'ask @adam');

    // Nothing is being typed any more, so the next one is a line break.
    type(tester, 'ask @adam\n');
    expect(commits, hasLength(2));
    expect(controller.text, 'ask @adam\n');
  });

  testWidgets('a commit may change the text itself', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      themed(
        RefractionCommandInput(
          controller: controller,
          triggers: const [at],
          onCommandCommit: (_, _) => controller.clear(),
        ),
      ),
    );
    await tester.showKeyboard(field);
    type(tester, '@ada');
    type(tester, '@ada\n');
    expect(controller.text, '');
  });

  testWidgets('Escape gives the word up until more is typed', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var given = 0;
    await tester.pumpWidget(
      themed(
        RefractionCommandInput(
          controller: controller,
          triggers: const [at],
          popoverBuilder: people,
          onCommandCancel: () => given++,
        ),
      ),
    );
    await tester.showKeyboard(field);
    type(tester, '@ad');
    await tester.pump();
    expect(popover, findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(popover, findsNothing);
    expect(given, 1);

    controller.selection = const TextSelection.collapsed(offset: 2);
    await tester.pump();
    expect(popover, findsNothing);

    type(tester, '@ada');
    await tester.pump();
    expect(popover, findsOneWidget);
  });

  testWidgets('follows the caret through the word, and closes when it leaves', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final changes = <String>[];
    await tester.pumpWidget(
      themed(
        RefractionCommandInput(
          controller: controller,
          triggers: const [at],
          popoverBuilder: people,
          onChanged: changes.add,
        ),
      ),
    );
    await tester.showKeyboard(field);
    type(tester, 'ask @ada');
    controller.selection = const TextSelection.collapsed(offset: 6);
    await tester.pump();
    expect(find.text('@a'), findsOneWidget);

    controller.selection = const TextSelection.collapsed(offset: 2);
    await tester.pump();
    expect(popover, findsNothing);
    controller.selection = const TextSelection.collapsed(offset: 8);
    await tester.pump();
    expect(popover, findsNothing);
    // The text is still the same.
    expect(changes, ['ask @ada']);
  });

  testWidgets('a press elsewhere closes it, one in the popover does not', (
    tester,
  ) async {
    var given = 0;
    await tester.pumpWidget(
      themed(
        RefractionCommandInput(
          triggers: const [at],
          popoverBuilder: people,
          onCommandCancel: () => given++,
        ),
        width: 400,
      ),
    );
    await tester.showKeyboard(field);
    type(tester, 'ask @ad');
    await tester.pump();
    await tester.tap(find.text('@ad'));
    await tester.pump();
    expect(popover, findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pump();
    expect(popover, findsNothing);
    expect(given, 0);

    type(tester, '@ada');
    await tester.pump();
    await tester.tapAt(const Offset(5, 5));
    await tester.pump();
    expect(popover, findsNothing);
    expect(given, 1);
  }, variant: TargetPlatformVariant.all());

  testWidgets('replaces the word at the caret and nothing else', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final changes = <String>[];
    await tester.pumpWidget(
      themed(
        RefractionCommandInput(
          controller: controller,
          triggers: const [at],
          popoverBuilder: people,
          onChanged: changes.add,
        ),
      ),
    );
    await tester.showKeyboard(field);
    // The same letters stand earlier in the text, and more text follows.
    type(tester, '@al and @al are here', 11);
    await tester.pump();
    await tester.tap(find.text('Pick'));
    await tester.pump();
    expect(controller.text, '@al and @alan  are here');
    expect(controller.selection.extentOffset, '@al and @alan '.length);
    expect(changes, ['@al and @al are here', '@al and @alan  are here']);
    expect(popover, findsNothing);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
  });

  group('the popover', () {
    Widget placed(
      Alignment alignment, {
      double? popoverWidth,
      TextDirection direction = TextDirection.ltr,
    }) => MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Directionality(
          textDirection: direction,
          child: Scaffold(
            body: Align(
              alignment: alignment,
              child: SizedBox(
                width: 400,
                child: RefractionCommandInput(
                  triggers: const [at],
                  popoverWidth: popoverWidth,
                  popoverBuilder: (_, _, _, _) =>
                      const SizedBox(key: Key('popover'), height: 120),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    Rect opened(WidgetTester tester) =>
        tester.getRect(find.byKey(const Key('popover')));

    testWidgets('is as wide as the field and below it', (tester) async {
      await tester.pumpWidget(placed(Alignment.center));
      await tester.showKeyboard(field);
      type(tester, 'ask @a');
      await tester.pumpAndSettle();
      final box = tester.getRect(field);
      expect(opened(tester), Rect.fromLTWH(box.left, box.bottom + 4, 400, 120));
    });

    testWidgets('is above a field at the bottom of the window', (tester) async {
      await tester.pumpWidget(placed(Alignment.bottomCenter));
      await tester.showKeyboard(field);
      type(tester, '@a');
      await tester.pumpAndSettle();
      expect(opened(tester).bottom, tester.getRect(field).top - 4);
    });

    for (final (direction, word, longer) in [
      (TextDirection.ltr, '@a', 'ask @a'),
      (TextDirection.rtl, '@א', 'שלום @א'),
    ]) {
      testWidgets('with a width is at the caret, ${direction.name}', (
        tester,
      ) async {
        await tester.pumpWidget(
          placed(Alignment.center, popoverWidth: 160, direction: direction),
        );
        await tester.showKeyboard(field);
        type(tester, word);
        await tester.pumpAndSettle();
        final box = tester.getRect(field);
        final near = opened(tester);
        expect(near.width, 160);
        expect(near.top, lessThan(box.bottom + 4));
        expect(near.top, greaterThan(box.center.dy));

        type(tester, longer);
        await tester.pumpAndSettle();
        final ltr = direction == TextDirection.ltr;
        expect(
          opened(tester).left - near.left,
          ltr ? greaterThan(0) : lessThan(0),
        );
      });
    }
  });

  testWidgets('its own style wins over the theme, and that over an input', (
    tester,
  ) async {
    Future<RefractionTextareaStyle> look(
      List<RefractionComponentStyle<dynamic>> styles, [
      RefractionCommandInputStyle? own,
    ]) async {
      await tester.pumpWidget(
        themed(
          RefractionCommandInput(style: own),
          theme: RefractionThemeData.minimalLight().copyWith(
            componentStyles: styles,
          ),
        ),
      );
      return tester
          .widget<RefractionTextarea>(find.byType(RefractionTextarea))
          .style!;
    }

    const input = RefractionInputStyle(background: Colors.pink, height: 50);
    const themeOwn = RefractionCommandInputStyle(background: Colors.teal);

    expect((await look(const [input])).background, Colors.pink);
    final both = await look(const [input, themeOwn]);
    expect(both.background, Colors.teal);
    expect(both.minHeight, 50);
    final own = await look(const [
      input,
      themeOwn,
    ], const RefractionCommandInputStyle(background: Colors.amber));
    expect(own.background, Colors.amber);
  });

  testWidgets('can be disabled and invalid', (tester) async {
    await tester.pumpWidget(
      themed(const RefractionCommandInput(disabled: true, invalid: true)),
    );
    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.enabled, isFalse);
    expect(
      tester
          .widget<RefractionTextarea>(find.byType(RefractionTextarea))
          .invalid,
      isTrue,
    );
  });

  testWidgets('takes another controller while a word is being typed', (
    tester,
  ) async {
    final first = TextEditingController();
    final second = TextEditingController(text: 'Other');
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    Widget app(TextEditingController controller) => themed(
      RefractionCommandInput(
        controller: controller,
        triggers: const [at],
        popoverBuilder: people,
      ),
    );
    await tester.pumpWidget(app(first));
    await tester.showKeyboard(field);
    type(tester, '@a');
    await tester.pump();
    expect(popover, findsOneWidget);
    await tester.pumpWidget(app(second));
    expect(popover, findsNothing);
    expect(find.text('Other'), findsOneWidget);
  });

  expectReadableInEveryTheme(
    'a command input',
    () => const Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        spacing: 16,
        children: [
          RefractionCommandInput(placeholder: 'Write a comment'),
          RefractionCommandInput(placeholder: 'Write a comment', invalid: true),
        ],
      ),
    ),
  );

  testWidgets('text that the app sets is not typing', (tester) async {
    final text = TextEditingController();
    addTearDown(text.dispose);
    final typed = <String>[];
    await tester.pumpWidget(
      themed(
        RefractionCommandInput(
          controller: text,
          triggers: const [CommandTrigger(char: '@')],
          onChanged: typed.add,
          popoverBuilder: (context, trigger, search, close) =>
              const Text('popover'),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    text.value = const TextEditingValue(
      text: '@ada',
      selection: TextSelection.collapsed(offset: 4),
    );
    await tester.pump();
    expect(typed, isEmpty);
    expect(find.text('popover'), findsNothing);
    await tester.enterText(find.byType(TextField), '@al');
    await tester.pump();
    expect(typed, ['@al']);
    expect(find.text('popover'), findsOneWidget);
    text.clear();
    await tester.pump();
    expect(typed, ['@al']);
    expect(find.text('popover'), findsNothing);
  });

  testWidgets('lines are 20 high, and the field has the name given to it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(const RefractionCommandInput(semanticLabel: 'Reply')),
    );
    final one = tester.getSize(find.byType(RefractionTextarea)).height;
    await tester.enterText(find.byType(TextField), 'a\nb\nc');
    await tester.pump();
    expect(one, 40);
    expect(tester.getSize(find.byType(RefractionTextarea)).height, 80);
    expect(find.bySemanticsLabel(RegExp('Reply')), findsOneWidget);
    semantics.dispose();
  });
}
