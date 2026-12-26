import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  Widget buildTestableWidget(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: RefractionTheme(data: RefractionThemeData.light(), child: child),
      ),
    );
  }

  testWidgets('RefractionRichEditor renders correctly with placeholder', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestableWidget(
        const RefractionRichEditor(placeholder: 'Enter your rich text here...'),
      ),
    );

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Enter your rich text here...'), findsOneWidget);
    // Nine formats, undo and redo
    expect(find.byType(RefractionButton), findsNWidgets(11));
  });

  testWidgets(
    'RefractionRichEditor handles text input and updates controller',
    (WidgetTester tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(
        buildTestableWidget(RefractionRichEditor(controller: controller)),
      );

      await tester.enterText(find.byType(TextField), 'Hello world');
      expect(controller.text, 'Hello world');
    },
  );

  testWidgets('RefractionRichEditor inserts bold markdown via toolbar', (
    WidgetTester tester,
  ) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      buildTestableWidget(RefractionRichEditor(controller: controller)),
    );

    await tester.enterText(find.byType(TextField), 'Hello ');

    // Tap Bold button
    final boldButton = find.byTooltip('Bold');
    expect(boldButton, findsOneWidget);
    await tester.tap(boldButton);
    await tester.pumpAndSettle();

    expect(controller.text, 'Hello ****');
    expect(controller.selection.baseOffset, 8); // After Hello **
  });

  testWidgets('RefractionRichEditor inserts italic markdown via toolbar', (
    WidgetTester tester,
  ) async {
    String? changedText;
    await tester.pumpWidget(
      buildTestableWidget(
        RefractionRichEditor(onChanged: (val) => changedText = val),
      ),
    );

    final italicButton = find.byTooltip('Italic');
    await tester.tap(italicButton);
    await tester.pumpAndSettle();

    expect(changedText, '__');
  });

  testWidgets('RefractionRichEditor inserts list markdown and updates cursor', (
    WidgetTester tester,
  ) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      buildTestableWidget(RefractionRichEditor(controller: controller)),
    );

    final bulletButton = find.byTooltip('Bullet List');
    await tester.tap(bulletButton);
    await tester.pumpAndSettle();

    expect(controller.text, '- ');
    expect(controller.selection.baseOffset, 2);
  });

  testWidgets('RefractionRichEditor wraps selected text with markdown', (
    WidgetTester tester,
  ) async {
    final controller = TextEditingController(text: 'Hello world');
    controller.selection = const TextSelection(
      baseOffset: 6,
      extentOffset: 11,
    ); // selects 'world'

    await tester.pumpWidget(
      buildTestableWidget(RefractionRichEditor(controller: controller)),
    );

    final boldButton = find.byTooltip('Bold');
    await tester.tap(boldButton);
    await tester.pumpAndSettle();

    expect(controller.text, 'Hello **world**');
    expect(controller.selection.baseOffset, 15);
  });

  group('RefractionRichEditor', () {
    TextEditingController controllerOf(WidgetTester tester) =>
        tester.widget<TextField>(find.byType(TextField)).controller!;

    testWidgets('starts with the text it is given and keeps it itself', (
      tester,
    ) async {
      final changes = <String>[];
      await tester.pumpWidget(
        buildTestableWidget(
          RefractionRichEditor(
            initialValue: 'Two loaves',
            onChanged: changes.add,
          ),
        ),
      );
      expect(find.text('Two loaves'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Milk');
      expect(changes, ['Milk']);
    });

    testWidgets('a button takes its format away again and says it is on', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        buildTestableWidget(const RefractionRichEditor(initialValue: 'Milk')),
      );
      final controller = controllerOf(tester);
      final bold = find.widgetWithIcon(RefractionButton, Icons.format_bold);
      expect(
        tester.getSemantics(bold),
        isSemantics(label: 'Bold', isButton: true, isToggled: false),
      );

      controller.selection = const TextSelection.collapsed(offset: 0);
      await tester.tap(bold);
      await tester.pumpAndSettle();
      expect(controller.text, '****Milk');
      expect(
        tester.getSemantics(bold),
        isSemantics(label: 'Bold', isButton: true, isToggled: true),
      );

      await tester.tap(bold);
      await tester.pumpAndSettle();
      expect(controller.text, 'Milk');
      expect(
        tester.getSemantics(bold),
        isSemantics(label: 'Bold', isButton: true, isToggled: false),
      );
      handle.dispose();
    });

    testWidgets('undoes and redoes what a button did', (tester) async {
      final changes = <String>[];
      await tester.pumpWidget(
        buildTestableWidget(RefractionRichEditor(onChanged: changes.add)),
      );
      // The history takes a text as one step once it has rested.
      const rest = Duration(seconds: 1);
      await tester.pump(rest);
      await tester.tap(find.byTooltip('Heading'));
      await tester.pump(rest);
      expect(controllerOf(tester).text, '## ');

      await tester.tap(find.byTooltip('Undo'));
      await tester.pump(rest);
      expect(controllerOf(tester).text, '');

      await tester.tap(find.byTooltip('Redo'));
      await tester.pump(rest);
      expect(controllerOf(tester).text, '## ');
      expect(changes, ['## ', '', '## ']);
    });

    for (final (platform, held) in [
      (TargetPlatform.windows, LogicalKeyboardKey.controlLeft),
      (TargetPlatform.macOS, LogicalKeyboardKey.metaLeft),
    ]) {
      testWidgets('the keys make the text bold and italic on '
          '${platform.name}', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        await tester.pumpWidget(
          buildTestableWidget(const RefractionRichEditor()),
        );
        await tester.tap(find.byType(TextField));
        await tester.pump();

        await tester.sendKeyDownEvent(held);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyI);
        await tester.sendKeyUpEvent(held);
        await tester.pumpAndSettle();
        debugDefaultTargetPlatformOverride = null;
        expect(controllerOf(tester).text, '**__**');
      });
    }

    testWidgets('can be read only', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          const RefractionRichEditor(initialValue: 'Milk', readOnly: true),
        ),
      );
      expect(find.bySemanticsLabel('Formatting options'), findsNothing);
      expect(find.byType(RefractionButton), findsNothing);
      expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);

      await tester.tap(find.byType(TextField));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(controllerOf(tester).text, 'Milk');
    });

    testWidgets('takes no more characters than it may', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(const RefractionRichEditor(maxLength: 6)),
      );
      await tester.enterText(find.byType(TextField), 'Two loaves');
      expect(controllerOf(tester).text, 'Two lo');

      await tester.tap(find.byTooltip('Bold'));
      await tester.pumpAndSettle();
      expect(controllerOf(tester).text, 'Two lo');
    });

    testWidgets('counts the characters and words', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          const RefractionRichEditor(
            initialValue: 'Two loaves',
            showCount: true,
            showToolbar: false,
          ),
        ),
      );
      expect(find.byType(RefractionButton), findsNothing);
      expect(find.text('10 chars'), findsOneWidget);
      expect(find.text('2 words'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'a');
      await tester.pump();
      expect(find.text('1 char'), findsOneWidget);
      expect(find.text('1 word'), findsOneWidget);
    });
  });
}
