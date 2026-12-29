import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/field_action.dart';

import 'theme_sweep.dart';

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

bool _masked(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).obscureText;

Color? _eyeColor(WidgetTester tester) {
  final eye = findLineIcon(RefractionIcons.eye);
  return tester.widget<RefractionIcon>(eye).color ??
      IconTheme.of(tester.element(eye)).color;
}

void main() {
  testWidgets('a label of its own is its name, in place of the placeholder', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const RefractionPasswordInput(
        semanticLabel: 'New password',
        placeholder: 'At least 12 characters',
      ),
    );
    final said = tester.getSemantics(find.byType(TextField));
    expect(said.label, 'New password');
    expect(said.hint, isEmpty);
    handle.dispose();
  });

  testWidgets('the eye takes its own width and a press just beside it', (
    tester,
  ) async {
    await _pump(tester, const RefractionPasswordInput());
    final toggle = find.byType(FieldAction);
    expect(tester.getSize(toggle).width, 16);

    await tester.tapAt(
      tester.getRect(toggle).centerLeft - const Offset(3, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    expect(_masked(tester), isFalse);
  });

  expectReadableInEveryTheme(
    'a password field in every state',
    () => const Column(
      spacing: 8,
      children: [
        RefractionPasswordInput(placeholder: 'Password'),
        RefractionPasswordInput(
          placeholder: 'Valid',
          leadingIcon: Icon(Icons.lock_outline),
          validationState: RefractionInputValidationState.valid,
        ),
        RefractionPasswordInput(
          placeholder: 'Invalid',
          validationState: RefractionInputValidationState.invalid,
        ),
      ],
    ),
  );

  testWidgets('is as high as an input, its eye in line with the padding', (
    tester,
  ) async {
    await _pump(tester, const RefractionPasswordInput(placeholder: 'Password'));
    final field = tester.getRect(find.byType(RefractionPasswordInput));
    final eye = tester.getRect(findLineIcon(RefractionIcons.eye));
    expect(field.height, _light.controlHeightMd);
    expect(field.right - eye.right, _light.spacingMd + _light.borderWidth);
    expect(eye.center.dy, field.center.dy);
  });

  testWidgets('the keyboard reaches the eye and presses it', (tester) async {
    await _pump(tester, const RefractionPasswordInput());
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(_masked(tester), isFalse);
  });

  testWidgets('a screen reader hears what the eye does now', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, const RefractionPasswordInput());
    expect(
      tester.getSemantics(find.bySemanticsLabel('Show password')),
      matchesSemantics(
        label: 'Show password',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    await tester.tap(findLineIcon(RefractionIcons.eye));
    await tester.pump();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Hide password')),
      isSemantics(isButton: true, hasToggledState: false),
    );
    semantics.dispose();
  });

  testWidgets('the pointer on the eye is not on the field', (tester) async {
    await _pump(tester, const RefractionPasswordInput());
    Color border() =>
        (tester
                    .widget<AnimatedContainer>(find.byType(AnimatedContainer))
                    .decoration!
                as BoxDecoration)
            .border!
            .top
            .color;
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byType(TextField)));
    await tester.pumpAndSettle();
    expect(border(), isNot(_light.colors.input));
    await mouse.moveTo(tester.getCenter(findLineIcon(RefractionIcons.eye)));
    await tester.pumpAndSettle();
    expect(border(), _light.colors.input);
  });

  testWidgets('the eye of a disabled field does nothing', (tester) async {
    await _pump(tester, const RefractionPasswordInput(disabled: true));
    await tester.tap(findLineIcon(RefractionIcons.eye));
    await tester.pump();
    expect(_masked(tester), isTrue);
  });

  testWidgets('its own style wins over the theme\'s, and that over tokens', (
    tester,
  ) async {
    const field = RefractionPasswordInput();
    await _pump(tester, field);
    expect(_eyeColor(tester), _light.colors.mutedForeground);

    final themed = _light.copyWith(
      componentStyles: const [RefractionInputStyle(iconColor: Colors.teal)],
    );
    await _pump(tester, field, themed);
    expect(_eyeColor(tester), Colors.teal);

    await _pump(
      tester,
      const RefractionPasswordInput(
        style: RefractionInputStyle(iconColor: Colors.pink),
      ),
      themed,
    );
    expect(_eyeColor(tester), Colors.pink);
  });

  testWidgets('the eye has a style of its own, over that of the field', (
    tester,
  ) async {
    const eye = RefractionPasswordInputStyle(
      toggleForeground: Colors.pink,
      toggleHoverForeground: Colors.purple,
      toggleFocusRingColor: Colors.orange,
      toggleBorderRadius: BorderRadius.all(Radius.circular(9)),
    );
    const field = RefractionPasswordInput(
      style: RefractionInputStyle(iconColor: Colors.teal),
      toggleStyle: eye,
    );
    await _pump(tester, field);
    expect(_eyeColor(tester), Colors.pink);

    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final ring = find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration ==
              BoxDecoration(
                borderRadius: eye.toggleBorderRadius,
                border: Border.all(
                  color: Colors.orange,
                  width: _light.focusRingWidth,
                ),
              ),
    );
    expect(tester.getSize(ring), const Size(28, 28));
    expect(
      tester.getCenter(ring),
      tester.getCenter(findLineIcon(RefractionIcons.eye)),
    );

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(
      location: tester.getCenter(findLineIcon(RefractionIcons.eye)),
    );
    await tester.pump();
    expect(_eyeColor(tester), Colors.purple);

    // The theme says it for every field.
    await _pump(
      tester,
      const RefractionPasswordInput(),
      _light.copyWith(
        componentStyles: const [
          RefractionPasswordInputStyle(toggleForeground: Colors.green),
        ],
      ),
    );
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(_eyeColor(tester), Colors.green);
  });

  testWidgets('has the sizes of an input', (tester) async {
    for (final (size, height) in [
      (RefractionInputSize.sm, _light.controlHeightSm),
      (RefractionInputSize.defaultSize, _light.controlHeightMd),
      (RefractionInputSize.lg, _light.controlHeightLg),
    ]) {
      await _pump(tester, RefractionPasswordInput(size: size));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(RefractionPasswordInput)).height,
        height,
      );
    }
  });

  testWidgets('a screen reader hears that it must be filled in', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, const RefractionPasswordInput(required: true));
    expect(
      tester.getSemantics(find.byType(EditableText)),
      isSemantics(isTextField: true, isRequired: true),
    );
    semantics.dispose();
  });

  testWidgets('the old name is the same widget', (tester) async {
    // ignore: deprecated_member_use_from_same_package
    const RefractionPasswordInput field = RefractionPasswordField();
    await _pump(tester, field);
    expect(find.byType(RefractionPasswordInput), findsOneWidget);
  });

  testWidgets('a password manager knows what to fill in', (tester) async {
    TextField field() => tester.widget(find.byType(TextField));
    await _pump(tester, const RefractionPasswordInput());
    expect(field().autofillHints, [AutofillHints.password]);
    expect(field().autocorrect, isFalse);

    await _pump(
      tester,
      const RefractionPasswordInput(
        autofillHints: [AutofillHints.newPassword],
        textInputAction: TextInputAction.done,
        keyboardType: TextInputType.visiblePassword,
      ),
    );
    expect(field().autofillHints, [AutofillHints.newPassword]);
    expect(field().textInputAction, TextInputAction.done);
    expect(field().keyboardType, TextInputType.visiblePassword);

    await _pump(tester, const RefractionPasswordInput(autofillHints: null));
    expect(field().autofillHints, isNull);
  });

  testWidgets('one that is only read can still be shown', (tester) async {
    await _pump(tester, const RefractionPasswordInput(readOnly: true));
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
    await tester.tap(findLineIcon(RefractionIcons.eye));
    await tester.pump();
    expect(_masked(tester), isFalse);
  });
}
