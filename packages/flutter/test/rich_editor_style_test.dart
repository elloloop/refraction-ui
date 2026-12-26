import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'theme_sweep.dart';

Widget _app(Widget child, {RefractionThemeData? theme, double width = 600}) =>
    MaterialApp(
      home: RefractionTheme(
        data: theme ?? RefractionThemeData.light(),
        child: Scaffold(
          body: Center(
            child: SizedBox(width: width, child: child),
          ),
        ),
      ),
    );

AnimatedContainer _frame(WidgetTester tester) => tester.widget(
  find
      .descendant(
        of: find.byType(RefractionRichEditor),
        matching: find.byType(AnimatedContainer),
      )
      .first,
);

BoxDecoration _look(WidgetTester tester) =>
    _frame(tester).decoration! as BoxDecoration;

TextField _field(WidgetTester tester) => tester.widget(find.byType(TextField));

void main() {
  expectReadableInEveryTheme(
    'rich editor',
    () => Column(
      spacing: 16,
      children: [
        RefractionRichEditor(
          controller: TextEditingController(text: 'A **text** in markdown'),
        ),
        const RefractionRichEditor(placeholder: 'Write a comment'),
        const SizedBox(
          width: 240,
          child: RefractionRichEditor(placeholder: 'With little room'),
        ),
      ],
    ),
  );

  testWidgets(
    'style comes before the theme style, and that before the tokens',
    (tester) async {
      const red = Color(0xFFCC0000);
      const blue = Color(0xFF0000CC);
      final theme = RefractionThemeData.light();
      final branded = theme.copyWith(
        componentStyles: const [
          RefractionRichEditorStyle(background: blue, borderColor: blue),
        ],
      );

      await tester.pumpWidget(_app(const RefractionRichEditor(), theme: theme));
      expect(_look(tester).color, theme.colors.background);
      expect((_look(tester).border! as Border).top.color, theme.colors.input);
      expect(_look(tester).borderRadius, BorderRadius.circular(theme.radiusSm));

      await tester.pumpWidget(
        _app(const RefractionRichEditor(), theme: branded),
      );
      await tester.pumpAndSettle();
      expect(_look(tester).color, blue);

      await tester.pumpWidget(
        _app(
          const RefractionRichEditor(
            style: RefractionRichEditorStyle(background: red),
          ),
          theme: branded,
        ),
      );
      await tester.pumpAndSettle();
      expect(_look(tester).color, red);
      expect((_look(tester).border! as Border).top.color, blue);
    },
  );

  testWidgets('a color for the text is also that of the icons', (tester) async {
    const pink = Color(0xFF831843);
    await tester.pumpWidget(
      _app(
        const RefractionRichEditor(
          style: RefractionRichEditorStyle(foreground: pink),
        ),
      ),
    );
    expect(_field(tester).style!.color, pink);
    final icon = tester.element(find.byIcon(Icons.format_bold));
    expect(IconTheme.of(icon).color, pink);
  });

  testWidgets('what is typed and the placeholder are spaced like the text '
      'around them', (tester) async {
    await tester.pumpWidget(
      _app(const RefractionRichEditor(placeholder: 'Write a comment')),
    );
    expect(_field(tester).style!.letterSpacing, 0);
    expect(_field(tester).decoration!.hintStyle!.letterSpacing, 0);
    expect(
      _field(tester).decoration!.hintStyle!.color,
      RefractionThemeData.light().colors.placeholder,
    );
  });

  testWidgets('a button of the toolbar gives the text the focus and its ring', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const RefractionRichEditor()));
    expect(
      (_frame(tester).foregroundDecoration! as BoxDecoration).border,
      null,
    );

    await tester.tap(find.byTooltip('Bold'));
    await tester.pumpAndSettle();
    expect(_field(tester).focusNode!.hasFocus, isTrue);
    expect(
      _field(tester).controller!.value,
      const TextEditingValue(
        text: '****',
        selection: TextSelection.collapsed(offset: 2),
      ),
    );
    final ring =
        (_frame(tester).foregroundDecoration! as BoxDecoration).border!;
    expect(ring.top.color, RefractionThemeData.light().colors.ring);
  });

  testWidgets('a press beside the text is a press on it', (tester) async {
    await tester.pumpWidget(_app(const RefractionRichEditor()));
    await tester.tapAt(
      tester.getBottomLeft(find.byType(RefractionRichEditor)) +
          const Offset(4, -4),
    );
    await tester.pumpAndSettle();
    expect(_field(tester).focusNode!.hasFocus, isTrue);
  });

  testWidgets('goes from its own controller to a given one and back', (
    tester,
  ) async {
    final given = TextEditingController(text: 'given');
    addTearDown(given.dispose);

    await tester.pumpWidget(_app(const RefractionRichEditor()));
    await tester.enterText(find.byType(TextField), 'own');

    await tester.pumpWidget(_app(RefractionRichEditor(controller: given)));
    expect(find.text('given'), findsOneWidget);

    await tester.pumpWidget(_app(const RefractionRichEditor()));
    expect(find.text('given'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'changed');
    expect(given.text, 'given');

    // It is not the editor's to throw away.
    given.text = 'still there';
    await tester.pumpWidget(_app(RefractionRichEditor(controller: given)));
    expect(find.text('still there'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('lays out in a dialog and in little room', (tester) async {
    await tester.pumpWidget(
      _app(const AlertDialog(content: RefractionRichEditor()), width: 800),
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(_app(const RefractionRichEditor(), width: 160));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a screen reader hears what each part is', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(const RefractionRichEditor()));
    expect(find.bySemanticsLabel('Formatting options'), findsOneWidget);
    expect(find.bySemanticsLabel('Numbered List'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(TextField)),
      isSemantics(label: 'Rich text', isTextField: true),
    );
    handle.dispose();
  });
}
