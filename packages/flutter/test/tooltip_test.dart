import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'opened.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  testWidgets('large text makes the words of a tooltip as large', (
    tester,
  ) async {
    Future<double> height(double scale) async {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: themed(
            const RefractionTooltip(message: Text('Hint'), child: Text('?')),
          ),
        ),
      );
      if (scale == 1) await hover(tester, find.text('?'));
      await tester.pumpAndSettle();
      return tester.getRect(find.text('Hint')).height;
    }

    final normal = await height(1);
    expect(await height(2), moreOrLessEquals(normal * 2, epsilon: 2));
  });

  expectReadableInEveryTheme(
    'a tooltip',
    () => Padding(
      padding: const EdgeInsets.all(80),
      child: RefractionTooltip(
        message: const Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [Icon(Icons.info_outline, size: 14), Text('Copy the link')],
        ),
        child: Opened(
          (context) => context
              .findAncestorStateOfType<TooltipState>()!
              .ensureTooltipVisible(),
        ),
      ),
    ),
  );

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const fromTheme = Color(0xFF445566);
    final plain = RefractionThemeData.minimalLight();
    final data = plain.copyWith(
      componentStyles: const [
        RefractionTooltipStyle(
          background: fromTheme,
          textStyle: TextStyle(fontSize: 17),
        ),
      ],
    );
    Future<(Color?, double?)> look(
      RefractionThemeData theme,
      RefractionTooltipStyle? style,
    ) async {
      await tester.pumpWidget(
        themed(
          RefractionTooltip(
            message: const Text('Hint'),
            style: style,
            child: const Text('?'),
          ),
          theme: theme,
        ),
      );
      final box = tester.widget<Tooltip>(find.byType(Tooltip));
      tester.state<TooltipState>(find.byType(Tooltip)).ensureTooltipVisible();
      await tester.pumpAndSettle();
      final text = DefaultTextStyle.of(tester.element(find.text('Hint'))).style;
      return ((box.decoration! as BoxDecoration).color, text.fontSize);
    }

    expect(await look(plain, null), (plain.colors.popover, 12));
    expect(await look(data, null), (fromTheme, 17));
    expect(await look(data, const RefractionTooltipStyle(background: own)), (
      own,
      17,
    ));
  });

  testWidgets('a screen reader hears it with what it explains', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(const RefractionTooltip(message: Text('Hint'), child: Text('?'))),
    );
    expect(
      tester.getSemantics(find.text('?')),
      isSemantics(label: '?', tooltip: 'Hint'),
    );
    handle.dispose();
  });

  testWidgets('long words go on in the next line', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionTooltip(message: Text('word ' * 60), child: const Text('?')),
      ),
    );
    await hover(tester, find.text('?'));
    expect(
      tester.getSize(find.textContaining('word')).width,
      lessThanOrEqualTo(320),
    );
  });
}
