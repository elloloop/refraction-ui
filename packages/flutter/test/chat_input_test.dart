import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: child),
      ),
    );
  }

  group('RefractionRichChatInput', () {
    testWidgets('renders placeholder and icon slots', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionRichChatInput(
            placeholder: 'Send a message...',
            prefixIcon: Icon(Icons.add),
            suffixIcon: Icon(Icons.send),
          ),
        ),
      );

      expect(find.text('Send a message...'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(find.byIcon(Icons.send), findsOneWidget);
    });

    testWidgets('forwards keystrokes to onChanged', (
      WidgetTester tester,
    ) async {
      String typed = '';
      await tester.pumpWidget(
        buildApp(RefractionRichChatInput(onChanged: (text) => typed = text)),
      );

      await tester.enterText(find.byType(TextField), 'hello');
      expect(typed, 'hello');
    });

    testWidgets('Enter submits the text and clears the field', (
      WidgetTester tester,
    ) async {
      String? submitted;
      await tester.pumpWidget(
        buildApp(
          RefractionRichChatInput(onSubmitted: (text) => submitted = text),
        ),
      );

      await tester.enterText(find.byType(TextField), 'ship it');
      await tester.tap(find.byType(TextField));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(submitted, 'ship it');
      expect(find.text('ship it'), findsNothing);
    });

    testWidgets('Enter does not submit while a word is composed', (
      tester,
    ) async {
      String? submitted;
      await tester.pumpWidget(
        buildApp(
          RefractionRichChatInput(onSubmitted: (value) => submitted = value),
        ),
      );
      await tester.showKeyboard(find.byType(TextField));
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 'にほん',
          selection: TextSelection.collapsed(offset: 3),
          composing: TextRange(start: 0, end: 3),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(submitted, isNull);
    });

    testWidgets('whitespace-only submissions are ignored', (
      WidgetTester tester,
    ) async {
      var calls = 0;
      await tester.pumpWidget(
        buildApp(RefractionRichChatInput(onSubmitted: (_) => calls++)),
      );

      await tester.enterText(find.byType(TextField), '   ');
      await tester.tap(find.byType(TextField));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(calls, 0);
    });
  });

  expectReadableInEveryTheme(
    'a chat input, empty, filled and with icons',
    () => Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        spacing: 16,
        children: [
          const RefractionRichChatInput(),
          RefractionRichChatInput(
            controller: TextEditingController(text: 'Two lines\nof words'),
            prefixIcon: const Icon(Icons.add),
            suffixIcon: RefractionButton(
              size: RefractionButtonSize.sm,
              onPressed: () {},
              child: const Text('Send'),
            ),
          ),
        ],
      ),
    ),
  );

  testWidgets('its own style wins over the one of the theme, field by field', (
    tester,
  ) async {
    const themed = Color(0xFF112233);
    const own = Color(0xFF445566);
    Future<void> show([RefractionRichChatInputStyle? style]) =>
        tester.pumpWidget(
          MaterialApp(
            home: RefractionTheme(
              data: RefractionThemeData.light().copyWith(
                componentStyles: const [
                  RefractionRichChatInputStyle(
                    foreground: themed,
                    placeholderColor: themed,
                    textStyle: TextStyle(fontSize: 17),
                  ),
                ],
              ),
              child: Scaffold(body: RefractionRichChatInput(style: style)),
            ),
          ),
        );
    TextField field() => tester.widget<TextField>(find.byType(TextField));

    await show();
    expect(field().style!.color, themed);
    expect(field().style!.fontSize, 17);
    expect(field().decoration!.hintStyle!.color, themed);

    await show(const RefractionRichChatInputStyle(foreground: own));
    expect(field().style!.color, own);
    expect(field().style!.fontSize, 17);
    expect(field().decoration!.hintStyle!.color, themed);
  });

  testWidgets('it shows where the keyboard is, and keeps its size', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(const RefractionRichChatInput(suffixIcon: Icon(Icons.send))),
    );
    final size = tester.getSize(find.byType(RefractionRichChatInput));
    BorderSide? ring() {
      final frame = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byType(RefractionRichChatInput),
          matching: find.byType(AnimatedContainer),
        ),
      );
      final box = frame.foregroundDecoration! as BoxDecoration;
      return (box.border as Border?)?.top;
    }

    expect(ring(), isNull);
    // Anywhere in the frame puts the cursor in the text.
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    expect(ring()!.color, RefractionThemeData.light().colors.ring);
    expect(tester.getSize(find.byType(RefractionRichChatInput)), size);
  });

  testWidgets('an icon is level with the last line', (tester) async {
    await tester.pumpWidget(
      buildApp(
        RefractionRichChatInput(
          controller: TextEditingController(text: 'one\ntwo\nthree'),
          prefixIcon: const Icon(Icons.add),
        ),
      ),
    );
    final field = tester.getRect(find.byType(TextField));
    final icon = tester.getCenter(find.byIcon(Icons.add));
    final line = RefractionThemeData.light().resolvedTypography.body;
    final middle = field.bottom - 8 - line.fontSize! * line.height! / 2;
    expect(icon.dy, closeTo(middle, 1));
  });

  testWidgets('its text is spaced like all other text', (tester) async {
    await tester.pumpWidget(
      buildApp(const RefractionRichChatInput(placeholder: 'Message')),
    );
    final text = tester.widget<EditableText>(find.byType(EditableText)).style;
    expect(text.letterSpacing, 0);
    final hint = tester.widget<TextField>(find.byType(TextField)).decoration!;
    expect(hint.hintStyle!.letterSpacing, 0);
  });

  testWidgets('it follows another controller, and leaves it to its owner', (
    tester,
  ) async {
    final given = TextEditingController(text: 'given');
    addTearDown(given.dispose);
    final heard = <String>[];
    Widget app(TextEditingController? controller) => buildApp(
      RefractionRichChatInput(controller: controller, onChanged: heard.add),
    );
    await tester.pumpWidget(app(null));
    await tester.pumpWidget(app(given));
    expect(find.text('given'), findsOneWidget);
    await tester.pumpWidget(app(null));
    given.text = 'elsewhere';
    expect(heard, isEmpty);
    await tester.enterText(find.byType(TextField), 'own');
    expect(heard.last, 'own');
    await tester.pumpWidget(const SizedBox());
    expect(() => given.text = 'still there', returnsNormally);
  });
  testWidgets('a field with text keeps its name, and a caret is no change', (
    tester,
  ) async {
    final changes = <String>[];
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light(),
          child: Scaffold(
            body: RefractionRichChatInput(
              controller: controller,
              onChanged: changes.add,
            ),
          ),
        ),
      ),
    );
    controller.text = 'hello';
    controller.selection = const TextSelection.collapsed(offset: 1);
    await tester.pumpAndSettle();
    expect(changes, ['hello']);
    expect(find.bySemanticsLabel(RegExp('Message')), findsWidgets);
  });
}
