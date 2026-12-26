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

  testWidgets('its hint is darker while it is only read, and it casts no '
      'shadow', (tester) async {
    Color? hint() => tester
        .widget<TextField>(find.byType(TextField))
        .decoration!
        .hintStyle!
        .color;
    await _pump(tester, const RefractionTextarea(placeholder: 'Notes'));
    expect(hint(), _light.colors.placeholder);
    expect(_box(tester).boxShadow, _light.elevationSm);

    await _pump(
      tester,
      const RefractionTextarea(placeholder: 'Notes', readOnly: true),
    );
    await tester.pumpAndSettle();
    expect(hint(), _light.colors.mutedForeground);
    expect(_box(tester).boxShadow, anyOf(isNull, isEmpty));

    const own = Color(0xFF112233);
    await _pump(
      tester,
      const RefractionTextarea(
        placeholder: 'Notes',
        readOnly: true,
        style: RefractionTextareaStyle(readOnlyPlaceholderColor: own),
      ),
    );
    expect(hint(), own);
  });

  testWidgets('every size has its text and its least height', (tester) async {
    for (final (size, fontSize, height) in [
      (RefractionInputSize.sm, 12.0, 54.0),
      (RefractionInputSize.defaultSize, 14.0, 60.0),
      (RefractionInputSize.lg, 16.0, 80.0),
    ]) {
      await _pump(tester, RefractionTextarea(size: size));
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.style!.fontSize, fontSize, reason: '$size');
      expect(field.minLines, 2);
      expect(
        tester.getSize(find.byType(RefractionTextarea)).height,
        height,
        reason: '$size',
      );
    }
  });

  testWidgets('a style can correct one size', (tester) async {
    const style = RefractionTextareaStyle(
      sizes: {RefractionInputSize.lg: RefractionTextareaStyle(minHeight: 200)},
    );
    double height() => tester.getSize(find.byType(RefractionTextarea)).height;
    await _pump(tester, const RefractionTextarea(style: style));
    await tester.pumpAndSettle();
    expect(height(), 60);
    await _pump(
      tester,
      const RefractionTextarea(size: RefractionInputSize.lg, style: style),
    );
    await tester.pumpAndSettle();
    expect(height(), 200);
  });

  testWidgets('it is as high as the lines it is told to show', (tester) async {
    double height() => tester.getSize(find.byType(RefractionTextarea)).height;
    await _pump(tester, const RefractionTextarea(minLines: 1));
    // A line and its room are 39, and it is never less high than an input.
    expect(height(), _light.controlHeightMd);
    await _pump(tester, const RefractionTextarea(minLines: 4));
    await tester.pumpAndSettle();
    expect(height(), 102);
    // It shows no more lines than it may have.
    await _pump(tester, const RefractionTextarea(maxLines: 1));
    expect(tester.takeException(), isNull);
    expect(tester.widget<TextField>(find.byType(TextField)).minLines, 1);
  });

  testWidgets('a required one says so, and a disabled one is as pale as its '
      'style says', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, const RefractionTextarea(required: true));
    expect(
      tester.getSemantics(find.byType(TextField)),
      isSemantics(hasRequiredState: true, isRequired: true),
    );
    await _pump(
      tester,
      const RefractionTextarea(
        disabled: true,
        style: RefractionTextareaStyle(disabledOpacity: 0.3),
      ),
    );
    expect(
      tester
          .widget<Opacity>(
            find.descendant(
              of: find.byType(RefractionTextarea),
              matching: find.byType(Opacity),
            ),
          )
          .opacity,
      0.3,
    );
    semantics.dispose();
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
