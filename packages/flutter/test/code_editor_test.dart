import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget buildTestWidget(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: Center(child: child)),
      ),
    );
  }

  testWidgets('RefractionCodeEditor renders correctly with default props', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestWidget(const RefractionCodeEditor()));

    // It should render the plaintext language label
    expect(find.text('Plaintext'), findsOneWidget);
    // It should render the editable text
    expect(find.byType(EditableText), findsOneWidget);
  });

  testWidgets('RefractionCodeEditor uses provided controller and placeholder', (
    WidgetTester tester,
  ) async {
    final controller = TextEditingController(text: 'print("Hello");');
    await tester.pumpWidget(
      buildTestWidget(
        RefractionCodeEditor(
          controller: controller,
          language: 'python',
          placeholder: 'Enter code here',
        ),
      ),
    );

    expect(find.text('Python'), findsOneWidget);
    expect(find.text('print("Hello");'), findsOneWidget);
  });

  testWidgets('RefractionCodeEditor actions are rendered and clickable', (
    WidgetTester tester,
  ) async {
    bool clicked = false;
    await tester.pumpWidget(
      buildTestWidget(
        RefractionCodeEditor(
          language: 'typescript',
          actions: [
            RefractionCodeEditorAction(
              label: 'Copy',
              onClick: () {
                clicked = true;
              },
            ),
          ],
        ),
      ),
    );

    expect(find.text('TypeScript'), findsOneWidget);
    final copyButton = find.text('Copy');
    expect(copyButton, findsOneWidget);

    await tester.tap(copyButton);
    await tester.pumpAndSettle();

    expect(clicked, isTrue);
  });

  testWidgets('RefractionCodeEditor readOnly prevents input', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestWidget(
        const RefractionCodeEditor(readOnly: true, language: 'javascript'),
      ),
    );

    final editableText = tester.widget<EditableText>(find.byType(EditableText));
    expect(editableText.readOnly, isTrue);
  });

  testWidgets('RefractionCodeEditor triggers onChanged callback', (
    WidgetTester tester,
  ) async {
    String value = '';
    await tester.pumpWidget(
      buildTestWidget(
        RefractionCodeEditor(
          onChanged: (val) {
            value = val;
          },
        ),
      ),
    );

    await tester.enterText(find.byType(EditableText), 'const x = 1;');
    await tester.pumpAndSettle();

    expect(value, 'const x = 1;');
  });

  testWidgets(
    'Its style beats the style of the theme, which beats the tokens',
    (tester) async {
      Color? fill() {
        final frame = tester.widget<AnimatedContainer>(
          find.byType(AnimatedContainer),
        );
        return (frame.decoration! as BoxDecoration).color;
      }

      TextStyle code() =>
          tester.widget<EditableText>(find.byType(EditableText)).style;

      Future<void> show(
        RefractionThemeData data, [
        RefractionCodeEditorStyle? style,
      ]) => tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: data,
            child: Scaffold(body: RefractionCodeEditor(style: style)),
          ),
        ),
      );

      final tokens = RefractionThemeData.light();
      await show(tokens);
      expect(fill(), tokens.colors.background);
      expect(code().fontSize, tokens.resolvedTypography.body.fontSize);

      const red = Color(0xFFAA0000);
      const blue = Color(0xFF0000AA);
      final themed = tokens.copyWith(
        componentStyles: const [
          RefractionCodeEditorStyle(
            background: red,
            codeStyle: TextStyle(fontSize: 18, height: 2),
          ),
        ],
      );
      await show(themed);
      await tester.pumpAndSettle();
      expect(fill(), red);
      expect(code().fontSize, 18);

      await show(
        themed,
        const RefractionCodeEditorStyle(
          background: blue,
          codeStyle: TextStyle(fontSize: 20),
        ),
      );
      await tester.pumpAndSettle();
      expect(fill(), blue);
      expect(code().fontSize, 20);
      expect(code().height, 2);
    },
  );

  testWidgets('The frame shows that the code has the focus', (tester) async {
    await tester.pumpWidget(buildTestWidget(const RefractionCodeEditor()));
    Border? ring() =>
        (tester
                        .widget<AnimatedContainer>(
                          find.byType(AnimatedContainer),
                        )
                        .foregroundDecoration!
                    as BoxDecoration)
                .border
            as Border?;

    expect(ring(), isNull);
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(ring()!.top.color, RefractionThemeData.light().colors.ring);
  });

  testWidgets('Keeps working when its controller is taken away', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'one');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      buildTestWidget(RefractionCodeEditor(controller: controller)),
    );
    await tester.pumpWidget(buildTestWidget(const RefractionCodeEditor()));
    await tester.enterText(find.byType(EditableText), 'two');
    expect(controller.text, 'one');
    expect(find.text('two'), findsOneWidget);
  });

  group('Tab', () {
    Future<(TextEditingController, FocusNode, List<String>)> show(
      WidgetTester tester, {
      bool readOnly = false,
    }) async {
      final controller = TextEditingController(text: 'a\nb');
      final after = FocusNode();
      final heard = <String>[];
      addTearDown(controller.dispose);
      addTearDown(after.dispose);
      await tester.pumpWidget(
        themed(
          Column(
            children: [
              RefractionCodeEditor(
                controller: controller,
                readOnly: readOnly,
                onChanged: heard.add,
              ),
              Focus(
                focusNode: after,
                child: const SizedBox.square(dimension: 10),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(EditableText));
      controller.selection = const TextSelection.collapsed(offset: 2);
      await tester.pump();
      return (controller, after, heard);
    }

    testWidgets('indents where the caret is, and leaves it behind the indent', (
      tester,
    ) async {
      final (controller, after, heard) = await show(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(controller.text, 'a\n  b');
      expect(controller.selection, const TextSelection.collapsed(offset: 4));
      expect(heard, ['a\n  b']);
      expect(after.hasFocus, isFalse);
    });

    testWidgets('moves on after Escape', (tester) async {
      final (controller, after, _) = await show(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(controller.text, 'a\nb');
      expect(after.hasFocus, isTrue);
    });

    testWidgets('moves on from code that cannot be changed', (tester) async {
      final (controller, after, _) = await show(tester, readOnly: true);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(controller.text, 'a\nb');
      expect(after.hasFocus, isTrue);
    });
  });

  testWidgets('It keeps its own code, which starts as the initial one', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestWidget(const RefractionCodeEditor(initialValue: 'one')),
    );
    expect(find.text('one'), findsOneWidget);
  });

  testWidgets('It is called after its language, or as it is told', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestWidget(const RefractionCodeEditor(language: 'python')),
    );
    expect(find.bySemanticsLabel('Code editor - Python'), findsOneWidget);
    await tester.pumpWidget(
      buildTestWidget(
        const RefractionCodeEditor(language: 'python', semanticLabel: 'Query'),
      ),
    );
    expect(find.bySemanticsLabel('Query'), findsOneWidget);
    expect(find.bySemanticsLabel('Code editor - Python'), findsNothing);
    handle.dispose();
  });

  testWidgets('It is drawn in the theme it is given, in its size', (
    tester,
  ) async {
    final dark = RefractionThemeData.dark();
    await tester.pumpWidget(
      buildTestWidget(
        RefractionCodeEditor(theme: dark, size: RefractionCodeEditorSize.lg),
      ),
    );
    final code = tester.widget<EditableText>(find.byType(EditableText)).style;
    expect(code.color, dark.colors.foreground);
    expect(code.fontSize, 16);
    // Lines are whole pixels high: 1.6 of 16 is drawn as 26.
    expect(code.height! * 16, 26);
  });

  testWidgets(
    'Its header is 36 high and its code at least 200, as on the web',
    (tester) async {
      await tester.pumpWidget(buildTestWidget(const RefractionCodeEditor()));
      final frame = tester.getRect(find.byType(RefractionCodeEditor));
      expect(frame.height, 1 + 36 + 200 + 1);
      expect(tester.getTopLeft(find.byType(TextField)).dy - frame.top, 37 + 12);
    },
  );

  testWidgets('The code runs from left to right on every page', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionCodeEditor(initialValue: 'a();'),
        direction: TextDirection.rtl,
      ),
    );
    final code = tester.widget<EditableText>(find.byType(EditableText));
    expect(code.textDirection, TextDirection.ltr);
    expect(code.textAlign, TextAlign.left);
  });

  testWidgets('One that is read only has no shadow and a quieter placeholder', (
    tester,
  ) async {
    const quiet = Color(0xFF123456);
    List<BoxShadow>? shadow() =>
        (tester
                    .widget<AnimatedContainer>(find.byType(AnimatedContainer))
                    .decoration!
                as BoxDecoration)
            .boxShadow;
    await tester.pumpWidget(buildTestWidget(const RefractionCodeEditor()));
    expect(shadow(), RefractionThemeData.light().elevationSm);
    await tester.pumpWidget(
      buildTestWidget(
        const RefractionCodeEditor(
          readOnly: true,
          placeholder: 'No code yet',
          style: RefractionCodeEditorStyle(
            placeholderColor: Color(0xFFAA0000),
            readOnlyPlaceholderColor: quiet,
          ),
        ),
      ),
    );
    expect(shadow(), isNull);
    expect(tester.widget<Text>(find.text('No code yet')).style!.color, quiet);
  });

  testWidgets('A long name of a language leaves room for the actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestWidget(
        SizedBox(
          width: 240,
          child: RefractionCodeEditor(
            language: 'a-language-with-a-name-that-does-not-fit',
            actions: [
              RefractionCodeEditorAction(label: 'Format', onClick: () {}),
              RefractionCodeEditorAction(label: 'Copy', onClick: () {}),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Copy'), findsOneWidget);
  });

  expectReadableInEveryTheme('A code editor', () {
    final actions = [
      RefractionCodeEditorAction(label: 'Format', onClick: () {}),
      RefractionCodeEditorAction(label: 'Copy', onClick: () {}),
    ];
    return Column(
      children: [
        RefractionCodeEditor(language: 'sql', actions: actions),
        RefractionCodeEditor(
          language: 'dart',
          placeholder: 'Type some code',
          actions: actions,
        ),
        const RefractionCodeEditor(
          language: 'python',
          placeholder: 'No code yet',
          readOnly: true,
        ),
      ],
    );
  });

  testWidgets('a style can correct one size', (tester) async {
    const style = RefractionCodeEditorStyle(
      codeStyle: TextStyle(fontSize: 14),
      sizes: {
        RefractionCodeEditorSize.sm: RefractionCodeEditorStyle(
          codeStyle: TextStyle(fontSize: 10),
        ),
      },
    );
    double fontSize() =>
        tester.widget<EditableText>(find.byType(EditableText)).style.fontSize!;
    await tester.pumpWidget(
      buildTestWidget(const RefractionCodeEditor(style: style)),
    );
    expect(fontSize(), 14);
    await tester.pumpWidget(
      buildTestWidget(
        const RefractionCodeEditor(
          size: RefractionCodeEditorSize.sm,
          style: style,
        ),
      ),
    );
    expect(fontSize(), 10);
  });

  Future<void> pumpEditor(WidgetTester tester, Widget child) =>
      tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.minimalLight(),
            child: Scaffold(
              body: Align(alignment: Alignment.topLeft, child: child),
            ),
          ),
        ),
      );

  testWidgets('Long code scrolls inside and the editor stays as high', (
    tester,
  ) async {
    Future<double> heightOf(String code) async {
      await pumpEditor(
        tester,
        RefractionCodeEditor(key: ValueKey(code), initialValue: code),
      );
      return tester.getSize(find.byType(RefractionCodeEditor)).height;
    }

    final short = await heightOf('a');
    expect(await heightOf(List.filled(40, 'a').join('\n')), short);
  });

  testWidgets('The placeholder is a hint, no part of the name', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpEditor(
      tester,
      const RefractionCodeEditor(language: 'sql', placeholder: 'Write a query'),
    );
    final field = tester.getSemantics(find.byType(TextField));
    expect(field.label, 'Code editor - SQL');
    expect(field.hint, 'Write a query');
    expect(find.text('Write a query'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'SELECT');
    await tester.pump();
    expect(find.text('Write a query'), findsNothing);
    handle.dispose();
  });

  testWidgets('A tab reaches the next stop and stays a tab', (tester) async {
    await pumpEditor(
      tester,
      const RefractionCodeEditor(initialValue: '\ta\nab\nb\tc'),
    );
    final field = tester.state<EditableTextState>(find.byType(EditableText));
    expect(field.textEditingValue.text, '\ta\nab\nb\tc');
    double leftOf(int offset) => field.renderEditable
        .getLocalRectForCaret(TextPosition(offset: offset))
        .left;
    // Two columns, whether the tab starts the line or follows a letter.
    final two = leftOf(5) - leftOf(3);
    expect(leftOf(1) - leftOf(0), moreOrLessEquals(two, epsilon: 0.5));
    expect(leftOf(8) - leftOf(6), moreOrLessEquals(two, epsilon: 0.5));
  });

  testWidgets('The field keeps its state as the placeholder goes and comes', (
    tester,
  ) async {
    await pumpEditor(
      tester,
      const RefractionCodeEditor(placeholder: 'Write a query'),
    );
    final field = tester.state(find.byType(EditableText));
    await tester.enterText(find.byType(TextField), 'SELECT');
    await tester.pump();
    expect(tester.state(find.byType(EditableText)), same(field));
    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    expect(tester.state(find.byType(EditableText)), same(field));
  });

  testWidgets('The ring of an action lies inside the frame', (tester) async {
    await pumpEditor(
      tester,
      RefractionCodeEditor(
        actions: [RefractionCodeEditorAction(label: 'Run', onClick: () {})],
      ),
    );
    final action = tester.widget<RefractionButton>(
      find.byType(RefractionButton),
    );
    expect(action.style!.focusRingInside, isTrue);
  });
}
