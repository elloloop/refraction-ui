import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'line_icon_find.dart';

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
    final boldButton = find.byTooltip('Bold (Ctrl+B)');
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

    final italicButton = find.byTooltip('Italic (Ctrl+I)');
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

    final boldButton = find.byTooltip('Bold (Ctrl+B)');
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
      final bold = find.ancestor(
        of: findLineIcon(RefractionIcons.bold),
        matching: find.byType(RefractionButton),
      );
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

      await tester.tap(find.byTooltip('Undo (Ctrl+Z)'));
      await tester.pump(rest);
      expect(controllerOf(tester).text, '');

      await tester.tap(find.byTooltip('Redo (Ctrl+Y)'));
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

      // Signs are no words, so a format can still be put on.
      await tester.tap(find.byTooltip('Bold (Ctrl+B)'));
      await tester.pumpAndSettle();
      expect(controllerOf(tester).text, 'Two lo****');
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

  group('as the React one', () {
    testWidgets('a link is made from the row for its address', (tester) async {
      final controller = TextEditingController(text: 'Read this');
      controller.selection = const TextSelection(
        baseOffset: 5,
        extentOffset: 9,
      );
      await tester.pumpWidget(
        buildTestableWidget(RefractionRichEditor(controller: controller)),
      );
      await tester.tap(find.bySemanticsLabel('Link'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'javascript:x');
      await tester.tap(find.text('Apply'));
      await tester.pump();
      expect(controller.text, 'Read this');
      await tester.enterText(find.byType(TextField).first, 'example.com');
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(controller.text, 'Read [this](https://example.com)');
    });

    testWidgets('grows with its text unless told how far', (tester) async {
      expect(const RefractionRichEditor().maxLines, isNull);
    });
  });

  testWidgets('formats are drawn as formats, their signs take no room', (
    tester,
  ) async {
    final controller = TextEditingController(text: '- **Milk** and _eggs_');
    await tester.pumpWidget(
      buildTestableWidget(RefractionRichEditor(controller: controller)),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    final span = field.controller!.buildTextSpan(
      context: tester.element(find.byType(TextField)),
      withComposing: false,
    );
    // Every place in the value is a place in what is drawn.
    expect(span.toPlainText().length, controller.text.length);
    expect(span.toPlainText(), startsWith('\u2022 '));
    bool bold(InlineSpan span) =>
        span.style?.fontWeight == FontWeight.w700 ||
        span is TextSpan && (span.children?.any(bold) ?? false);
    expect(bold(span), isTrue);

    controller.text = 'Changed';
    await tester.pump();
    expect(field.controller!.text, 'Changed');
    field.controller!.text = 'Typed';
    expect(controller.text, 'Typed');
  });

  testWidgets('The tooltips name the keys, as the web titles do', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestableWidget(const RefractionRichEditor()),
    );
    for (final title in [
      'Bold (Ctrl+B)',
      'Italic (Ctrl+I)',
      'Strikethrough',
      'Undo (Ctrl+Z)',
      'Redo (Ctrl+Y)',
    ]) {
      expect(find.byTooltip(title), findsOneWidget, reason: title);
    }
  });

  testWidgets('Hidden syntax markers remain transparent without losing offsets', (
    tester,
  ) async {
    final controller = TextEditingController(text: '**bold**');
    await tester.pumpWidget(
      buildTestableWidget(RefractionRichEditor(controller: controller)),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    final span = field.controller!.buildTextSpan(
      context: tester.element(find.byType(TextField)),
      withComposing: false,
    );
    expect(span.toPlainText(), '**bold**');
    bool hasTransparent(InlineSpan node) =>
        node.style?.color == Colors.transparent ||
        node is TextSpan && (node.children?.any(hasTransparent) ?? false);
    expect(hasTransparent(span), isTrue);
  });
}
