import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/theme/hsl_color.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget buildApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: child),
      ),
    );
  }

  double opacityOf(WidgetTester tester) {
    return tester
        .widget<FadeTransition>(
          find.descendant(
            of: find.byType(RefractionSkeleton),
            matching: find.byType(FadeTransition),
          ),
        )
        .opacity
        .value;
  }

  group('RefractionSkeleton', () {
    testWidgets('honors explicit width and height', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionSkeleton(width: 120, height: 20, animate: false),
        ),
      );

      expect(
        tester.getSize(find.byType(RefractionSkeleton)),
        const Size(120, 20),
      );
    });

    testWidgets(
      'has a wash that shows on every surface, or the colour it is given',
      (tester) async {
        Color? color() =>
            (tester
                        .widget<Container>(
                          find.descendant(
                            of: find.byType(RefractionSkeleton),
                            matching: find.byType(Container),
                          ),
                        )
                        .decoration!
                    as BoxDecoration)
                .color;
        await tester.pumpWidget(
          buildApp(const RefractionSkeleton(animate: false)),
        );
        final colors = RefractionThemeData.light().colors;
        expect(color(), colors.mutedForeground.withValues(alpha: 0.14));
        await tester.pumpWidget(
          buildApp(
            const RefractionSkeleton(animate: false, color: Colors.teal),
          ),
        );
        expect(color(), Colors.teal);
      },
    );

    testWidgets('circular shape mirrors width into height', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionSkeleton(
            shape: SkeletonShape.circular,
            width: 40,
            animate: false,
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(RefractionSkeleton)),
        const Size(40, 40),
      );
    });

    testWidgets('a block has the corners of the theme, or none', (
      WidgetTester tester,
    ) async {
      BorderRadiusGeometry? corners() =>
          (tester.widget<Container>(find.byType(Container).last).decoration!
                  as BoxDecoration)
              .borderRadius;
      final theme = RefractionThemeData.light();
      for (final (shape, radius) in [
        (null, BorderRadius.circular(theme.radiusMd / 2)),
        (SkeletonShape.rounded, BorderRadius.circular(theme.radiusSm)),
        (SkeletonShape.rectangular, null),
      ]) {
        await tester.pumpWidget(
          buildApp(
            shape == null
                ? const RefractionSkeleton(height: 40, animate: false)
                : RefractionSkeleton(shape: shape, height: 40, animate: false),
          ),
        );
        expect(corners(), radius, reason: '$shape');
      }
    });

    testWidgets('fades to half and back', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionSkeleton(width: 100, height: 100)),
      );
      expect(opacityOf(tester), 1);
      await tester.pump(const Duration(seconds: 1));
      expect(opacityOf(tester), closeTo(0.5, 0.01));
      await tester.pump(const Duration(seconds: 1));
      expect(opacityOf(tester), closeTo(1, 0.01));
    });

    testWidgets('text shape defaults to a 16px line', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionSkeleton(
            shape: SkeletonShape.text,
            width: 200,
            animate: false,
          ),
        ),
      );

      expect(tester.getSize(find.byType(RefractionSkeleton)).height, 16.0);
    });

    testWidgets('pulses opacity while animating and stays solid when not', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(const RefractionSkeleton(width: 100, height: 100)),
      );
      final initial = opacityOf(tester);
      await tester.pump(const Duration(milliseconds: 500));
      expect(opacityOf(tester), isNot(initial));

      await tester.pumpWidget(
        buildApp(const RefractionSkeleton(width: 100, animate: false)),
      );
      expect(opacityOf(tester), 1.0);
      await tester.pump(const Duration(milliseconds: 500));
      expect(opacityOf(tester), 1.0);
    });

    testWidgets('RefractionSkeletonText renders one skeleton per line', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const SizedBox(
            width: 300,
            child: RefractionSkeletonText(lines: 4, animate: false),
          ),
        ),
      );

      expect(find.byType(RefractionSkeleton), findsNWidgets(4));
    });
  });

  testWidgets('holds still under reduced motion', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: RefractionTheme(
          data: RefractionThemeData.light(),
          child: const RefractionSkeleton(width: 100, height: 100),
        ),
      ),
    );
    expect(tester.hasRunningAnimations, isFalse);
    expect(opacityOf(tester), 1);
  });

  testWidgets('leaves no room after the last line', (tester) async {
    await tester.pumpWidget(
      themed(const RefractionSkeletonText(animate: false), width: 300),
    );
    // Three lines of 16 and two gaps of 8.
    expect(tester.getSize(find.byType(RefractionSkeletonText)).height, 64);
  });

  testWidgets('can be told from the page and a card in every theme', (
    tester,
  ) async {
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      final wash = data.colors.mutedForeground.withValues(alpha: 0.14);
      for (final surface in [data.colors.background, data.colors.card]) {
        final drawn = Color.alphaBlend(wash, surface);
        expect(
          ColorMath.contrast(drawn, surface),
          greaterThan(1.1),
          reason: name,
        );
      }
    }
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final theme = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionSkeletonStyle(
          color: brand,
          borderRadius: BorderRadius.zero,
          textHeight: 10,
          textGap: 4,
        ),
      ],
    );
    BoxDecoration box() =>
        tester.widget<Container>(find.byType(Container).last).decoration!
            as BoxDecoration;

    await tester.pumpWidget(
      themed(
        const RefractionSkeleton(shape: SkeletonShape.rounded, animate: false),
        theme: theme,
      ),
    );
    expect(box().color, brand);
    expect(box().borderRadius, BorderRadius.zero);

    await tester.pumpWidget(
      themed(
        const RefractionSkeleton(
          shape: SkeletonShape.rounded,
          animate: false,
          style: RefractionSkeletonStyle(color: own),
        ),
        theme: theme,
      ),
    );
    expect(box().color, own);
    expect(box().borderRadius, BorderRadius.zero);

    await tester.pumpWidget(
      themed(const RefractionSkeletonText(animate: false), theme: theme),
    );
    expect(tester.getSize(find.byType(RefractionSkeletonText)).height, 38);
  });

  test('lineGap is the old name of textGap', () {
    // ignore: deprecated_member_use_from_same_package
    const old = RefractionSkeletonStyle(lineGap: 4);
    expect(old.textGap, 4);
    expect(const RefractionSkeletonStyle().merge(old).textGap, 4);
  });

  testWidgets('without a shape it is a line of text, as on the web', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(const RefractionSkeleton(animate: false), width: 320),
    );
    expect(
      tester.getSize(find.byType(RefractionSkeleton)),
      const Size(320, 16),
    );
  });

  testWidgets('a circle of no size is as high as it is wide', (tester) async {
    const circle = RefractionSkeleton(
      shape: SkeletonShape.circular,
      animate: false,
    );
    await tester.pumpWidget(themed(circle, width: 120));
    expect(
      tester.getSize(find.byType(RefractionSkeleton)),
      const Size(120, 120),
    );

    await tester.pumpWidget(themed(const Row(children: [circle])));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(RefractionSkeleton)), Size.zero);
  });
}
