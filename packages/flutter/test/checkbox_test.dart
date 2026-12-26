import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/theme/hsl_color.dart';

import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  expectReadableInEveryTheme(
    'a checkbox beside its label',
    () => Column(
      children: [
        for (final value in [false, true])
          RefractionField(
            label: 'Send me a copy',
            hint: 'It goes to your own address.',
            layout: RefractionFieldLayout.inline,
            child: RefractionCheckbox(value: value, onChanged: (_) {}),
          ),
      ],
    ),
  );

  testWidgets('an empty box is seen on the page in every theme', (
    tester,
  ) async {
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      await tester.pumpWidget(
        themed(
          RefractionCheckbox(value: false, onChanged: (_) {}),
          theme: data,
        ),
      );
      final page = data.colors.background;
      final line = Color.alphaBlend(outline(drawnBox(tester)).color, page);
      expect(
        ColorMath.contrast(line, page),
        greaterThanOrEqualTo(3),
        reason: name,
      );
      expect(outline(drawnBox(tester)).width, greaterThan(0), reason: name);
    }
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionCheckboxStyle(
          checkedBackground: brand,
          borderRadius: BorderRadius.zero,
          size: 24,
        ),
      ],
    );
    Future<void> pump({RefractionCheckboxStyle? style}) => tester.pumpWidget(
      themed(
        RefractionCheckbox(value: true, onChanged: (_) {}, style: style),
        theme: data,
      ),
    );

    await pump();
    expect(look(drawnBox(tester)).color, brand);
    expect(outline(drawnBox(tester)).color, brand);
    expect(look(drawnBox(tester)).borderRadius, BorderRadius.zero);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(RefractionCheckbox)), const Size(24, 24));

    await pump(style: const RefractionCheckboxStyle(checkedBackground: own));
    expect(look(drawnBox(tester)).color, own);
    expect(look(drawnBox(tester)).borderRadius, BorderRadius.zero);

    await tester.pumpWidget(
      themed(RefractionCheckbox(value: true, onChanged: (_) {})),
    );
    expect(
      look(drawnBox(tester)).color,
      RefractionThemeData.minimalLight().colors.primary,
    );
  });

  testWidgets('its focus ring stands off the box and moves nothing', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(RefractionCheckbox(value: false, onChanged: (_) {})),
    );
    final before = tester.getRect(find.byType(RefractionCheckbox));
    expect(ring(drawnBox(tester)), isNull);

    await press(tester, LogicalKeyboardKey.tab);
    final data = RefractionThemeData.minimalLight();
    final line = ring(drawnBox(tester))!;
    expect(line.color, data.colors.ring);
    expect(line.width, data.focusRingWidth);
    // From 2 to 4 pixels outside the box.
    expect(line.strokeInset, -2);
    expect(line.strokeOutset, 4);
    // The empty box stays empty: the ring does not fill it.
    expect(look(drawnBox(tester)).color, data.colors.background);
    expect(tester.getRect(find.byType(RefractionCheckbox)), before);
  });

  testWidgets('one that is only read does not answer', (tester) async {
    await tester.pumpWidget(themed(const RefractionCheckbox(value: true)));
    final before = look(drawnBox(tester));
    await hover(tester, find.byType(RefractionCheckbox));
    expect(look(drawnBox(tester)), before);
    await press(tester, LogicalKeyboardKey.tab);
    expect(ring(drawnBox(tester)), isNull);
  });

  testWidgets('a person who asked for less motion sees none', (tester) async {
    Widget box({required bool still}) => themed(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: RefractionCheckbox(value: true, onChanged: (_) {}),
        ),
      ),
    );
    await tester.pumpWidget(box(still: false));
    expect(
      drawnBox(tester).duration,
      RefractionThemeData.minimalLight().motionDuration,
    );
    await tester.pumpWidget(box(still: true));
    expect(drawnBox(tester).duration, Duration.zero);
  });
  testWidgets('one for several says that some are checked', (tester) async {
    final handle = tester.ensureSemantics();
    final colors = RefractionThemeData.minimalLight().colors;
    final asked = <bool?>[];
    for (final value in [false, true]) {
      await tester.pumpWidget(
        themed(
          RefractionCheckbox(
            value: value,
            indeterminate: true,
            onChanged: asked.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Filled like a checked one: it is no empty box.
      expect(look(drawnBox(tester)).color, colors.primary);
      expect(
        tester.getSemantics(find.byType(AnimatedContainer)),
        isSemantics(
          hasCheckedState: true,
          isCheckStateMixed: true,
          isChecked: false,
        ),
      );
      await tester.tap(find.byType(RefractionCheckbox));
    }
    // A press checks them all.
    expect(asked, [true, true]);

    await tester.pumpWidget(
      themed(RefractionCheckbox(value: false, onChanged: asked.add)),
    );
    await tester.pumpAndSettle();
    expect(look(drawnBox(tester)).color, colors.background);
    expect(
      tester.getSemantics(find.byType(AnimatedContainer)),
      isSemantics(
        hasCheckedState: true,
        isCheckStateMixed: false,
        isChecked: false,
      ),
    );
    handle.dispose();
  });

  testWidgets('a wrong choice has the outline and the words of an error', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    const own = Color(0xFF123456);
    final colors = RefractionThemeData.minimalLight().colors;
    Widget terms({
      bool invalid = false,
      String? error,
      RefractionCheckboxStyle? style,
    }) => themed(
      RefractionField(
        label: 'I agree to the terms',
        error: error,
        layout: RefractionFieldLayout.inline,
        child: RefractionCheckbox(
          value: false,
          invalid: invalid,
          onChanged: (_) {},
          style: style,
        ),
      ),
    );
    SemanticsValidationResult said() => tester
        .getSemantics(find.byType(AnimatedContainer))
        .getSemanticsData()
        .validationResult;

    await tester.pumpWidget(terms());
    expect(said(), SemanticsValidationResult.none);
    for (final wrong in [
      terms(invalid: true),
      terms(error: 'Agree to the terms to go on.'),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(wrong);
      expect(outline(drawnBox(tester)).color, colors.destructiveText);
      expect(said(), SemanticsValidationResult.invalid);
    }
    await tester.pumpWidget(
      terms(
        invalid: true,
        style: const RefractionCheckboxStyle(invalidColor: own),
      ),
    );
    expect(outline(drawnBox(tester)).color, own);
    handle.dispose();
  });
}
