import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  BoxDecoration box(WidgetTester tester) =>
      tester
              .widget<Container>(
                find.descendant(
                  of: find.byType(RefractionBadge),
                  matching: find.byType(Container),
                ),
              )
              .decoration!
          as BoxDecoration;

  expectReadableInEveryTheme(
    'every badge variant',
    () => Wrap(
      spacing: 8,
      children: [
        for (final variant in RefractionBadgeVariant.values)
          RefractionBadge(variant: variant, child: Text(variant.name)),
      ],
    ),
  );

  testWidgets('every variant is the same height', (tester) async {
    await tester.pumpWidget(
      themed(
        Row(
          children: [
            for (final variant in RefractionBadgeVariant.values)
              RefractionBadge(variant: variant, child: const Text('New')),
          ],
        ),
      ),
    );
    final heights = {
      for (final badge in find.byType(RefractionBadge).evaluate())
        badge.size!.height,
    };
    expect(heights, hasLength(1));
  });

  testWidgets('a status is told by its weight as well as its colour', (
    tester,
  ) async {
    Future<int> weight(RefractionBadgeVariant variant) async {
      await tester.pumpWidget(
        themed(RefractionBadge(variant: variant, child: const Text('New'))),
      );
      final style = DefaultTextStyle.of(tester.element(find.text('New'))).style;
      return style.fontWeight!.value;
    }

    const statuses = {
      RefractionBadgeVariant.destructive,
      RefractionBadgeVariant.success,
      RefractionBadgeVariant.warning,
    };
    final status = await weight(RefractionBadgeVariant.destructive);
    for (final variant in RefractionBadgeVariant.values) {
      expect(
        await weight(variant),
        statuses.contains(variant) ? status : lessThan(status),
        reason: variant.name,
      );
    }
  });

  testWidgets('success and warning have the colours of the theme', (
    tester,
  ) async {
    final colors = RefractionThemeData.light().colors;
    for (final (variant, fill, text) in [
      (
        RefractionBadgeVariant.success,
        colors.success,
        colors.successForeground,
      ),
      (
        RefractionBadgeVariant.warning,
        colors.warning,
        colors.warningForeground,
      ),
    ]) {
      await tester.pumpWidget(
        themed(
          RefractionBadge(variant: variant, child: const Text('New')),
          theme: RefractionThemeData.light(),
        ),
      );
      expect(box(tester).color, fill);
      expect(
        DefaultTextStyle.of(tester.element(find.text('New'))).style.color,
        text,
      );
    }
  });

  testWidgets('an icon has the colour of the text', (tester) async {
    await tester.pumpWidget(
      themed(const RefractionBadge(child: Icon(Icons.check))),
    );
    expect(
      IconTheme.of(tester.element(find.byType(Icon))).color,
      RefractionThemeData.minimalLight().colors.primaryForeground,
    );
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final theme = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionBadgeStyle(
          background: brand,
          borderRadius: BorderRadius.zero,
          textStyle: TextStyle(fontSize: 15),
          variants: {
            RefractionBadgeVariant.outline: RefractionBadgeStyle(
              borderColor: brand,
              background: Colors.transparent,
            ),
          },
        ),
      ],
    );
    await tester.pumpWidget(
      themed(const RefractionBadge(child: Text('New')), theme: theme),
    );
    expect(box(tester).color, brand);
    expect(box(tester).borderRadius, BorderRadius.zero);
    expect(
      DefaultTextStyle.of(tester.element(find.text('New'))).style.fontSize,
      15,
    );

    await tester.pumpWidget(
      themed(
        const RefractionBadge(
          style: RefractionBadgeStyle(background: own),
          child: Text('New'),
        ),
        theme: theme,
      ),
    );
    expect(box(tester).color, own);
    expect(box(tester).borderRadius, BorderRadius.zero);

    await tester.pumpWidget(
      themed(
        const RefractionBadge(
          variant: RefractionBadgeVariant.outline,
          child: Text('New'),
        ),
        theme: theme,
      ),
    );
    expect(box(tester).color, Colors.transparent);
    expect(box(tester).border, Border.all(color: brand));
  });
}
