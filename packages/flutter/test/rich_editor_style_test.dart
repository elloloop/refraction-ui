import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

import 'line_icon_find.dart';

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
  testWidgets('a style sets the fill of code', (tester) async {
    const fill = Color(0xFF112233);
    await tester.pumpWidget(
      _app(
        const RefractionRichEditor(
          initialValue: 'a `b` c',
          style: RefractionRichEditorStyle(codeBackground: fill),
        ),
      ),
    );
    final field = _field(tester);
    final span = field.controller!.buildTextSpan(
      context: tester.element(find.byType(TextField)),
      withComposing: false,
    );
    final fills = <Color?>[];
    span.visitChildren((child) {
      fills.add(child.style?.backgroundColor);
      return true;
    });
    expect(fills, contains(fill));
  });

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
        const RefractionRichEditor(
          initialValue: 'Only to read',
          readOnly: true,
          showCount: true,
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
    final icon = tester.element(findLineIcon(RefractionIcons.bold));
    expect(IconTheme.of(icon).color, pink);
  });

  testWidgets('the parts have the measures of the web', (tester) async {
    final theme = RefractionThemeData.light();
    await tester.pumpWidget(
      _app(const RefractionRichEditor(showCount: true), theme: theme),
    );
    final frame = tester.getRect(find.byType(RefractionRichEditor));
    final button = tester.getRect(find.byType(RefractionButton).first);
    expect(button.size, const Size.square(32));
    expect(button.topLeft - frame.topLeft, const Offset(5, 5));
    expect(
      IconTheme.of(tester.element(findLineIcon(RefractionIcons.bold))).color,
      theme.colors.mutedForeground,
    );

    // Below the toolbar and its line, with 12 beside and 10 above the text.
    final text = tester.getRect(find.byType(TextField));
    expect(text.topLeft - frame.topLeft, const Offset(13, 1 + 40 + 1 + 10));
    expect(_field(tester).style!.height, 1.625);

    // A text of 128, a line, and the count with 6 above and below it.
    final count = tester.getRect(find.text('0 chars'));
    expect(count.top - frame.top, 1 + 40 + 1 + 128 + 1 + 6);
    expect(frame.bottom - count.bottom, 6 + 1);
    expect(frame.right - tester.getRect(find.text('0 words')).right, 13);
  });

  testWidgets('the style reaches the buttons, the height and the count', (
    tester,
  ) async {
    const green = Color(0xFF14532D);
    const mint = Color(0xFFDCFCE7);
    await tester.pumpWidget(
      _app(
        const RefractionRichEditor(
          initialValue: '- Milk',
          showCount: true,
          style: RefractionRichEditorStyle(
            height: 200,
            actionActiveForeground: green,
            actionActiveBackground: mint,
            actionBorderRadius: BorderRadius.zero,
            countStyle: TextStyle(color: green),
          ),
        ),
      ),
    );
    // No format is on before the text has had the focus.
    await tester.tap(find.byType(TextField));
    await tester.pump();
    final list = tester.widget<RefractionButton>(
      find.ancestor(
        of: findLineIcon(RefractionIcons.bulletList),
        matching: find.byType(RefractionButton),
      ),
    );
    expect(list.style!.foreground, green);
    expect(list.style!.background, mint);
    expect(list.style!.hoverBackground, mint);
    expect(list.style!.borderRadius, BorderRadius.zero);
    final bold = tester.widget<RefractionButton>(
      find.ancestor(
        of: findLineIcon(RefractionIcons.bold),
        matching: find.byType(RefractionButton),
      ),
    );
    expect(bold.style!.background, isNull);
    expect(tester.widget<Text>(find.text('4 chars')).style!.color, green);
    expect(
      tester.getRect(find.text('4 chars')).top -
          tester.getRect(find.byType(RefractionRichEditor)).top,
      1 + 40 + 1 + 200 + 1 + 6,
    );
  });

  testWidgets('one that can only be read has a fill and no shadow', (
    tester,
  ) async {
    const pale = Color(0xFFEFF6FF);
    final theme = RefractionThemeData.light();
    await tester.pumpWidget(
      _app(const RefractionRichEditor(readOnly: true), theme: theme),
    );
    expect(_look(tester).color, theme.colors.surfaceSubtle);
    expect(_look(tester).boxShadow, isNull);

    await tester.pumpWidget(
      _app(
        const RefractionRichEditor(
          readOnly: true,
          style: RefractionRichEditorStyle(readOnlyBackground: pale),
        ),
        theme: theme,
      ),
    );
    await tester.pumpAndSettle();
    expect(_look(tester).color, pale);
  });

  test('the old name of the color of the icons still works', () {
    const pink = Color(0xFF831843);
    // ignore: deprecated_member_use_from_same_package
    const style = RefractionRichEditorStyle(iconColor: pink);
    expect(style.actionForeground, pink);
    // ignore: deprecated_member_use_from_same_package
    expect(style.iconColor, pink);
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

    await tester.tap(find.byTooltip('Bold (Ctrl+B)'));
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
      isSemantics(
        label: 'Rich text',
        hint: 'Start typing...',
        isTextField: true,
      ),
    );

    await tester.pumpWidget(
      _app(const RefractionRichEditor(semanticLabel: 'Description')),
    );
    expect(
      tester.getSemantics(find.byType(TextField)),
      isSemantics(
        label: 'Description',
        hint: 'Start typing...',
        isTextField: true,
      ),
    );
    handle.dispose();
  });
}
