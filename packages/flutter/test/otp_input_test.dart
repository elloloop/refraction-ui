import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  group('RefractionOtpInput Widget Tests', () {
    testWidgets('renders correct number of fields', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(body: RefractionOtpInput(length: 4)),
          ),
        ),
      );

      expect(find.byType(TextField), findsNWidgets(4));
    });

    testWidgets('auto-advances to next field on typed character', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(body: RefractionOtpInput(length: 3)),
          ),
        ),
      );

      final textFields = find.byType(TextField);

      // Tap first field to focus
      await tester.tap(textFields.at(0));
      await tester.pumpAndSettle();

      // Enter a digit
      await tester.enterText(textFields.at(0), '1');
      await tester.pumpAndSettle();

      // The focus should have organically shifted to the second text field
      final textField1 = tester.widget<TextField>(textFields.at(0));
      final textField2 = tester.widget<TextField>(textFields.at(1));

      expect(textField1.focusNode?.hasFocus, isFalse);
      expect(textField2.focusNode?.hasFocus, isTrue);
    });

    testWidgets(
      'hardware backspace gracefully shifts focus backward even if empty',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: RefractionTheme(
              data: RefractionThemeData.light(),
              child: const Scaffold(body: RefractionOtpInput(length: 3)),
            ),
          ),
        );

        final textFields = find.byType(TextField);

        // Manually request focus on the 2nd field
        final secondNode = tester
            .widget<TextField>(textFields.at(1))
            .focusNode!;
        secondNode.requestFocus();
        await tester.pumpAndSettle();

        expect(secondNode.hasFocus, isTrue);

        // Send a strict hardware Backspace KeyDownEvent
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.pumpAndSettle();

        // Ensure the focus reversed to the 1st field
        final firstNode = tester.widget<TextField>(textFields.at(0)).focusNode!;
        expect(secondNode.hasFocus, isFalse);
        expect(firstNode.hasFocus, isTrue);
      },
    );
  });

  /// Types [code] from the first box on.
  Future<void> type(WidgetTester tester, String code) async {
    for (final (index, digit) in code.split('').indexed) {
      await tester.enterText(find.byType(TextField).at(index), digit);
      await tester.pump();
    }
  }

  FocusNode node(WidgetTester tester, int index) =>
      tester.widget<TextField>(find.byType(TextField).at(index)).focusNode!;

  String code(WidgetTester tester) => tester
      .widgetList<TextField>(find.byType(TextField))
      .map((field) => field.controller!.text)
      .join();

  AnimatedContainer box(WidgetTester tester, int index) =>
      drawnBoxes(tester).elementAt(index);

  group('RefractionOtpInput', () {
    final colors = RefractionThemeData.minimalLight().colors;

    testWidgets('a digit is typed over in its own box', (tester) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 3)));
      await type(tester, '12');
      await tester.tap(find.byType(TextField).first);
      await tester.pump();
      final first = tester.widget<TextField>(find.byType(TextField).first);
      expect(
        first.controller!.selection,
        const TextSelection(baseOffset: 0, extentOffset: 1),
      );
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '9',
          selection: TextSelection.collapsed(offset: 1),
        ),
      );
      await tester.pump();
      expect(code(tester), '92');
      expect(node(tester, 1).hasFocus, isTrue);
    });

    testWidgets('the arrow keys move from box to box', (tester) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 3)));
      await type(tester, '12');
      expect(node(tester, 2).hasFocus, isTrue);
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(node(tester, 1).hasFocus, isTrue);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(node(tester, 2).hasFocus, isTrue);
      expect(code(tester), '12');
    });

    testWidgets('the same digit typed over itself moves on', (tester) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 2)));
      await type(tester, '1');
      node(tester, 0).requestFocus();
      await tester.pump();
      await press(tester, LogicalKeyboardKey.digit1);
      expect(node(tester, 1).hasFocus, isTrue);
      expect(code(tester), '1');
    });

    testWidgets('says when the code is complete', (tester) async {
      final partial = <String>[];
      final complete = <String>[];
      await tester.pumpWidget(
        themed(
          RefractionOtpInput(
            length: 3,
            onChanged: partial.add,
            onCompleted: complete.add,
          ),
        ),
      );
      await type(tester, '123');
      expect(partial, ['1', '12', '123']);
      expect(complete, ['123']);
    });

    /// Pastes [text] into the box at [index], through the clipboard: over its
    /// digit, or at [caret].
    Future<void> paste(
      WidgetTester tester,
      int index,
      String text, {
      int? caret,
    }) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => switch (call.method) {
          'Clipboard.getData' => {'text': text},
          'Clipboard.hasStrings' => {'value': true},
          _ => null,
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      node(tester, index).requestFocus();
      await tester.pump();
      if (caret != null) {
        tester
            .widget<TextField>(find.byType(TextField).at(index))
            .controller!
            .selection = TextSelection.collapsed(
          offset: caret,
        );
      }
      await tester
          .state<EditableTextState>(find.byType(EditableText).at(index))
          .pasteText(SelectionChangedCause.keyboard);
      await tester.pump();
    }

    testWidgets('a whole code can be pasted into any box', (tester) async {
      final partial = <String>[];
      final complete = <String>[];
      await tester.pumpWidget(
        themed(
          RefractionOtpInput(onChanged: partial.add, onCompleted: complete.add),
        ),
      );
      await type(tester, '98');
      partial.clear();
      for (final index in [0, 1, 5]) {
        await paste(tester, index, '12345$index');
        expect(code(tester), '12345$index');
        expect(node(tester, index).hasFocus, isFalse);
      }
      expect(partial, ['123450', '123451', '123455']);
      expect(complete, partial);
    });

    testWidgets('only the digits of a pasted text count, as many as fit', (
      tester,
    ) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 4)));
      await paste(tester, 2, 'Code: 12-34 56');
      expect(code(tester), '1234');
      // Nor does a text without any take away what is there.
      await paste(tester, 1, 'none');
      expect(code(tester), '1234');
      expect(node(tester, 1).hasFocus, isTrue);
    });

    testWidgets('a letter typed over a digit is refused', (tester) async {
      final partial = <String>[];
      await tester.pumpWidget(
        themed(RefractionOtpInput(length: 3, onChanged: partial.add)),
      );
      await type(tester, '12');
      partial.clear();
      await tester.enterText(find.byType(TextField).at(1), 'a');
      await tester.pump();
      expect(code(tester), '12');
      expect(node(tester, 1).hasFocus, isTrue);
      expect(partial, isEmpty);
    });

    testWidgets('letters go into the boxes of a text code', (tester) async {
      final semantics = tester.ensureSemantics();
      final given = TextEditingController(text: 'K7 Q');
      addTearDown(given.dispose);
      final complete = <String>[];
      await tester.pumpWidget(
        themed(
          RefractionOtpInput(
            length: 4,
            type: RefractionOtpInputType.text,
            controller: given,
            onCompleted: complete.add,
          ),
        ),
      );
      expect(code(tester), 'K7Q');
      await tester.enterText(find.byType(TextField).last, 'x');
      await tester.pump();
      expect(complete, ['K7Qx']);
      await paste(tester, 2, ' AB\nC1 ');
      expect(code(tester), 'ABC1');
      final field = tester.widget<TextField>(find.byType(TextField).first);
      expect(field.keyboardType, TextInputType.text);
      expect(field.autocorrect, isFalse);
      expect(
        tester.getSemantics(find.byType(TextField).first),
        isSemantics(label: 'Character 1 of 4', isTextField: true),
      );
      semantics.dispose();
    });

    testWidgets('Backspace empties the box, and then the one before', (
      tester,
    ) async {
      final partial = <String>[];
      await tester.pumpWidget(
        themed(RefractionOtpInput(length: 4, onChanged: partial.add)),
      );
      await type(tester, '123');
      partial.clear();
      await press(tester, LogicalKeyboardKey.backspace);
      expect(code(tester), '12');
      expect(node(tester, 2).hasFocus, isTrue);
      node(tester, 1).requestFocus();
      await tester.pump();
      await press(tester, LogicalKeyboardKey.backspace);
      expect(code(tester), '1');
      expect(node(tester, 1).hasFocus, isTrue);
      await press(tester, LogicalKeyboardKey.backspace);
      await press(tester, LogicalKeyboardKey.backspace);
      expect(code(tester), '');
      expect(node(tester, 0).hasFocus, isTrue);
      expect(partial, ['12', '1', '']);
    });

    testWidgets('emptying a box on a touch keyboard goes back to the one '
        'before it', (tester) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 3)));
      await type(tester, '12');
      await tester.enterText(find.byType(TextField).at(1), '');
      await tester.pump();
      expect(code(tester), '1');
      expect(node(tester, 0).hasFocus, isTrue);
    });

    testWidgets('the last box keeps the focus where no keyboard is in the '
        'way', (tester) async {
      for (final (platform, stays) in [
        (TargetPlatform.macOS, true),
        (TargetPlatform.windows, true),
        (TargetPlatform.iOS, false),
        (TargetPlatform.android, false),
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        await tester.pumpWidget(
          themed(RefractionOtpInput(key: ValueKey(platform), length: 2)),
        );
        await type(tester, '12');
        expect(node(tester, 1).hasFocus, stays, reason: '$platform');
      }
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('every size is as high as the other fields', (tester) async {
      final data = RefractionThemeData.minimalLight();
      for (final (size, height, gap, fontSize) in [
        (RefractionInputSize.sm, data.controlHeightSm, 6.0, 14.0),
        (RefractionInputSize.defaultSize, data.controlHeightMd, 8.0, 16.0),
        (RefractionInputSize.lg, data.controlHeightLg, 12.0, 18.0),
      ]) {
        await tester.pumpWidget(
          themed(RefractionOtpInput(length: 2, size: size)),
        );
        await tester.pumpAndSettle();
        expect(
          tester.getSize(find.byType(FittedBox)),
          Size(height * 2 + gap, height),
          reason: '$size',
        );
        final text = tester
            .widget<TextField>(find.byType(TextField).first)
            .style!;
        expect(text.fontSize, fontSize, reason: '$size');
        expect(text.fontWeight, FontWeight.w500);
        expect(text.fontFamilyFallback, contains('monospace'));
      }
    });

    testWidgets('stands where the other controls of a page start', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          themed(
            const RefractionField(
              label: 'Code',
              child: RefractionOtpInput(length: 2),
            ),
            width: 300,
            direction: direction,
          ),
        );
        final field = tester.getRect(find.byType(RefractionField));
        final boxes = tester.getRect(find.byType(FittedBox));
        direction == TextDirection.ltr
            ? expect(boxes.left, field.left)
            : expect(boxes.right, field.right);
      }
      // Alone it takes no more room than its boxes, so a page can put it in
      // the middle.
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 2)));
      expect(tester.getSize(find.byType(RefractionOtpInput)).width, 88);
    });

    testWidgets('the row has a name for a screen reader, or that of its '
        'field', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 2)));
      expect(find.bySemanticsLabel('One-time password input'), findsOneWidget);
      await tester.pumpWidget(
        themed(const RefractionOtpInput(length: 2, semanticLabel: 'PIN')),
      );
      expect(find.bySemanticsLabel('PIN'), findsOneWidget);
      await tester.pumpWidget(
        themed(
          const RefractionField(
            label: 'Code from the message',
            child: RefractionOtpInput(length: 2),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Code from the message'), findsOneWidget);
      expect(find.bySemanticsLabel('One-time password input'), findsNothing);
      semantics.dispose();
    });

    testWidgets('has the shadow, the characters and the disabled look of its '
        'style', (tester) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 2)));
      expect(
        look(box(tester, 0)).boxShadow,
        RefractionThemeData.minimalLight().elevationSm,
      );
      const own = Color(0xff112233);
      await tester.pumpWidget(
        themed(
          const RefractionOtpInput(
            length: 2,
            enabled: false,
            style: RefractionOtpInputStyle(
              foreground: own,
              height: 50,
              shadow: [],
              disabledOpacity: 0.25,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(look(box(tester, 0)).boxShadow, isEmpty);
      expect(tester.widget<Opacity>(find.byType(Opacity).first).opacity, 0.25);
      expect(
        tester.widget<TextField>(find.byType(TextField).first).style!.color,
        own,
      );
      // As wide as high.
      expect(tester.getSize(find.byType(FittedBox)), const Size(108, 50));
    });

    testWidgets('a part of a code is pasted from the first box on', (
      tester,
    ) async {
      final complete = <String>[];
      await tester.pumpWidget(
        themed(RefractionOtpInput(length: 4, onCompleted: complete.add)),
      );
      await paste(tester, 2, '12');
      expect(code(tester), '12');
      expect(node(tester, 2).hasFocus, isTrue);
      await type(tester, '1234');
      // The two digits are pasted over the one that is there.
      await paste(tester, 3, '56');
      expect(code(tester), '56');
      expect(complete, ['1234']);
    });

    testWidgets('what is typed or pasted beside a digit takes its place', (
      tester,
    ) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 4)));
      final first = tester
          .widget<TextField>(find.byType(TextField).first)
          .controller!;
      for (final caret in [0, 1]) {
        await type(tester, '1');
        node(tester, 0).requestFocus();
        await tester.pump();
        first.selection = TextSelection.collapsed(offset: caret);
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: caret == 0 ? '91' : '19',
            selection: TextSelection.collapsed(offset: caret + 1),
          ),
        );
        await tester.pump();
        expect(code(tester), '9');
        expect(node(tester, 1).hasFocus, isTrue);
      }
      await paste(tester, 0, '56', caret: 0);
      expect(code(tester), '56');
      await paste(tester, 0, '1234', caret: 1);
      expect(code(tester), '1234');
    });

    testWidgets('the system can fill in the code of a text message', (
      tester,
    ) async {
      final complete = <String>[];
      await tester.pumpWidget(
        themed(RefractionOtpInput(autofocus: true, onCompleted: complete.add)),
      );
      await tester.pump();
      final fields = tester.widgetList<TextField>(find.byType(TextField));
      expect(fields.map((field) => field.autofillHints), [
        [AutofillHints.oneTimeCode],
        ...List.filled(5, null),
      ]);
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(text: '604812'),
      );
      await tester.pump();
      expect(code(tester), '604812');
      expect(complete, ['604812']);
    });

    testWidgets('an invalid code has the outline and ring of an error', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        themed(const RefractionOtpInput(length: 2, invalid: true)),
      );
      await type(tester, '1');
      expect(outline(box(tester, 0)).color, colors.destructiveText);
      expect(outline(box(tester, 1)).color, colors.destructiveText);
      expect(ring(box(tester, 1))!.color, colors.destructiveText);
      expect(
        tester
            .getSemantics(find.byType(TextField).first)
            .getSemanticsData()
            .validationResult,
        SemanticsValidationResult.invalid,
      );
      const own = Color(0xff112233);
      await tester.pumpWidget(
        themed(
          const RefractionOtpInput(
            length: 2,
            invalid: true,
            style: RefractionOtpInputStyle(invalidColor: own),
          ),
        ),
      );
      await tester.pump();
      expect(outline(box(tester, 0)).color, own);
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 2)));
      expect(outline(box(tester, 1)).color, colors.input);
      expect(
        tester
            .getSemantics(find.byType(TextField).first)
            .getSemanticsData()
            .validationResult,
        SemanticsValidationResult.none,
      );
      semantics.dispose();
    });

    testWidgets('takes no focus and no digits while it is disabled', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        themed(
          const RefractionOtpInput(length: 2, autofocus: true, enabled: false),
        ),
      );
      await tester.tap(find.byType(TextField).first, warnIfMissed: false);
      await tester.pump();
      expect(node(tester, 0).hasFocus, isFalse);
      expect(
        tester.widget<Opacity>(find.byType(Opacity).first).opacity,
        lessThan(1),
      );
      expect(
        tester.getSemantics(find.byType(TextField).first),
        isSemantics(
          label: 'Digit 1 of 2',
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      semantics.dispose();
    });

    testWidgets('only the box that has the focus wears the ring', (
      tester,
    ) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 3)));
      await type(tester, '1');
      expect(ring(box(tester, 0)), isNull);
      expect(ring(box(tester, 1))!.color, colors.ring);
      node(tester, 1).unfocus();
      await tester.pump();
      expect(ring(box(tester, 1)), isNull);
    });

    testWidgets('a filled box has a firmer outline than an empty one', (
      tester,
    ) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 2)));
      await type(tester, '1');
      expect(
        outline(box(tester, 0)).color,
        colors.foreground.withValues(alpha: 0.4),
      );
      expect(outline(box(tester, 1)).color, colors.input);
      expect(tester.getSize(find.byType(FittedBox)), const Size(88, 40));
    });

    testWidgets('names every box for a screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 4)));
      for (var index = 0; index < 4; index++) {
        expect(
          tester.getSemantics(find.byType(TextField).at(index)),
          isSemantics(label: 'Digit ${index + 1} of 4', isTextField: true),
        );
      }
      semantics.dispose();
    });

    testWidgets('boxes come and go with the length, and keep their digits', (
      tester,
    ) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 2)));
      await type(tester, '1');
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 4)));
      expect(find.byType(TextField), findsNWidgets(4));
      expect(code(tester), '1');
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 1)));
      expect(find.byType(TextField), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a digit stands in the middle of its box', (tester) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 2)));
      await type(tester, '8');
      await tester.pumpAndSettle();
      final field = tester
          .state<EditableTextState>(find.byType(EditableText).first)
          .renderEditable;
      final digit = field
          .getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 1),
          )
          .single
          .toRect();
      expect(
        field.localToGlobal(digit.center).dx,
        moreOrLessEquals(
          tester.getCenter(find.byType(AnimatedContainer).first).dx,
          epsilon: 0.5,
        ),
      );
    });

    testWidgets('boxes shrink together where they do not fit', (tester) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(), width: 200));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(FittedBox)).width, 200);
    });

    testWidgets('a code runs from left to right on every page', (tester) async {
      await tester.pumpWidget(
        themed(
          const RefractionOtpInput(length: 2),
          direction: TextDirection.rtl,
        ),
      );
      expect(
        tester.getCenter(find.byType(TextField).first).dx,
        lessThan(tester.getCenter(find.byType(TextField).last).dx),
      );
    });

    testWidgets('its style wins over the theme style, that over the tokens', (
      tester,
    ) async {
      const own = Color(0xff112233);
      const themes = Color(0xff445566);
      await tester.pumpWidget(
        themed(
          const RefractionOtpInput(
            length: 2,
            style: RefractionOtpInputStyle(borderColor: own),
          ),
          theme: RefractionThemeData.minimalLight().copyWith(
            componentStyles: const [
              RefractionOtpInputStyle(
                background: themes,
                borderColor: themes,
                filledBorderColor: themes,
                width: 50,
                height: 60,
                gap: 10,
              ),
            ],
          ),
        ),
      );
      await type(tester, '1');
      expect(outline(box(tester, 0)).color, own);
      expect(outline(box(tester, 1)).color, own);
      expect(look(box(tester, 0)).color, themes);
      expect(tester.getSize(find.byType(FittedBox)), const Size(110, 60));
    });

    testWidgets('a style can correct one size', (tester) async {
      const style = RefractionOtpInputStyle(
        gap: 10,
        sizes: {
          RefractionInputSize.lg: RefractionOtpInputStyle(
            width: 50,
            height: 60,
          ),
        },
      );
      await tester.pumpWidget(
        themed(
          const RefractionOtpInput(
            length: 2,
            size: RefractionInputSize.lg,
            style: style,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(FittedBox)), const Size(110, 60));
    });

    testWidgets('the app can read, fill in and clear the code', (tester) async {
      final all = TextEditingController();
      addTearDown(all.dispose);
      final calls = <String>[];
      await tester.pumpWidget(
        themed(
          RefractionOtpInput(
            length: 3,
            controller: all,
            onChanged: calls.add,
            onCompleted: calls.add,
          ),
        ),
      );
      await type(tester, '12');
      expect(all.text, '12');
      expect(calls, ['1', '12']);

      // Such as after a wrong one: the person starts again at the first box.
      all.clear();
      await tester.pump();
      expect(code(tester), '');
      expect(node(tester, 0).hasFocus, isTrue);

      // Only its digits count, and only a person's own typing is told.
      all.text = '4 5-6';
      await tester.pump();
      expect(code(tester), '456');
      expect(calls, ['1', '12']);
    });

    testWidgets('a code that is there at the start is in the boxes', (
      tester,
    ) async {
      final first = TextEditingController(text: '12');
      final second = TextEditingController(text: '345');
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      Widget boxes(TextEditingController controller) =>
          themed(RefractionOtpInput(length: 3, controller: controller));
      await tester.pumpWidget(boxes(first));
      expect(code(tester), '12');
      await tester.pumpWidget(boxes(second));
      expect(code(tester), '345');
      // The one from before has no say any more.
      first.text = '9';
      await tester.pump();
      expect(code(tester), '345');
      // It takes no focus that a person did not give it.
      expect(node(tester, 0).hasFocus, isFalse);
    });

    testWidgets('the error of a field around it is on every box', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          const RefractionField(
            label: 'Code',
            error: 'That is not the code we sent.',
            child: RefractionOtpInput(length: 3),
          ),
        ),
      );
      for (var i = 0; i < 3; i++) {
        expect(outline(box(tester, i)).color, colors.destructiveText);
      }
    });

    expectReadableInEveryTheme(
      'one-time code',
      () => const MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(3)),
        child: Column(
          children: [
            RefractionOtpInput(autofocus: true),
            RefractionOtpInput(length: 4, invalid: true),
            RefractionOtpInput(length: 4, enabled: false),
            RefractionOtpInput(
              length: 4,
              style: RefractionOtpInputStyle(width: 48, height: 56, gap: 4),
            ),
          ],
        ),
      ),
    );
  });
}
