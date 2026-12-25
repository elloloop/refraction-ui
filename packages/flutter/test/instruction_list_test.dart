import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  expectReadableInEveryTheme(
    'a list of instructions',
    () => const RefractionInstructionList(
      title: 'On your computer',
      steps: ['Open **Settings**.', 'Turn the app on.'],
    ),
  );

  testWidgets('all steps begin at one line, also past the ninth', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        RefractionInstructionList(
          steps: [for (var i = 1; i <= 10; i++) 'Step $i'],
        ),
        width: 400,
      ),
    );
    final starts = {
      for (var i = 1; i <= 10; i++)
        tester.getTopLeft(find.text('Step $i', findRichText: true)).dx,
    };
    expect(starts, hasLength(1));
    expect(
      tester.getRect(find.text('10.')).right,
      tester.getRect(find.text('1.')).right,
    );
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionInstructionListStyle(
          background: brand,
          markerColor: brand,
          padding: EdgeInsets.all(30),
        ),
      ],
    );
    Future<(Color?, Color?, EdgeInsetsGeometry?)> show(
      RefractionThemeData theme, [
      RefractionInstructionListStyle? style,
    ]) async {
      await tester.pumpWidget(
        themed(
          RefractionInstructionList(steps: const ['Look.'], style: style),
          theme: theme,
          width: 400,
        ),
      );
      final box = tester.widget<Container>(find.byType(Container));
      return (
        (box.decoration! as BoxDecoration).color,
        tester.widget<Text>(find.text('1.')).style?.color,
        box.padding,
      );
    }

    expect(await show(data), (brand, brand, const EdgeInsets.all(30)));
    expect(
      await show(data, const RefractionInstructionListStyle(background: own)),
      (own, brand, const EdgeInsets.all(30)),
    );
    final plain = RefractionThemeData.light();
    expect(await show(plain), (
      plain.colors.muted,
      plain.colors.mutedForeground,
      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ));
  });
}
