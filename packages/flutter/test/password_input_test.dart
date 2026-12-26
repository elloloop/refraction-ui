import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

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

Color? _eyeColor(WidgetTester tester) => tester
    .widget<RichText>(
      find.descendant(
        of: find.byIcon(Icons.visibility_outlined),
        matching: find.byType(RichText),
      ),
    )
    .text
    .style
    ?.color;

void main() {
  expectReadableInEveryTheme(
    'a password field in every state',
    () => const Column(
      spacing: 8,
      children: [
        RefractionPasswordField(placeholder: 'Password'),
        RefractionPasswordField(
          placeholder: 'Valid',
          leadingIcon: Icon(Icons.lock_outline),
          validationState: RefractionInputValidationState.valid,
        ),
        RefractionPasswordField(
          placeholder: 'Invalid',
          validationState: RefractionInputValidationState.invalid,
        ),
      ],
    ),
  );

  testWidgets('is as high as an input, its eye in line with the padding', (
    tester,
  ) async {
    await _pump(tester, const RefractionPasswordField(placeholder: 'Password'));
    final field = tester.getRect(find.byType(RefractionPasswordField));
    final eye = tester.getRect(find.byIcon(Icons.visibility_outlined));
    expect(field.height, _light.controlHeightMd);
    expect(field.right - eye.right, _light.spacingMd + _light.borderWidth);
    expect(eye.center.dy, field.center.dy);
  });

  testWidgets('the keyboard reaches the eye and presses it', (tester) async {
    await _pump(tester, const RefractionPasswordField());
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
    await _pump(tester, const RefractionPasswordField());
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
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(find.bySemanticsLabel('Hide password'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the eye of a disabled field does nothing', (tester) async {
    await _pump(tester, const RefractionPasswordField(disabled: true));
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(_masked(tester), isTrue);
  });

  testWidgets('its own style wins over the theme\'s, and that over tokens', (
    tester,
  ) async {
    const field = RefractionPasswordField();
    await _pump(tester, field);
    expect(_eyeColor(tester), _light.colors.mutedForeground);

    final themed = _light.copyWith(
      componentStyles: const [RefractionInputStyle(iconColor: Colors.teal)],
    );
    await _pump(tester, field, themed);
    expect(_eyeColor(tester), Colors.teal);

    await _pump(
      tester,
      const RefractionPasswordField(
        style: RefractionInputStyle(iconColor: Colors.pink),
      ),
      themed,
    );
    expect(_eyeColor(tester), Colors.pink);
  });

  testWidgets('a password manager knows what to fill in', (tester) async {
    TextField field() => tester.widget(find.byType(TextField));
    await _pump(tester, const RefractionPasswordField());
    expect(field().autofillHints, [AutofillHints.password]);
    expect(field().autocorrect, isFalse);

    await _pump(
      tester,
      const RefractionPasswordField(
        autofillHints: [AutofillHints.newPassword],
        textInputAction: TextInputAction.done,
        keyboardType: TextInputType.visiblePassword,
      ),
    );
    expect(field().autofillHints, [AutofillHints.newPassword]);
    expect(field().textInputAction, TextInputAction.done);
    expect(field().keyboardType, TextInputType.visiblePassword);

    await _pump(tester, const RefractionPasswordField(autofillHints: null));
    expect(field().autofillHints, isNull);
  });

  testWidgets('one that is only read can still be shown', (tester) async {
    await _pump(tester, const RefractionPasswordField(readOnly: true));
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(_masked(tester), isFalse);
  });
}
