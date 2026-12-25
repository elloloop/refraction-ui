import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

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
}
