import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

final _light = RefractionThemeData.light();

Future<void> _pump(
  WidgetTester tester,
  Widget child, [
  RefractionThemeData? data,
]) => tester.pumpWidget(
  MaterialApp(
    home: RefractionTheme(
      data: data ?? _light,
      child: Scaffold(
        body: Center(child: SizedBox(width: 320, child: child)),
      ),
    ),
  ),
);

AnimatedContainer _frame(WidgetTester tester) => tester.widget(
  find.descendant(
    of: find.byType(RefractionInput),
    matching: find.byType(AnimatedContainer),
  ),
);

BoxDecoration _box(WidgetTester tester) =>
    _frame(tester).decoration! as BoxDecoration;

Color _outline(WidgetTester tester) =>
    (_box(tester).border! as Border).top.color;

Color? _ring(WidgetTester tester) {
  final ring = _frame(tester).foregroundDecoration as BoxDecoration?;
  return (ring?.border as Border?)?.top.color;
}

void main() {
  expectReadableInEveryTheme(
    'an input in every state',
    () => const Column(
      spacing: 8,
      children: [
        RefractionInput(placeholder: 'Placeholder'),
        RefractionInput(
          placeholder: 'With icons',
          leadingIcon: Icon(Icons.mail_outline),
          prefix: Text('https://'),
          suffix: Text('.com'),
          trailingIcon: Icon(Icons.info_outline),
        ),
        RefractionInput(placeholder: 'Small', size: RefractionInputSize.sm),
        RefractionInput(placeholder: 'Large', size: RefractionInputSize.lg),
        RefractionInput(
          placeholder: 'Valid',
          validationState: RefractionInputValidationState.valid,
        ),
        RefractionInput(
          placeholder: 'Invalid',
          validationState: RefractionInputValidationState.invalid,
        ),
        RefractionInput(placeholder: 'Several lines', maxLines: 3),
        RefractionInput(placeholder: 'Only read', readOnly: true),
      ],
    ),
  );

  testWidgets('is as high as the controls beside it', (tester) async {
    await _pump(tester, const RefractionInput(placeholder: 'Name'));
    expect(
      tester.getSize(find.byType(RefractionInput)).height,
      _light.controlHeightMd,
    );
  });

  testWidgets('getting the focus draws a ring and moves nothing', (
    tester,
  ) async {
    await _pump(tester, const RefractionInput(placeholder: 'Name'));
    final size = tester.getSize(find.byType(RefractionInput));
    final text = tester.getTopLeft(find.byType(EditableText));
    expect(_ring(tester), isNull);

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(_ring(tester), _light.colors.ring);
    expect(tester.getSize(find.byType(RefractionInput)), size);
    expect(tester.getTopLeft(find.byType(EditableText)), text);
  });

  testWidgets('a press beside the text gives it the focus and keeps it', (
    tester,
  ) async {
    await _pump(
      tester,
      const RefractionInput(leadingIcon: Icon(Icons.mail_outline)),
    );
    for (var press = 0; press < 2; press++) {
      await tester.tap(find.byIcon(Icons.mail_outline));
      await tester.pumpAndSettle();
      expect(_ring(tester), _light.colors.ring);
    }
  });

  testWidgets('typing starts with the press that gives it the focus', (
    tester,
  ) async {
    var typed = '';
    await _pump(tester, RefractionInput(onChanged: (value) => typed = value));
    await tester.tap(find.byType(RefractionInput));
    await tester.pumpAndSettle();
    tester.testTextInput.enterText('Ada');
    await tester.pump();
    expect(typed, 'Ada');
  });

  testWidgets('a disabled input takes no focus', (tester) async {
    await _pump(
      tester,
      const RefractionInput(
        disabled: true,
        leadingIcon: Icon(Icons.mail_outline),
      ),
    );
    await tester.tap(find.byIcon(Icons.mail_outline));
    await tester.pumpAndSettle();
    expect(_ring(tester), isNull);
    expect(
      tester
          .widget<Opacity>(
            find
                .descendant(
                  of: find.byType(RefractionInput),
                  matching: find.byType(Opacity),
                )
                .first,
          )
          .opacity,
      _light.disabledOpacity,
    );
  });

  testWidgets('the outline answers to the pointer', (tester) async {
    await _pump(tester, const RefractionInput(placeholder: 'Name'));
    expect(_outline(tester), _light.colors.input);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byType(RefractionInput)));
    await tester.pumpAndSettle();
    expect(_outline(tester), isNot(_light.colors.input));
  });

  testWidgets('a state colors the outline and the ring', (tester) async {
    for (final (state, color) in [
      (RefractionInputValidationState.valid, _light.colors.successText),
      (RefractionInputValidationState.invalid, _light.colors.destructiveText),
    ]) {
      await _pump(
        tester,
        RefractionInput(key: ValueKey(state), validationState: state),
      );
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(_outline(tester), color);
      expect(_ring(tester), color);
    }
  });

  testWidgets('its own style wins over the theme style, which wins over the '
      'tokens', (tester) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    await _pump(tester, const RefractionInput());
    expect(_box(tester).color, _light.colors.background);

    final data = _light.copyWith(
      componentStyles: const [
        RefractionInputStyle(
          background: themed,
          borderRadius: BorderRadius.zero,
          height: 51,
        ),
      ],
    );
    await _pump(tester, const RefractionInput(), data);
    await tester.pumpAndSettle();
    expect(_box(tester).color, themed);
    expect(tester.getSize(find.byType(RefractionInput)).height, 51);

    await _pump(
      tester,
      const RefractionInput(style: RefractionInputStyle(background: own)),
      data,
    );
    await tester.pumpAndSettle();
    expect(_box(tester).color, own);
    expect(_box(tester).borderRadius, BorderRadius.zero);
  });

  testWidgets('says to the keyboard what the text is', (tester) async {
    await _pump(
      tester,
      RefractionInput(
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        textCapitalization: TextCapitalization.words,
        autofillHints: const [AutofillHints.email],
        autocorrect: false,
        inputFormatters: [FilteringTextInputFormatter.deny(' ')],
      ),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.keyboardType, TextInputType.emailAddress);
    expect(field.textInputAction, TextInputAction.next);
    expect(field.textCapitalization, TextCapitalization.words);
    expect(field.autofillHints, [AutofillHints.email]);
    expect(field.autocorrect, isFalse);

    await tester.enterText(find.byType(TextField), 'ada @example.com');
    expect(field.controller!.text, 'ada@example.com');
  });

  testWidgets('one that is only read is told from the others', (tester) async {
    final text = TextEditingController(text: 'ada@example.com');
    addTearDown(text.dispose);
    await _pump(tester, RefractionInput(controller: text, readOnly: true));
    expect(_box(tester).color, _light.colors.muted);
    expect(_box(tester).color, isNot(_light.colors.background));
    // Not dimmed, as a disabled one is.
    expect(
      tester
          .widget<Opacity>(
            find
                .descendant(
                  of: find.byType(RefractionInput),
                  matching: find.byType(Opacity),
                )
                .first,
          )
          .opacity,
      1,
    );
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);

    // Its text can be selected with the keyboard.
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(_ring(tester), _light.colors.ring);

    const own = Color(0xFF112233);
    await _pump(
      tester,
      RefractionInput(
        controller: text,
        readOnly: true,
        style: const RefractionInputStyle(readOnlyBackground: own),
      ),
    );
    await tester.pumpAndSettle();
    expect(_box(tester).color, own);
  });

  testWidgets('is as high as a button of its size, with text to match', (
    tester,
  ) async {
    final type = _light.resolvedTypography;
    for (final (size, height, fontSize) in [
      (RefractionInputSize.sm, _light.controlHeightSm, type.caption.fontSize!),
      (
        RefractionInputSize.defaultSize,
        _light.controlHeightMd,
        type.body.fontSize!,
      ),
      (RefractionInputSize.lg, _light.controlHeightLg, type.body.fontSize! + 2),
    ]) {
      await _pump(tester, RefractionInput(placeholder: 'Name', size: size));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(RefractionInput)).height, height);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.style!.fontSize, fontSize);
      expect(tester.widget<Text>(find.text('Name')).style!.fontSize, fontSize);
    }
  });

  testWidgets('a style can correct one size', (tester) async {
    final theme = _light.copyWith(
      componentStyles: const [
        RefractionInputStyle(
          borderColor: Colors.teal,
          sizes: {RefractionInputSize.lg: RefractionInputStyle(height: 52)},
        ),
      ],
    );
    double height() => tester.getSize(find.byType(RefractionInput)).height;
    await _pump(tester, const RefractionInput(), theme);
    await tester.pumpAndSettle();
    expect(height(), _light.controlHeightMd);
    const large = RefractionInputSize.lg;
    await _pump(tester, const RefractionInput(size: large), theme);
    await tester.pumpAndSettle();
    expect(height(), 52);
    expect(_box(tester).border!.top.color, Colors.teal);
    // What one field says for itself still comes first.
    await _pump(
      tester,
      const RefractionInput(
        size: large,
        style: RefractionInputStyle(height: 60),
      ),
      theme,
    );
    await tester.pumpAndSettle();
    expect(height(), 60);
  });

  testWidgets('says that it must have a value', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, const RefractionInput(required: true));
    expect(
      tester.getSemantics(find.byType(EditableText)),
      isSemantics(hasRequiredState: true, isRequired: true),
    );
    await _pump(tester, const RefractionInput());
    expect(
      tester.getSemantics(find.byType(EditableText)),
      isSemantics(hasRequiredState: false),
    );
    semantics.dispose();
  });

  testWidgets('an icon at its end stands after the check of a valid one', (
    tester,
  ) async {
    await _pump(
      tester,
      const RefractionInput(
        trailingIcon: Icon(Icons.info_outline),
        validationState: RefractionInputValidationState.valid,
      ),
    );
    final icon = tester.getRect(find.byIcon(Icons.info_outline));
    final check = tester.getRect(findLineIcon(RefractionIcons.check));
    final input = tester.getRect(find.byType(RefractionInput));
    expect(icon.size, const Size.square(16));
    expect(icon.left - check.right, _light.spacingSm);
    expect(input.right - icon.right, _light.spacingMd + _light.borderWidth);
    expect(
      IconTheme.of(tester.element(find.byIcon(Icons.info_outline))).color,
      _light.colors.mutedForeground,
    );
  });

  testWidgets('has a soft shadow, and none while it is only read', (
    tester,
  ) async {
    await _pump(tester, const RefractionInput());
    expect(_box(tester).boxShadow, _light.elevationSm);

    await _pump(tester, const RefractionInput(readOnly: true));
    await tester.pumpAndSettle();
    expect(_box(tester).boxShadow, isNull);

    const own = [BoxShadow(blurRadius: 9)];
    await _pump(
      tester,
      const RefractionInput(style: RefractionInputStyle(shadow: own)),
    );
    await tester.pumpAndSettle();
    expect(_box(tester).boxShadow, own);
  });

  testWidgets('its hint is as clear as other quiet text on the fill of one '
      'that is only read', (tester) async {
    Color? hint() => tester.widget<Text>(find.text('Nothing yet')).style!.color;
    await _pump(tester, const RefractionInput(placeholder: 'Nothing yet'));
    expect(hint(), _light.colors.placeholder);

    await _pump(
      tester,
      const RefractionInput(placeholder: 'Nothing yet', readOnly: true),
    );
    expect(hint(), _light.colors.mutedForeground);

    const own = Color(0xFF112233);
    await _pump(
      tester,
      const RefractionInput(
        placeholder: 'Nothing yet',
        readOnly: true,
        style: RefractionInputStyle(readOnlyPlaceholderColor: own),
      ),
    );
    expect(hint(), own);
  });

  testWidgets('a disabled one keeps its fill and is as faint as its style '
      'says', (tester) async {
    await _pump(
      tester,
      const RefractionInput(
        disabled: true,
        style: RefractionInputStyle(disabledOpacity: 0.3),
      ),
    );
    expect(_box(tester).color, _light.colors.background);
    final opacity = tester.widget<Opacity>(
      find
          .descendant(
            of: find.byType(RefractionInput),
            matching: find.byType(Opacity),
          )
          .first,
    );
    expect(opacity.opacity, 0.3);
  });

  testWidgets('the error of its field wins over a valid value', (tester) async {
    await _pump(
      tester,
      const RefractionField(
        label: 'Email',
        error: 'This address is taken.',
        child: RefractionInput(
          validationState: RefractionInputValidationState.valid,
        ),
      ),
    );
    expect(_outline(tester), _light.colors.destructiveText);
    expect(findLineIcon(RefractionIcons.check), findsNothing);
  });

  testWidgets('starts at the right in a language read from the right', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionInput(
          leadingIcon: Icon(Icons.mail_outline),
          trailingIcon: Icon(Icons.info_outline),
        ),
        direction: TextDirection.rtl,
        width: 320,
      ),
    );
    expect(
      tester.getCenter(find.byIcon(Icons.mail_outline)).dx,
      greaterThan(tester.getCenter(find.byIcon(Icons.info_outline)).dx),
    );
  });

  testWidgets('a screen reader has its placeholder as a hint, not as a name', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await _pump(
      tester,
      Semantics(
        label: 'Name',
        child: RefractionInput(
          controller: controller,
          placeholder: 'Your name',
        ),
      ),
    );
    final node = find.byType(EditableText);
    expect(
      tester.getSemantics(node),
      isSemantics(isTextField: true, label: 'Name', hint: 'Your name'),
    );
    controller.text = 'Ada';
    await tester.pump();
    expect(tester.getSemantics(node), isSemantics(label: 'Name', hint: ''));
    handle.dispose();
  });

  testWidgets('takes the focus as it appears where it is asked to', (
    tester,
  ) async {
    await _pump(tester, const RefractionInput(autofocus: true));
    await tester.pump();
    expect(
      tester
          .state<EditableTextState>(find.byType(EditableText))
          .widget
          .focusNode
          .hasFocus,
      isTrue,
    );
  });

  testWidgets('Enter leaves the focus where it is on a computer', (
    tester,
  ) async {
    final submitted = <String>[];
    await _pump(tester, RefractionInput(onSubmitted: submitted.add));
    await tester.enterText(find.byType(TextField), 'Ada');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(submitted, ['Ada']);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('Enter in a field of one line submits the form around it', (
    tester,
  ) async {
    var sent = 0;
    for (final (action, sends) in [
      (null, 1),
      (TextInputAction.search, 1),
      (TextInputAction.next, 0),
    ]) {
      sent = 0;
      await _pump(
        tester,
        RefractionForm(
          key: UniqueKey(),
          onSubmit: () async => sent++,
          child: RefractionInput(textInputAction: action),
        ),
      );
      await tester.enterText(find.byType(EditableText), 'Ada');
      await tester.testTextInput.receiveAction(action ?? TextInputAction.done);
      await tester.pumpAndSettle();
      expect(sent, sends, reason: '$action');
    }
  });

  testWidgets('its caret has the colour of its text', (tester) async {
    const own = Color(0xff0f766e);
    await _pump(
      tester,
      const RefractionInput(style: RefractionInputStyle(foreground: own)),
    );
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).cursorColor,
      own,
    );
  });
}
