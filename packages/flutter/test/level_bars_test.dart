import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  final theme = RefractionThemeData.minimalLight();

  Widget app(Widget child, {bool reduceMotion = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: RefractionTheme(
        data: theme,
        child: Center(child: child),
      ),
    ),
  );

  final bars = find.byType(AnimatedContainer);

  /// The height each bar is drawn at, or is on its way to.
  List<double> heights(WidgetTester tester) => tester
      .widgetList<AnimatedContainer>(bars)
      .map((bar) => bar.constraints!.maxHeight)
      .toList();

  group('RefractionLevelBars', () {
    testWidgets('draws one bar for each level, clamped', (tester) async {
      await tester.pumpWidget(
        app(
          const RefractionLevelBars(
            levels: [0, 0.5, 1, 3, -1, double.nan],
            height: 20,
          ),
        ),
      );
      expect(heights(tester), [0, 10, 20, 20, 0, 0]);
      // Six bars of 3 and five gaps of 2.
      expect(
        tester.getSize(find.byType(RefractionLevelBars)),
        const Size(28, 20),
      );
      expect(
        (tester.widget<AnimatedContainer>(bars.first).decoration!
                as BoxDecoration)
            .color,
        theme.colors.primary,
      );
    });

    testWidgets('gets lower towards both ends when tapered', (tester) async {
      await tester.pumpWidget(
        app(
          const RefractionLevelBars(
            levels: [1, 1, 1],
            taper: true,
            height: 100,
          ),
        ),
      );
      expect(heights(tester)[0], closeTo(35, 0.001));
      expect(heights(tester)[1], closeTo(100, 0.001));
      expect(heights(tester)[2], closeTo(35, 0.001));

      await tester.pumpWidget(
        app(const RefractionLevelBars(levels: [1], taper: true, height: 100)),
      );
      expect(heights(tester), [100]);
    });

    testWidgets('draws nothing for no levels', (tester) async {
      await tester.pumpWidget(app(const RefractionLevelBars(levels: [])));
      expect(bars, findsNothing);
    });

    testWidgets('says its loudest level as a percent when it has a name', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        app(const RefractionLevelBars(levels: [0.2, 0.42], label: 'Level')),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Level')),
        isSemantics(label: 'Level', value: '42%'),
      );

      await tester.pumpWidget(app(const RefractionLevelBars(levels: [0.2])));
      expect(find.bySemanticsLabel('Level'), findsNothing);
      semantics.dispose();
    });
  });

  group('RefractionLiveLevelBars', () {
    Widget live(
      double level, {
      int bars = 3,
      Duration interval = const Duration(milliseconds: 100),
      bool reduceMotion = false,
    }) => app(
      RefractionLiveLevelBars(
        level: level,
        bars: bars,
        interval: interval,
        height: 10,
        label: 'Microphone level',
      ),
      reduceMotion: reduceMotion,
    );

    testWidgets('reads the level into the end of its row', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(live(0.5));
      expect(heights(tester), [3, 3, 5]);

      await tester.pumpWidget(live(1));
      expect(heights(tester), [3, 3, 5]);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Microphone level')),
        isSemantics(value: '100%'),
      );

      await tester.pump(const Duration(milliseconds: 100));
      expect(heights(tester), [3, 5, 10]);
      await tester.pump(const Duration(milliseconds: 200));
      expect(heights(tester), [10, 10, 10]);
      semantics.dispose();
    });

    testWidgets('keeps the newest readings when its length changes', (
      tester,
    ) async {
      await tester.pumpWidget(live(0.5));
      await tester.pumpWidget(live(1));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.pumpWidget(live(1, bars: 2));
      expect(heights(tester), [5, 10]);
      await tester.pumpWidget(live(1, bars: 4));
      expect(heights(tester), [3, 3, 5, 10]);
    });

    testWidgets('follows a new interval, never faster than a frame', (
      tester,
    ) async {
      await tester.pumpWidget(live(0.5));
      await tester.pumpWidget(
        live(1, interval: const Duration(milliseconds: 1)),
      );
      await tester.pump(const Duration(milliseconds: 15));
      expect(heights(tester), [3, 3, 5]);
      await tester.pump(const Duration(milliseconds: 1));
      expect(heights(tester), [3, 5, 10]);
    });

    testWidgets('runs from left to right in every language', (tester) async {
      await tester.pumpWidget(
        app(
          const Directionality(
            textDirection: TextDirection.rtl,
            child: RefractionLiveLevelBars(level: 0.5, bars: 3, height: 10),
          ),
        ),
      );
      expect(
        tester.getCenter(bars.last).dx,
        greaterThan(tester.getCenter(bars.first).dx),
      );
    });

    testWidgets('a style sets the pace', (tester) async {
      await tester.pumpWidget(
        app(
          const RefractionLiveLevelBars(
            level: 0.5,
            style: RefractionLevelBarsStyle(duration: Duration(seconds: 1)),
          ),
        ),
      );
      expect(
        tester.widget<AnimatedContainer>(bars.first).duration,
        const Duration(seconds: 1),
      );
    });

    testWidgets('changes without easing under reduced motion', (tester) async {
      await tester.pumpWidget(live(0.5));
      expect(
        tester.widget<AnimatedContainer>(bars.first).duration,
        const Duration(milliseconds: 100),
      );
      await tester.pumpWidget(live(0.5, reduceMotion: true));
      expect(
        tester.widget<AnimatedContainer>(bars.first).duration,
        Duration.zero,
      );
    });
  });

  testWidgets('a parameter beats the style, then the theme, then the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final data = theme.copyWith(
      componentStyles: const [
        RefractionLevelBarsStyle(color: themed, height: 40, barWidth: 6),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: const Center(
            child: RefractionLevelBars(
              levels: [1, 1],
              barWidth: 8,
              style: RefractionLevelBarsStyle(color: own, barWidth: 7),
            ),
          ),
        ),
      ),
    );
    // Two bars of 8 and a gap of 2.
    expect(
      tester.getSize(find.byType(RefractionLevelBars)),
      const Size(18, 40),
    );
    expect(
      (tester.widget<AnimatedContainer>(bars.first).decoration!
              as BoxDecoration)
          .color,
      own,
    );
  });

  testWidgets('a size that cannot be drawn is as if it were left out', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const RefractionLevelBars(
          levels: [1],
          height: -1,
          barWidth: double.nan,
          gap: -2,
        ),
      ),
    );
    expect(tester.getSize(find.byType(RefractionLevelBars)), const Size(3, 24));
  });

  testWidgets('no interval and no bars fall back to the defaults', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const RefractionLiveLevelBars(
          level: 1,
          bars: 0,
          interval: Duration.zero,
          height: 20,
        ),
      ),
    );
    expect(heights(tester), hasLength(16));
    await tester.pumpWidget(
      app(
        const RefractionLiveLevelBars(
          level: 0.5,
          bars: 0,
          interval: Duration.zero,
          height: 20,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(heights(tester).last, 20);
    await tester.pump(const Duration(milliseconds: 60));
    expect(heights(tester).last, 10);
  });
}
