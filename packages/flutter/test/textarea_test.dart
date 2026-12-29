import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/theme_measures.dart';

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

  testWidgets('lines break where a browser breaks them: the caret takes no '
      'width from the padding', (tester) async {
    await _pump(tester, const RefractionTextarea());
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.cursorWidth, 1);

    final area = tester.getRect(find.byType(RefractionTextarea));
    final typed = tester.getRect(find.byType(EditableText));
    final side = _light.spacingMd + _light.lineWidth;
    expect(typed.left - area.left, side);
    // The two pixels Flutter keeps for the caret come out of the padding.
    expect(area.right - typed.right, side - 2);
  });

  testWidgets('a label of its own is its name, in place of the placeholder', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const Column(
        children: [
          RefractionTextarea(semanticLabel: 'Notes', placeholder: 'Write'),
          RefractionInput(semanticLabel: 'Email', placeholder: 'you@work'),
        ],
      ),
    );
    for (final (name, type) in [
      ('Notes', RefractionTextarea),
      ('Email', RefractionInput),
    ]) {
      final said = tester.getSemantics(
        find.descendant(
          of: find.byType(type),
          matching: find.byType(TextField),
        ),
      );
      expect(said.label, name);
      expect(said.hint, isEmpty);
    }
    handle.dispose();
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
    Color? hint() => tester.widget<Text>(find.text('Notes')).style!.color;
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
    // Never less high than its size, as in a browser.
    expect(height(), 60);
    await _pump(tester, const RefractionTextarea(minLines: 4));
    await tester.pumpAndSettle();
    expect(height(), 102);
    // It shows no more lines than it may have, and with both it is as high as
    // they are.
    await _pump(tester, const RefractionTextarea(minLines: 4, maxLines: 1));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(height(), 39);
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

  testWidgets('without lines to grow to it stays as high and scrolls, and with '
      'them it grows to them', (tester) async {
    double height() => tester.getSize(find.byType(RefractionTextarea)).height;
    final long = List.filled(9, 'A line').join('\n');
    await _pump(tester, const RefractionTextarea());
    await tester.enterText(find.byType(TextField), long);
    await tester.pumpAndSettle();
    expect(height(), 60);

    await _pump(tester, const RefractionTextarea(maxLines: 4));
    await tester.enterText(find.byType(TextField), 'One');
    await tester.pumpAndSettle();
    expect(height(), 60);
    await tester.enterText(find.byType(TextField), long);
    await tester.pumpAndSettle();
    expect(height(), 4 * 21 + 18);
  });

  testWidgets('its corner drags it higher and lower on a computer', (
    tester,
  ) async {
    double height() => tester.getSize(find.byType(RefractionTextarea)).height;
    Offset corner() =>
        tester.getBottomRight(find.byType(RefractionTextarea)) -
        const Offset(6, 6);
    await _pump(tester, const RefractionTextarea());
    await tester.dragFrom(
      corner(),
      const Offset(0, 100),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(height(), 160);
    // No lower than its size.
    await tester.dragFrom(
      corner(),
      const Offset(0, -300),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(height(), 60);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('a finger has no corner to drag', (tester) async {
    await _pump(tester, const RefractionTextarea());
    final corner =
        tester.getBottomRight(find.byType(RefractionTextarea)) -
        const Offset(6, 6);
    await tester.dragFrom(corner, const Offset(0, 100));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(RefractionTextarea)).height, 60);
  });

  testWidgets('its caret is the color of its text, its placeholder wraps and '
      'is its hint, and it can take the focus at once', (tester) async {
    final semantics = tester.ensureSemantics();
    const long =
        'A placeholder that is much too long for one line of this '
        'field, so it wraps';
    await _pump(
      tester,
      const RefractionTextarea(placeholder: long, autofocus: true),
    );
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.cursorColor, _light.colors.foreground);
    expect(tester.getSize(find.text(long)).height, greaterThan(30));
    expect(_ring(tester), isNotNull);
    expect(
      tester.getSemantics(find.byType(TextField)),
      isSemantics(hint: long),
    );
    await tester.enterText(find.byType(TextField), 'Ada');
    await tester.pump();
    expect(tester.getSemantics(find.byType(TextField)), isSemantics(hint: ''));
    semantics.dispose();
  });
}
