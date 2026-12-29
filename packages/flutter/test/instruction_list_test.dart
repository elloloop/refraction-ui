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

  testWidgets(
    'a step starts as far in as on the web, and numbers are not read',
    (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themed(
          const RefractionInstructionList(title: 'Here', steps: ['Look.']),
          width: 400,
        ),
      );
      final list = tester.getTopLeft(find.byType(RefractionInstructionList));
      final step = tester.getTopLeft(find.text('Look.', findRichText: true));
      // The room inside the surface, then the room of the number.
      expect(step.dx - list.dx, 16 + 20);
      expect(find.bySemanticsLabel(RegExp(r'1\.')), findsNothing);
      expect(find.bySemanticsLabel('Here'), findsWidgets);
      handle.dispose();
    },
  );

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

  testWidgets('right to left, the numbers are on the right, and long steps '
      'wrap at twice the text size', (tester) async {
    await tester.pumpWidget(
      themed(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: const RefractionInstructionList(
              steps: [
                'Open the settings of the app and look for the part that is '
                    'about notifications.',
              ],
            ),
          ),
        ),
        direction: TextDirection.rtl,
        width: 320,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.text('1.')).left,
      greaterThan(
        tester
            .getRect(find.textContaining('Open the', findRichText: true))
            .right,
      ),
    );
  });
}
