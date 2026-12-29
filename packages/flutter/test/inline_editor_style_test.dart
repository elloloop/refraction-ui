import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

/// The fill, outline and corners of the editor as it is now.
BoxDecoration _frame(WidgetTester tester) =>
    tester
            .widget<AnimatedContainer>(
              find
                  .descendant(
                    of: find.byType(RefractionInlineEditor),
                    matching: find.byType(AnimatedContainer),
                  )
                  .first,
            )
            .decoration!
        as BoxDecoration;

TextField _field(WidgetTester tester) => tester.widget(find.byType(TextField));

/// Opens itself for editing once it is shown.
class _Editing extends StatefulWidget {
  final String value;

  const _Editing(this.value);

  @override
  State<_Editing> createState() => _EditingState();
}

class _EditingState extends State<_Editing> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      void visit(Element element) {
        final widget = element.widget;
        if (widget is GestureDetector && widget.onTap != null) {
          widget.onTap!();
        } else {
          element.visitChildren(visit);
        }
      }

      (context as Element).visitChildren(visit);
    });
  }

  @override
  Widget build(BuildContext context) =>
      RefractionInlineEditor(value: widget.value);
}

void main() {
  expectReadableInEveryTheme(
    'inline editor',
    () => const Column(
      spacing: 16,
      children: [
        RefractionInlineEditor(value: 'A text that is shown\non two lines'),
        RefractionInlineEditor(value: ''),
        _Editing('A text that is being edited'),
        SizedBox(width: 280, child: _Editing('With little room')),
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
          RefractionInlineEditorStyle(background: blue, borderColor: blue),
        ],
      );

      Future<void> edit(
        RefractionInlineEditor editor,
        RefractionThemeData theme,
      ) async {
        await tester.pumpWidget(
          _app(
            KeyedSubtree(key: UniqueKey(), child: editor),
            theme: theme,
          ),
        );
        await tester.tap(find.byType(RefractionInlineEditor));
        await tester.pumpAndSettle();
      }

      await edit(const RefractionInlineEditor(value: 'Text'), theme);
      expect(_frame(tester).color, theme.colors.background);
      expect((_frame(tester).border! as Border).top.color, theme.colors.input);
      expect(
        _frame(tester).borderRadius,
        BorderRadius.circular(theme.radiusSm),
      );

      await edit(const RefractionInlineEditor(value: 'Text'), branded);
      expect(_frame(tester).color, blue);

      await edit(
        const RefractionInlineEditor(
          value: 'Text',
          style: RefractionInlineEditorStyle(background: red),
        ),
        branded,
      );
      expect(_frame(tester).color, red);
      expect((_frame(tester).border! as Border).top.color, blue);
    },
  );

  testWidgets('a color for the text is also that of what lies on its fill', (
    tester,
  ) async {
    const pink = Color(0xFF831843);
    await tester.pumpWidget(
      _app(
        const RefractionInlineEditor(
          value: 'Text',
          style: RefractionInlineEditorStyle(foreground: pink),
        ),
      ),
    );
    await tester.tap(find.text('Text'));
    await tester.pumpAndSettle();
    final icon = tester.element(findLineIcon(RefractionIcons.bold));
    expect(IconTheme.of(icon).color, pink);
    final cancel = tester.element(find.text('Cancel'));
    expect(DefaultTextStyle.of(cancel).style.color, pink);
  });

  testWidgets('a text that is only shown has an outline, a darker one under '
      'the pointer', (tester) async {
    await tester.pumpWidget(_app(const RefractionInlineEditor(value: 'Text')));
    final colors = RefractionThemeData.light().colors;
    expect((_frame(tester).border! as Border).top.color, colors.input);
    expect(_frame(tester).color, colors.background);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byType(RefractionInlineEditor)));
    await tester.pumpAndSettle();
    expect(
      (_frame(tester).border! as Border).top.color,
      colors.foreground.withValues(alpha: 0.25),
    );
  });

  testWidgets('its style sets the least height of the text and the buttons of '
      'the toolbar', (tester) async {
    Future<void> edit([RefractionInlineEditorStyle? style]) async {
      await tester.pumpWidget(
        _app(
          RefractionInlineEditor(key: UniqueKey(), value: 'Text', style: style),
        ),
      );
      await tester.tap(find.byType(RefractionInlineEditor));
      await tester.pumpAndSettle();
    }

    double height() => tester.getSize(find.byType(TextField)).height + 20;
    Color? icon() =>
        IconTheme.of(tester.element(findLineIcon(RefractionIcons.bold))).color;

    await edit();
    expect(height(), 112);
    expect(icon(), RefractionThemeData.light().colors.mutedForeground);
    expect(
      tester.getSize(
        find.ancestor(
          of: findLineIcon(RefractionIcons.bold),
          matching: find.byType(RefractionButton),
        ),
      ),
      const Size(32, 32),
    );

    await edit(
      const RefractionInlineEditorStyle(
        height: 200,
        actionForeground: Colors.teal,
      ),
    );
    expect(height(), 200);
    expect(icon(), Colors.teal);

    // ignore: deprecated_member_use_from_same_package
    await edit(const RefractionInlineEditorStyle(iconColor: Colors.pink));
    expect(icon(), Colors.pink);
  });

  testWidgets(
    'says what a press on an empty text does, or what it is told to',
    (tester) async {
      await tester.pumpWidget(_app(const RefractionInlineEditor(value: '')));
      expect(find.text('Click to edit...'), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(RefractionInlineEditor)),
        isSemantics(label: 'Click to edit', isButton: true),
      );

      await tester.pumpWidget(
        _app(const RefractionInlineEditor(value: '', placeholder: 'Add notes')),
      );
      expect(find.text('Add notes'), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(RefractionInlineEditor)),
        isSemantics(label: 'Click to edit', hint: 'Add notes', isButton: true),
      );
    },
  );

  testWidgets('speaks another language', (tester) async {
    await tester.pumpWidget(
      _app(
        const RefractionInlineEditor(
          value: 'Hallo',
          labels: RefractionInlineEditorLabels(
            edit: 'Bearbeiten',
            bold: 'Fett',
            text: 'Text',
            preview: 'Vorschau',
            cancel: 'Abbrechen',
            save: 'Sichern',
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(RefractionInlineEditor)),
      isSemantics(label: 'Bearbeiten', hint: 'Hallo', isButton: true),
    );
    await tester.tap(find.text('Hallo'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Fett'), findsOneWidget);
    // What is left out stays in English.
    expect(find.byTooltip('List'), findsOneWidget);
    expect(find.bySemanticsLabel('Vorschau\nHallo'), findsOneWidget);
    expect(find.text('Abbrechen'), findsOneWidget);
    expect(find.text('Sichern'), findsOneWidget);
  });

  testWidgets('the keyboard starts editing at the end of the text, and has the '
      'text again afterwards', (tester) async {
    await tester.pumpWidget(_app(const RefractionInlineEditor(value: 'Text')));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_field(tester).focusNode!.hasFocus, isTrue);
    expect(
      _field(tester).controller!.selection,
      const TextSelection.collapsed(offset: 4),
    );

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('the toolbar inserts at the caret and keeps what is selected', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const RefractionInlineEditor(value: 'one two')),
    );
    await tester.tap(find.text('one two'));
    await tester.pumpAndSettle();
    final controller = _field(tester).controller!;
    controller.selection = const TextSelection(baseOffset: 4, extentOffset: 7);
    await tester.tap(find.byTooltip('Bold'));
    await tester.pumpAndSettle();
    expect(controller.text, 'one **two');
    expect(controller.selection, const TextSelection.collapsed(offset: 6));
    expect(_field(tester).focusNode!.hasFocus, isTrue);
  });

  testWidgets('shows what was saved, and then what it is given', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const RefractionInlineEditor(value: 'old')));
    await tester.tap(find.text('old'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'new');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('new'), findsOneWidget);

    await tester.pumpWidget(_app(const RefractionInlineEditor(value: 'other')));
    expect(find.text('other'), findsOneWidget);
  });

  testWidgets('puts the preview beside the text, or below it in a narrow '
      'place', (tester) async {
    for (final (width, beside) in [(600.0, true), (320.0, false)]) {
      await tester.pumpWidget(
        _app(
          RefractionInlineEditor(key: UniqueKey(), value: 'Text'),
          width: width,
        ),
      );
      await tester.tap(find.text('Text'));
      await tester.pumpAndSettle();
      final field = tester.getRect(find.byType(TextField));
      final preview = tester.getRect(find.text('Text').last);
      expect(preview.left > field.right, beside, reason: '$width wide');
      expect(preview.top > field.bottom, !beside, reason: '$width wide');
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('lays out in a dialog, which asks for its size', (tester) async {
    await tester.pumpWidget(
      _app(
        const AlertDialog(content: RefractionInlineEditor(value: 'Text')),
        width: 800,
      ),
    );
    await tester.tap(find.text('Text'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('a screen reader hears what each part is', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(const RefractionInlineEditor(value: 'Text')));
    expect(
      tester.getSemantics(find.byType(RefractionInlineEditor)),
      isSemantics(label: 'Click to edit', hint: 'Text', isButton: true),
    );
    await tester.tap(find.text('Text'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Bold'), findsOneWidget);
    expect(find.bySemanticsLabel('Formatting toolbar'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(TextField)),
      isSemantics(label: 'Editor content', isTextField: true, value: 'Text'),
    );
    expect(find.bySemanticsLabel('Preview\nText'), findsOneWidget);
    handle.dispose();
  });
}
