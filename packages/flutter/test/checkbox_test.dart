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
  testWidgets('the pointer on the label of its field changes its look', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        RefractionField(
          label: 'Weekly summary',
          layout: RefractionFieldLayout.inline,
          child: RefractionCheckbox(value: false, onChanged: (_) {}),
        ),
      ),
    );
    BoxDecoration shown() =>
        tester
                .widget<AnimatedContainer>(
                  find.descendant(
                    of: find.byType(RefractionCheckbox),
                    matching: find.byType(AnimatedContainer),
                  ),
                )
                .decoration!
            as BoxDecoration;
    final rest = shown();
    await hover(tester, find.text('Weekly summary'));
    await tester.pumpAndSettle();
    expect(shown(), isNot(rest));
  });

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

  testWidgets('comes in three sizes, which a style corrects', (tester) async {
    Future<Size> sizeOf(
      RefractionCheckboxSize size, {
      RefractionCheckboxStyle? style,
      RefractionCheckboxStyle? brand,
    }) async {
      await tester.pumpWidget(
        themed(
          RefractionCheckbox(
            value: true,
            size: size,
            style: style,
            onChanged: (_) {},
          ),
          theme: RefractionThemeData.light().copyWith(
            componentStyles: [?brand],
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(RefractionCheckbox));
    }

    expect(await sizeOf(RefractionCheckboxSize.sm), const Size(14, 14));
    expect(
      await sizeOf(RefractionCheckboxSize.defaultSize),
      const Size(16, 16),
    );
    expect(await sizeOf(RefractionCheckboxSize.lg), const Size(20, 20));

    const brand = RefractionCheckboxStyle(
      size: 18,
      sizes: {RefractionCheckboxSize.sm: RefractionCheckboxStyle(size: 12)},
    );
    expect(
      await sizeOf(RefractionCheckboxSize.sm, brand: brand),
      const Size(12, 12),
    );
    expect(
      await sizeOf(RefractionCheckboxSize.lg, brand: brand),
      const Size(18, 18),
    );
    // What the box itself is given beats every correction of the theme.
    expect(
      await sizeOf(
        RefractionCheckboxSize.sm,
        style: const RefractionCheckboxStyle(size: 30),
        brand: brand,
      ),
      const Size(30, 30),
    );
  });

  testWidgets('a style sets the time a change takes and how dim it gets', (
    tester,
  ) async {
    const style = RefractionCheckboxStyle(
      duration: Duration(milliseconds: 10),
      disabledOpacity: 0.3,
    );
    await tester.pumpWidget(
      themed(
        const RefractionCheckbox(value: true, disabled: true, style: style),
      ),
    );
    expect(drawnBox(tester).duration, const Duration(milliseconds: 10));
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.3);
  });

  testWidgets('the focus ring is seen around a ticked box in every theme', (
    tester,
  ) async {
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        themed(RefractionCheckbox(value: true, onChanged: (_) {}), theme: data),
      );
      await press(tester, LogicalKeyboardKey.tab);
      final line = ring(drawnBox(tester))!;
      // In many themes it has the color of the ticked box. The page between
      // the two tells them apart.
      expect(line.strokeInset, lessThanOrEqualTo(-2), reason: name);
      expect(line.width, greaterThanOrEqualTo(2), reason: name);
    }
  });

  testWidgets('a Space held down turns it once', (tester) async {
    var turns = 0;
    await tester.pumpWidget(
      themed(RefractionCheckbox(value: false, onChanged: (_) => turns++)),
    );
    await press(tester, LogicalKeyboardKey.tab);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(turns, 1);
  });
}
