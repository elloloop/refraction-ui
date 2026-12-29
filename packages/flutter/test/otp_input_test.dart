import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  /// The box that is typed in, or -1 while none of them has the focus.
  int focused(WidgetTester tester) {
    final boxes = drawnBoxes(tester).toList();
    return boxes.indexWhere((box) => ring(box) != null);
  }

  /// The text input behind the boxes.
  TextEditingController input(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).controller!;

  String code(WidgetTester tester) => drawnBoxes(tester).map((box) {
    final text = find.descendant(
      of: find.byWidget(box),
      matching: find.byType(Text),
    );
    return text.evaluate().isEmpty ? '' : tester.widget<Text>(text).data!;
  }).join();

  /// Presses the box at [index].
  Future<void> press0(WidgetTester tester, int index) async {
    await tester.tap(find.byWidget(drawnBoxes(tester).elementAt(index)));
    await tester.pump();
  }

  /// Puts [text] where the selection is, as one update of the text input.
  Future<void> insert(WidgetTester tester, String text) async {
    final value = input(tester).value;
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text:
            value.selection.textBefore(value.text) +
            text +
            value.selection.textAfter(value.text),
        selection: TextSelection.collapsed(
          offset: value.selection.start + text.length,
        ),
      ),
    );
    await tester.pump();
  }

  /// Types [code] from the first box on.
  Future<void> type(WidgetTester tester, String code) async {
    await press0(tester, 0);
    for (final digit in code.split('')) {
      await insert(tester, digit);
    }
  }

  AnimatedContainer box(WidgetTester tester, int index) =>
      drawnBoxes(tester).elementAt(index);

  group('RefractionOtpInput', () {
    final colors = RefractionThemeData.minimalLight().colors;

    testWidgets('keys typed faster than a frame all land', (tester) async {
      final complete = <String>[];
      await tester.pumpWidget(
        themed(RefractionOtpInput(autofocus: true, onCompleted: complete.add)),
      );
      await tester.pump();
      for (final digit in '604318'.split('')) {
        final value = input(tester).value;
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text:
                value.selection.textBefore(value.text) +
                digit +
                value.selection.textAfter(value.text),
            selection: TextSelection.collapsed(
              offset: value.selection.start + 1,
            ),
          ),
        );
      }
      await tester.pump();
      expect(code(tester), '604318');
      expect(complete, ['604318']);
    });

    testWidgets('several characters in one update carry on from the end of '
        'the code', (tester) async {
      final partial = <String>[];
      await tester.pumpWidget(
        themed(RefractionOtpInput(onChanged: partial.add)),
      );
      await type(tester, '12');
      partial.clear();
      await insert(tester, '345');
      expect(code(tester), '12345');
      expect(focused(tester), 5);
      expect(partial, ['12345']);
    });

    testWidgets('a key on a box further on is typed there', (tester) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 4)));
      await press0(tester, 2);
      await insert(tester, '7');
      expect(code(tester), '7');
      expect(focused(tester), 3);
      expect(
        find.descendant(
          of: find.byWidget(box(tester, 2)),
          matching: find.text('7'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a key pressed over a box typed before all others moved on '
        'still lands', (tester) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 4)));
      await type(tester, '1234');
      await press0(tester, 1);
      await insert(tester, '8');
      // The platform has not heard yet that the next digit is selected.
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '18934',
          selection: TextSelection.collapsed(offset: 3),
        ),
      );
      await tester.pump();
      expect(code(tester), '1894');
    });

    testWidgets('the focused empty box has a caret that blinks', (tester) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 2)));
      Finder caret(int index) => find.descendant(
        of: find.byWidget(box(tester, index)),
        matching: find.byType(ColoredBox),
      );
      expect(caret(0), findsNothing);
      await press0(tester, 0);
      expect(caret(0), findsOneWidget);
      expect(caret(1), findsNothing);
      await tester.pump(const Duration(milliseconds: 500));
      expect(caret(0), findsNothing);
      await tester.pump(const Duration(milliseconds: 500));
      expect(caret(0), findsOneWidget);
      await insert(tester, '4');
      expect(caret(0), findsNothing);
      expect(caret(1), findsOneWidget);
    });

    testWidgets('only the box under the pointer looks hovered', (tester) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 2)));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byWidget(box(tester, 1))));
      await tester.pumpAndSettle();
      expect(outline(box(tester, 0)).color, colors.input);
      expect(
        outline(box(tester, 1)).color,
        colors.foreground.withValues(alpha: 0.25),
      );
    });

    testWidgets('a pointer on a disabled code may not type', (tester) async {
      await tester.pumpWidget(
        themed(const RefractionOtpInput(length: 2, enabled: false)),
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).mouseCursor,
        SystemMouseCursors.forbidden,
      );
    });

    testWidgets('large text makes all the boxes as high', (tester) async {
      await tester.pumpWidget(
        themed(
          const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: RefractionOtpInput(length: 3),
          ),
          width: 320,
        ),
      );
      await type(tester, '8');
      final heights = {
        for (var i = 0; i < 3; i++)
          tester.getSize(find.byWidget(box(tester, i))).height,
      };
      expect(heights, hasLength(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a digit is typed over in its own box', (tester) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 3)));
      await type(tester, '12');
      await press0(tester, 0);
      expect(
        input(tester).selection,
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
      expect(focused(tester), 1);
    });

    testWidgets('the arrow keys move from box to box', (tester) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 3)));
      await type(tester, '12');
      expect(focused(tester), 2);
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(focused(tester), 1);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(focused(tester), 2);
      expect(code(tester), '12');
    });

    testWidgets('the same digit typed over itself moves on', (tester) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 2)));
      await type(tester, '1');
      await press0(tester, 0);
      await press(tester, LogicalKeyboardKey.digit1);
      expect(focused(tester), 1);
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
      await press0(tester, index);
      if (caret != null) {
        input(tester).selection = TextSelection.collapsed(offset: caret);
      }
      await tester
          .state<EditableTextState>(find.byType(EditableText))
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
        expect(focused(tester), isNot(index == 5 ? -2 : index));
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
      expect(focused(tester), 1);
    });

    testWidgets('a letter typed over a digit is refused', (tester) async {
      final partial = <String>[];
      await tester.pumpWidget(
        themed(RefractionOtpInput(length: 3, onChanged: partial.add)),
      );
      await type(tester, '12');
      partial.clear();
      await press0(tester, 1);
      await insert(tester, 'a');
      expect(code(tester), '12');
      expect(focused(tester), 1);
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
      await press0(tester, 3);
      await insert(tester, 'x');
      expect(complete, ['K7Qx']);
      await paste(tester, 2, ' AB\nC1 ');
      expect(code(tester), 'ABC1');
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.keyboardType, TextInputType.text);
      expect(field.autocorrect, isFalse);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Character 1 of 4')),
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
      expect(focused(tester), 2);
      await press0(tester, 1);
      await press(tester, LogicalKeyboardKey.backspace);
      expect(code(tester), '1');
      expect(focused(tester), 1);
      await press(tester, LogicalKeyboardKey.backspace);
      await press(tester, LogicalKeyboardKey.backspace);
      expect(code(tester), '');
      expect(focused(tester), 0);
      expect(partial, ['12', '1', '']);
    });

    testWidgets('emptying a box on a touch keyboard goes back to the one '
        'before it', (tester) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 3)));
      await type(tester, '12');
      await press0(tester, 1);
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '1',
          selection: TextSelection.collapsed(offset: 1),
        ),
      );
      await tester.pump();
      expect(code(tester), '1');
      expect(focused(tester), 0);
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
        expect(focused(tester), stays ? 1 : -1, reason: '$platform');
      }
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('where there is no room the boxes grow narrower, not lower', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(const RefractionOtpInput(length: 8), width: 320),
      );
      final size = tester.getSize(find.byType(TextField));
      final first = box(tester, 0);
      final width = tester.getSize(find.byWidget(first)).width;
      expect(width, moreOrLessEquals((320 - 7 * 8) / 8));
      expect(
        tester.getSize(find.byWidget(first)).height,
        RefractionThemeData.minimalLight().controlHeightMd,
      );
      expect(size.width, lessThan(width));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Delete empties the box and stays in it', (tester) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 3)));
      await type(tester, '12');
      await press0(tester, 0);
      await press(tester, LogicalKeyboardKey.delete);
      expect(code(tester), '2');
      expect(focused(tester), 0);
    });

    testWidgets('Tab starts at the first box on a right to left page', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          const RefractionOtpInput(length: 3),
          direction: TextDirection.rtl,
        ),
      );
      await press(tester, LogicalKeyboardKey.tab);
      expect(focused(tester), 0);
      await press(tester, LogicalKeyboardKey.tab);
      expect(focused(tester), 1);
    });

    testWidgets('asked for the focus, it gives it to the box to type in next', (
      tester,
    ) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        themed(RefractionOtpInput(length: 3, focusNode: focus)),
      );
      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(focused(tester), 0);
      await type(tester, '12');
      await press0(tester, 0);
      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(focused(tester), 2);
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
          tester.getSize(
            find.descendant(
              of: find.byType(RefractionOtpInput),
              matching: find.byType(Row),
            ),
          ),
          Size(height * 2 + gap, height),
          reason: '$size',
        );
        final text = tester.widget<TextField>(find.byType(TextField)).style!;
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
        final boxes = tester.getRect(
          find.descendant(
            of: find.byType(RefractionOtpInput),
            matching: find.byType(Row),
          ),
        );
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
      expect(tester.widget<Text>(find.byType(Text).first).style!.color, own);
      // As wide as high.
      expect(
        tester.getSize(
          find.descendant(
            of: find.byType(RefractionOtpInput),
            matching: find.byType(Row),
          ),
        ),
        const Size(108, 50),
      );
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
      expect(focused(tester), 2);
      await type(tester, '3456');
      // The two digits are pasted over the one that is there.
      await paste(tester, 3, '78');
      expect(code(tester), '78');
      expect(complete, ['3456']);
    });

    testWidgets('what is typed or pasted beside a digit takes its place', (
      tester,
    ) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 4)));
      for (final caret in [0, 1]) {
        await type(tester, '1');
        await press0(tester, 0);
        input(tester).selection = TextSelection.collapsed(offset: caret);
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: caret == 0 ? '91' : '19',
            selection: TextSelection.collapsed(offset: caret + 1),
          ),
        );
        await tester.pump();
        expect(code(tester), '9');
        expect(focused(tester), 1);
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
      expect(tester.widget<TextField>(find.byType(TextField)).autofillHints, [
        AutofillHints.oneTimeCode,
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
            .getSemantics(find.bySemanticsLabel('Digit 1 of 2'))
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
            .getSemantics(find.bySemanticsLabel('Digit 1 of 2'))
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
      await tester.tap(find.byType(TextField), warnIfMissed: false);
      await tester.pump();
      expect(focused(tester), -1);
      expect(
        tester.widget<Opacity>(find.byType(Opacity).first).opacity,
        lessThan(1),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Digit 1 of 2')),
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
      tester.binding.focusManager.primaryFocus!.unfocus();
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
      expect(
        tester.getSize(
          find.descendant(
            of: find.byType(RefractionOtpInput),
            matching: find.byType(Row),
          ),
        ),
        const Size(88, 40),
      );
    });

    testWidgets('names every box for a screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 4)));
      for (var index = 0; index < 4; index++) {
        expect(
          tester.getSemantics(find.bySemanticsLabel('Digit ${index + 1} of 4')),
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
      expect(drawnBoxes(tester), hasLength(4));
      expect(code(tester), '1');
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 1)));
      expect(drawnBoxes(tester), hasLength(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a digit stands in the middle of its box', (tester) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(length: 2)));
      await type(tester, '8');
      await tester.pumpAndSettle();
      expect(
        tester
            .getCenter(
              find.descendant(
                of: find.byWidget(box(tester, 0)),
                matching: find.byType(Text),
              ),
            )
            .dx,
        moreOrLessEquals(
          tester.getCenter(find.byWidget(box(tester, 0))).dx,
          epsilon: 0.5,
        ),
      );
    });

    testWidgets('boxes shrink together where they do not fit', (tester) async {
      await tester.pumpWidget(themed(const RefractionOtpInput(), width: 200));
      expect(tester.takeException(), isNull);
      expect(
        tester
            .getSize(
              find.descendant(
                of: find.byType(RefractionOtpInput),
                matching: find.byType(Row),
              ),
            )
            .width,
        200,
      );
    });

    testWidgets('a code runs from left to right on every page', (tester) async {
      await tester.pumpWidget(
        themed(
          const RefractionOtpInput(length: 2),
          direction: TextDirection.rtl,
        ),
      );
      expect(
        tester.getCenter(find.byWidget(box(tester, 0))).dx,
        lessThan(tester.getCenter(find.byWidget(box(tester, 1))).dx),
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
      expect(
        tester.getSize(
          find.descendant(
            of: find.byType(RefractionOtpInput),
            matching: find.byType(Row),
          ),
        ),
        const Size(110, 60),
      );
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
      expect(
        tester.getSize(
          find.descendant(
            of: find.byType(RefractionOtpInput),
            matching: find.byType(Row),
          ),
        ),
        const Size(110, 60),
      );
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
      expect(focused(tester), 0);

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
      expect(focused(tester), -1);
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
