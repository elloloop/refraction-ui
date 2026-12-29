import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/theme/hsl_color.dart';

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
          for (final size in RefractionBadgeSize.values)
            RefractionBadge(
              variant: variant,
              size: size,
              child: Text(variant.name),
            ),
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
      RefractionBadgeVariant.positive,
      RefractionBadgeVariant.caution,
      RefractionBadgeVariant.done,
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

  testWidgets('has the measures of its size', (tester) async {
    Future<Rect> pump(RefractionBadgeSize size) async {
      await tester.pumpWidget(
        themed(RefractionBadge(size: size, child: const Text('New'))),
      );
      return tester.getRect(find.byType(RefractionBadge));
    }

    double beside(Rect badge) =>
        tester.getRect(find.text('New')).left - badge.left;
    double? fontSize() =>
        DefaultTextStyle.of(tester.element(find.text('New'))).style.fontSize;

    final md = await pump(RefractionBadgeSize.md);
    expect(md.height, 22);
    expect(beside(md), 10);
    expect(fontSize(), 12);

    final sm = await pump(RefractionBadgeSize.sm);
    expect(sm.height, 18);
    expect(beside(sm), 8);
    expect(fontSize(), moreOrLessEquals(11));
  });

  testWidgets('the outline is that of a field', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionBadge(
          variant: RefractionBadgeVariant.outline,
          child: Text('New'),
        ),
      ),
    );
    expect(
      box(tester).border,
      Border.all(color: RefractionThemeData.minimalLight().colors.input),
    );
  });

  testWidgets('puts its icon a step before the words, in their colour', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionBadge(icon: Icon(Icons.add), child: Text('Added')),
      ),
    );
    expect(tester.getSize(find.byType(Icon)), const Size(12, 12));
    expect(
      tester.getTopLeft(find.text('Added')).dx -
          tester.getTopRight(find.byType(Icon)).dx,
      4,
    );
    expect(
      IconTheme.of(tester.element(find.byType(Icon))).color,
      RefractionThemeData.minimalLight().colors.primaryForeground,
    );
  });

  testWidgets('a status is said when it changes, another badge is not', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final (badge, said) in const [
      (
        RefractionBadge(
          variant: RefractionBadgeVariant.success,
          child: Text('Passed'),
        ),
        true,
      ),
      (RefractionBadge(child: Text('Passed')), false),
      (
        RefractionBadge(
          variant: RefractionBadgeVariant.success,
          announced: false,
          child: Text('Passed'),
        ),
        false,
      ),
    ]) {
      await tester.pumpWidget(themed(badge));
      expect(
        tester.getSemantics(find.text('Passed')),
        isSemantics(label: 'Passed', isLiveRegion: said),
      );
    }
    handle.dispose();
  });

  testWidgets(
    'one that does something is a button, one with an address a link',
    (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themed(
          RefractionBadge(
            onPressed: () {},
            link: false,
            child: const Text('Retry'),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Retry')),
        isSemantics(isButton: true, isLink: false, hasTapAction: true),
      );
      await tester.pumpWidget(
        themed(
          RefractionBadge(
            onPressed: () {},
            href: 'https://example.com/notes',
            child: const Text('Notes'),
          ),
        ),
      );
      final link = tester.getSemantics(find.text('Notes'));
      expect(link, isSemantics(isLink: true));
      expect(
        link.getSemanticsData().linkUrl,
        Uri.parse('https://example.com/notes'),
      );
      handle.dispose();
    },
  );

  group('with onPressed', () {
    testWidgets('is a link, for a finger, a mouse and the keyboard', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var presses = 0;
      await tester.pumpWidget(
        themed(
          RefractionBadge(
            onPressed: () => presses++,
            child: const Text('Release notes'),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Release notes')),
        isSemantics(
          label: 'Release notes',
          isLink: true,
          isFocusable: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      await tester.tap(find.byType(RefractionBadge));
      expect(presses, 1);

      final ring = RefractionThemeData.minimalLight().colors.ring;
      BoxBorder? around() =>
          (tester
                      .widgetList<DecoratedBox>(
                        find.descendant(
                          of: find.byType(RefractionBadge),
                          matching: find.byType(DecoratedBox),
                        ),
                      )
                      .first
                      .decoration
                  as BoxDecoration)
              .border;
      expect(around(), isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect((around()! as Border).top.color, ring);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(presses, 2);
      handle.dispose();
    });

    testWidgets('answers the pointer; a plain label does not', (tester) async {
      final colors = RefractionThemeData.minimalLight().colors;
      Future<Color?> over(
        VoidCallback? onPressed, {
        RefractionBadgeVariant variant = RefractionBadgeVariant.primary,
        RefractionBadgeStyle? style,
      }) async {
        await tester.pumpWidget(
          themed(
            RefractionBadge(
              key: UniqueKey(),
              variant: variant,
              onPressed: onPressed,
              style: style,
              child: const Text('New'),
            ),
          ),
        );
        final pointer = await hover(tester, find.byType(RefractionBadge));
        await tester.pumpAndSettle();
        final color = box(tester).color;
        await pointer.removePointer();
        return color;
      }

      expect(await over(null), colors.primary);
      expect(await over(() {}), colors.primary.withValues(alpha: .9));
      expect(
        await over(() {}, variant: RefractionBadgeVariant.outline),
        colors.accent,
      );
      const own = Color(0xFF112233);
      expect(
        await over(
          () {},
          style: const RefractionBadgeStyle(hoverBackground: own),
        ),
        own,
      );
    });
  });

  testWidgets('every status has the colours of the theme', (tester) async {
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
      (
        RefractionBadgeVariant.tertiary,
        colors.tertiary,
        colors.tertiaryForeground,
      ),
      (
        RefractionBadgeVariant.positive,
        colors.positive,
        colors.positiveForeground,
      ),
      (
        RefractionBadgeVariant.caution,
        colors.caution,
        colors.cautionForeground,
      ),
      (
        RefractionBadgeVariant.done,
        colors.done,
        ColorMath.onColor(colors.done),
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
          sizes: {
            RefractionBadgeSize.sm: RefractionBadgeStyle(
              textStyle: TextStyle(fontSize: 9),
            ),
          },
          shadow: [BoxShadow(color: brand)],
        ),
      ],
    );
    await tester.pumpWidget(
      themed(const RefractionBadge(child: Text('New')), theme: theme),
    );
    expect(box(tester).color, brand);
    expect(box(tester).borderRadius, BorderRadius.zero);
    expect(box(tester).boxShadow, const [BoxShadow(color: brand)]);
    double? fontSize() =>
        DefaultTextStyle.of(tester.element(find.text('New'))).style.fontSize;
    expect(fontSize(), 15);

    await tester.pumpWidget(
      themed(
        const RefractionBadge(size: RefractionBadgeSize.sm, child: Text('New')),
        theme: theme,
      ),
    );
    expect(fontSize(), 9);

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

  testWidgets('long words wrap in a narrow space at twice the text size', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        themed(
          const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: RefractionBadge(
              icon: SizedBox.square(dimension: 12),
              child: Text('Waiting for the last of the reviewers to answer'),
            ),
          ),
          width: 160,
          direction: direction,
        ),
      );
      expect(tester.takeException(), isNull, reason: direction.name);
      expect(
        tester.getSize(find.byType(RefractionBadge)).width,
        lessThanOrEqualTo(160),
      );
    }
  });
}
