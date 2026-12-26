import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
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

AnimatedContainer _frame(WidgetTester tester) => tester.widget(
  find.descendant(
    of: find.byType(RefractionTextarea),
    matching: find.byType(AnimatedContainer),
  ),
);

BoxDecoration _box(WidgetTester tester) =>
    _frame(tester).decoration! as BoxDecoration;

BoxBorder? _ring(WidgetTester tester) =>
    (_frame(tester).foregroundDecoration! as BoxDecoration).border;

void main() {
  final text = TextEditingController(text: 'First line\nSecond line');
  tearDownAll(text.dispose);

  expectReadableInEveryTheme(
    'a text area, empty and full, invalid and only read',
    () => Column(
      spacing: 8,
      children: [
        const RefractionTextarea(placeholder: 'Type your message here.'),
        RefractionTextarea(controller: text),
        RefractionTextarea(controller: text, invalid: true),
        RefractionTextarea(controller: text, readOnly: true),
      ],
    ),
  );

  testWidgets('getting the focus draws a ring, moves nothing and types', (
    tester,
  ) async {
    var typed = '';
    await _pump(
      tester,
      RefractionTextarea(onChanged: (value) => typed = value),
    );
    final size = tester.getSize(find.byType(RefractionTextarea));
    expect(_ring(tester), isNull);

    await tester.tap(find.byType(RefractionTextarea));
    await tester.pumpAndSettle();
    expect((_ring(tester)! as Border).top.color, _light.colors.ring);
    expect(tester.getSize(find.byType(RefractionTextarea)), size);

    tester.testTextInput.enterText('Ada');
    await tester.pump();
    expect(typed, 'Ada');
  });

  testWidgets('a disabled text area takes no focus', (tester) async {
    await _pump(tester, const RefractionTextarea(disabled: true));
    await tester.tap(find.byType(RefractionTextarea));
    await tester.pumpAndSettle();
    expect(_ring(tester), isNull);
  });

  testWidgets('its own style wins over the theme style, which wins over the '
      'tokens', (tester) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    await _pump(tester, const RefractionTextarea());
    expect(_box(tester).color, _light.colors.background);

    final data = _light.copyWith(
      componentStyles: const [
        RefractionTextareaStyle(
          background: themed,
          borderRadius: BorderRadius.zero,
          minHeight: 151,
        ),
      ],
    );
    await _pump(tester, const RefractionTextarea(), data);
    await tester.pumpAndSettle();
    expect(_box(tester).color, themed);
    expect(tester.getSize(find.byType(RefractionTextarea)).height, 151);

    await _pump(
      tester,
      const RefractionTextarea(style: RefractionTextareaStyle(background: own)),
      data,
    );
    await tester.pumpAndSettle();
    expect(_box(tester).color, own);
    expect(_box(tester).borderRadius, BorderRadius.zero);
  });

  testWidgets('an invalid one is outlined as an error, and says so', (
    tester,
  ) async {
    SemanticsValidationResult result() => tester
        .getSemantics(find.byType(TextField))
        .getSemanticsData()
        .validationResult;
    await _pump(tester, const RefractionTextarea());
    expect(_box(tester).border!.top.color, _light.colors.input);
    expect(result(), SemanticsValidationResult.none);

    await _pump(tester, const RefractionTextarea(invalid: true));
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(_box(tester).border!.top.color, _light.colors.destructiveText);
    expect(_ring(tester)!.top.color, _light.colors.destructiveText);
    expect(result(), SemanticsValidationResult.invalid);

    const own = Color(0xFF112233);
    await _pump(
      tester,
      const RefractionTextarea(
        invalid: true,
        style: RefractionTextareaStyle(invalidColor: own),
      ),
    );
    await tester.pumpAndSettle();
    expect(_box(tester).border!.top.color, own);
  });

  testWidgets('one that is only read is filled', (tester) async {
    await _pump(tester, RefractionTextarea(controller: text, readOnly: true));
    expect(_box(tester).color, _light.colors.muted);
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
  });

  testWidgets('says to the keyboard what the text is', (tester) async {
    TextField field() => tester.widget(find.byType(TextField));
    await _pump(tester, const RefractionTextarea());
    expect(field().keyboardType, TextInputType.multiline);

    await _pump(
      tester,
      RefractionTextarea(
        keyboardType: TextInputType.streetAddress,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.sentences,
        autofillHints: const [AutofillHints.fullStreetAddress],
        inputFormatters: [LengthLimitingTextInputFormatter(4)],
      ),
    );
    expect(field().keyboardType, TextInputType.streetAddress);
    expect(field().textInputAction, TextInputAction.done);
    expect(field().textCapitalization, TextCapitalization.sentences);
    expect(field().autofillHints, [AutofillHints.fullStreetAddress]);
    await tester.enterText(find.byType(TextField), '12345');
    expect(field().controller!.text, '1234');
  });
}
