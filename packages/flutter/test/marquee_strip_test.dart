import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets(
    'RefractionMarqueeStrip renders in static mode with label and items',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionMarqueeStrip(
            label: 'BRAND_LABEL',
            items: ['BRAND_A', 'BRAND_B'],
          ),
        ),
      );

      expect(find.text('BRAND_LABEL'), findsOneWidget);
      expect(find.text('BRAND_A'), findsOneWidget);
      expect(find.text('BRAND_B'), findsOneWidget);
      expect(find.byType(ListView), findsNothing);
    },
  );

  testWidgets('RefractionMarqueeStrip renders in scroll mode', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionMarqueeStrip(
          scroll: true,
          items: ['BRAND_A', 'BRAND_B'],
        ),
      ),
    );

    expect(find.byType(ListView), findsOneWidget);
  });

  group('a moving strip', () {
    const strip = RefractionMarqueeStrip(
      scroll: true,
      items: ['BRAND_A', 'BRAND_B'],
    );
    ScrollPosition position(WidgetTester tester) =>
        tester.state<ScrollableState>(find.byType(Scrollable)).position;

    testWidgets('moves on, and starts over without a jump', (tester) async {
      await tester.pumpWidget(buildTestApp(strip));
      await tester.pump(const Duration(seconds: 1));
      expect(position(tester).pixels, moreOrLessEquals(30, epsilon: 1));

      final group =
          (position(tester).maxScrollExtent +
              position(tester).viewportDimension) /
          2;
      expect(group, greaterThanOrEqualTo(800));
      final before = tester.getTopLeft(find.text('BRAND_A').first).dx;
      // One whole round later everything is where it was.
      await tester.pump(Duration(microseconds: (group / 30 * 1e6).round()));
      expect(position(tester).pixels, moreOrLessEquals(30, epsilon: 1));
      await tester.pump();
      expect(
        tester.getTopLeft(find.text('BRAND_A').first).dx,
        moreOrLessEquals(before, epsilon: 1),
      );
    });

    testWidgets('stops under the pointer', (tester) async {
      await tester.pumpWidget(buildTestApp(strip));
      await tester.pump(const Duration(seconds: 1));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(400, 500));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(ListView)));
      await tester.pump();
      final held = position(tester).pixels;
      await tester.pump(const Duration(seconds: 2));
      expect(position(tester).pixels, held);

      await mouse.moveTo(const Offset(400, 500));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(position(tester).pixels, greaterThan(held));
    });

    testWidgets('is read once, and as high as its text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(buildTestApp(strip));
      expect(find.bySemanticsLabel('BRAND_A, BRAND_B'), findsOneWidget);
      expect(find.bySemanticsLabel('BRAND_A'), findsNothing);
      final height = tester.getSize(find.byType(RefractionMarqueeStrip)).height;

      await tester.pumpWidget(
        buildTestApp(
          const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(3)),
            child: strip,
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(RefractionMarqueeStrip)).height,
        greaterThan(height * 1.5),
      );
      handle.dispose();
    });

    testWidgets('stands still for someone who asked for less motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: strip,
          ),
        ),
      );
      expect(find.byType(ListView), findsNothing);
      expect(find.text('BRAND_A'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  testWidgets('its own style wins over the theme, and that over the tokens', (
    tester,
  ) async {
    Widget app({RefractionMarqueeStripStyle? own, bool themed = true}) =>
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light().copyWith(
              componentStyles: themed
                  ? const [
                      RefractionMarqueeStripStyle(
                        background: Color(0xFF123456),
                        itemStyle: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ]
                  : const [],
            ),
            child: RefractionMarqueeStrip(items: const ['One'], style: own),
          ),
        );
    Color band() =>
        (tester
                    .widget<Container>(
                      find.descendant(
                        of: find.byType(RefractionMarqueeStrip),
                        matching: find.byType(Container),
                      ),
                    )
                    .decoration!
                as BoxDecoration)
            .color!;
    TextStyle item() => tester.widget<Text>(find.text('One')).style!;
    final theme = RefractionThemeData.light();

    await tester.pumpWidget(app(themed: false));
    expect(band(), theme.colors.muted.withValues(alpha: 0.4));
    expect(item().fontSize, theme.resolvedTypography.body.fontSize);

    await tester.pumpWidget(app());
    expect(band(), const Color(0xFF123456));
    expect(item().fontSize, 20);

    await tester.pumpWidget(
      app(
        own: const RefractionMarqueeStripStyle(
          itemStyle: TextStyle(fontSize: 24),
        ),
      ),
    );
    expect(band(), const Color(0xFF123456));
    expect(item().fontSize, 24);
    expect(item().fontWeight, FontWeight.w300);
  });

  expectReadableInEveryTheme(
    'a marquee strip',
    () => const Column(
      children: [
        RefractionMarqueeStrip(
          label: 'Trusted by',
          items: ['Acme', 'Globex', 'Initech'],
        ),
        RefractionMarqueeStrip(items: ['Acme', 'Globex', 'Initech']),
        RefractionMarqueeStrip(scroll: true, items: ['Fast', 'Calm']),
        SizedBox(
          width: 160,
          child: RefractionMarqueeStrip(
            label: 'Trusted by many a brand',
            items: ['A name that is longer than the strip', 'Globex'],
          ),
        ),
      ],
    ),
  );
}
