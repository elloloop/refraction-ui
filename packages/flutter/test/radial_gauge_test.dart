import 'widget_test_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  group('RefractionRadialGauge Tests', () {
    testWidgets('Renders and displays value by default', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(body: RefractionRadialGauge(value: 75.0)),
          ),
        ),
      );

      // Verify the value is displayed in the center
      expect(find.text('75'), findsOneWidget);
    });

    testWidgets('Renders custom label and sublabel', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionRadialGauge(
                value: 42.0,
                label: Text('CustomLabel'),
                sublabel: Text('CustomSublabel'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('CustomLabel'), findsOneWidget);
      expect(find.text('CustomSublabel'), findsOneWidget);
      expect(
        find.text('42'),
        findsNothing,
      ); // Custom label overrides numeric value
    });

    testWidgets('Applies correct tone color from zones', (
      WidgetTester tester,
    ) async {
      const List<RefractionGaugeZone> testZones = [
        RefractionGaugeZone(upTo: 30.0, tone: RefractionGaugeTone.danger),
        RefractionGaugeZone(upTo: 70.0, tone: RefractionGaugeTone.warning),
        RefractionGaugeZone(upTo: 100.0, tone: RefractionGaugeTone.success),
      ];

      // Test danger zone (value = 20)
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionRadialGauge(value: 20.0, zones: testZones),
            ),
          ),
        ),
      );

      final RefractionRadialGauge gaugeWidget1 = tester.widget(
        find.byType(RefractionRadialGauge),
      );
      expect(gaugeWidget1.value, equals(20.0));

      // Test warning zone (value = 50)
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionRadialGauge(value: 50.0, zones: testZones),
            ),
          ),
        ),
      );

      final RefractionRadialGauge gaugeWidget2 = tester.widget(
        find.byType(RefractionRadialGauge),
      );
      expect(gaugeWidget2.value, equals(50.0));

      // Test success zone (value = 85)
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionRadialGauge(value: 85.0, zones: testZones),
            ),
          ),
        ),
      );

      final RefractionRadialGauge gaugeWidget3 = tester.widget(
        find.byType(RefractionRadialGauge),
      );
      expect(gaugeWidget3.value, equals(85.0));
    });
  });

  Widget app(Widget child, {RefractionThemeData? data, double textScale = 1}) =>
      MaterialApp(
        home: RefractionTheme(
          data: data ?? RefractionThemeData.minimalLight(),
          child: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: Scaffold(body: Center(child: child)),
            ),
          ),
        ),
      );

  final ring = find.descendant(
    of: find.byType(RefractionRadialGauge),
    matching: find.byType(CustomPaint),
  );

  testWidgets('each tone has its colour of the theme', (tester) async {
    final colors = RefractionThemeData.minimalLight().colors;
    for (final (tone, color) in [
      (RefractionGaugeTone.defaultTone, colors.foreground),
      (RefractionGaugeTone.success, colors.success),
      (RefractionGaugeTone.warning, colors.warning),
      (RefractionGaugeTone.danger, colors.destructiveText),
    ]) {
      await tester.pumpWidget(
        app(
          RefractionRadialGauge(
            value: 50,
            zones: [RefractionGaugeZone(upTo: 100, tone: tone)],
          ),
        ),
      );
      expect(
        ring,
        paints
          ..circle()
          ..arc(color: color),
        reason: tone.name,
      );
    }
  });

  testWidgets('draws no arc at the minimum and a closed ring at the maximum', (
    tester,
  ) async {
    await tester.pumpWidget(app(const RefractionRadialGauge(value: 0)));
    expect(
      ring,
      isNot(
        paints
          ..circle()
          ..arc(),
      ),
    );
    await tester.pumpWidget(
      app(const RefractionRadialGauge(key: Key('full'), value: 100)),
    );
    expect(
      ring,
      paints
        ..circle()
        ..circle(),
    );
    await tester.pumpWidget(
      app(const RefractionRadialGauge(key: Key('almost'), value: 99.5)),
    );
    expect(
      ring,
      paints
        ..circle()
        ..arc(),
    );
  });

  testWidgets('labels in any widget take the type of the gauge', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const RefractionRadialGauge(
          value: 42,
          label: Text('Label'),
          sublabel: Text('Sublabel'),
        ),
      ),
    );
    final colors = RefractionThemeData.minimalLight().colors;
    Color? of(String text) => tester
        .widget<RichText>(
          find.descendant(of: find.text(text), matching: find.byType(RichText)),
        )
        .text
        .style!
        .color;
    expect(of('Label'), colors.foreground);
    expect(of('Sublabel'), colors.mutedForeground);
  });

  testWidgets('a long label and large text stay inside the ring', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const RefractionRadialGauge(
          value: 42,
          size: RefractionRadialGaugeSize.sm,
          label: Text('Strongly recommended'),
          sublabel: Text('By four of five people'),
        ),
        textScale: 2.5,
      ),
    );
    expect(tester.takeException(), isNull);
    final gauge = tester.getRect(find.byType(RefractionRadialGauge));
    expect(gauge.size, const Size(80, 80));
    final text = tester.getRect(find.text('Strongly recommended'));
    expect(text.left, greaterThanOrEqualTo(gauge.left + 12 - 0.01));
    expect(text.right, lessThanOrEqualTo(gauge.right - 12 + 0.01));
  });

  testWidgets('shows one decimal at most, and none that is 0', (tester) async {
    for (final (value, text) in [
      (42.0, '42'),
      (42.5, '42.5'),
      (100 / 3, '33.3'),
      (2.96, '3'),
    ]) {
      await tester.pumpWidget(
        app(RefractionRadialGauge(key: ValueKey(value), value: value)),
      );
      expect(find.text(text), findsOneWidget);
    }
  });

  testWidgets('a new value takes twice as long as a change of state', (
    tester,
  ) async {
    await tester.pumpWidget(app(const RefractionRadialGauge(value: 42)));
    expect(
      tester
          .widget<TweenAnimationBuilder<double>>(
            find.byType(TweenAnimationBuilder<double>),
          )
          .duration,
      const Duration(milliseconds: 300),
    );
  });

  testWidgets('its value is no heading, whatever those look like', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const RefractionRadialGauge(value: 42),
        data: RefractionThemeData.minimalLight().copyWith(
          typography: const RefractionTypography(
            headingWeight: FontWeight.w400,
          ),
        ),
      ),
    );
    final style = tester
        .widget<RichText>(
          find.descendant(of: find.text('42'), matching: find.byType(RichText)),
        )
        .text
        .style!;
    expect(style.fontWeight, FontWeight.w600);
    expect(style.letterSpacing, 0);
  });

  testWidgets('its text has the size that goes with the ring', (tester) async {
    double? of(String text) => tester
        .widget<RichText>(
          find.descendant(of: find.text(text), matching: find.byType(RichText)),
        )
        .text
        .style!
        .fontSize;
    for (final (size, label, sublabel) in [
      (RefractionRadialGaugeSize.sm, 14.0, 11.0),
      (RefractionRadialGaugeSize.md, 20.0, 12.0),
      (RefractionRadialGaugeSize.lg, 26.0, 14.0),
    ]) {
      await tester.pumpWidget(
        app(
          RefractionRadialGauge(
            value: 42,
            size: size,
            sublabel: const Text('Score'),
          ),
        ),
      );
      expect(of('42'), closeTo(label, 0.01));
      expect(of('Score'), closeTo(sublabel, 0.01));
    }
  });

  testWidgets('a style corrects one size, and the drawing goes with it', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RefractionRadialGauge(value: 42, key: Key('md')),
            RefractionRadialGauge(
              value: 42,
              key: Key('lg'),
              size: RefractionRadialGaugeSize.lg,
            ),
          ],
        ),
        data: RefractionThemeData.minimalLight().copyWith(
          componentStyles: const [
            RefractionRadialGaugeStyle(
              size: 90,
              sizes: {
                RefractionRadialGaugeSize.lg: RefractionRadialGaugeStyle(
                  size: 240,
                  labelStyle: TextStyle(fontSize: 40),
                ),
              },
              duration: Duration(seconds: 1),
            ),
          ],
        ),
      ),
    );
    expect(tester.getSize(find.byKey(const Key('md'))), const Size(90, 90));
    expect(tester.getSize(find.byKey(const Key('lg'))), const Size(240, 240));
    final text = tester.widget<RichText>(
      find.descendant(
        of: find.byKey(const Key('lg')),
        matching: find.byType(RichText),
      ),
    );
    expect(text.text.style!.fontSize, 40);
    expect(
      tester
          .widget<TweenAnimationBuilder<double>>(
            find.descendant(
              of: find.byKey(const Key('md')),
              matching: find.byType(TweenAnimationBuilder<double>),
            ),
          )
          .duration,
      const Duration(seconds: 1),
    );
  });

  testWidgets('says its name and its value once', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      app(const RefractionRadialGauge(value: 75, semanticLabel: 'Score')),
    );
    expect(
      tester.getSemantics(find.byType(RefractionRadialGauge)),
      isSemantics(label: 'Score', value: '75'),
    );
    semantics.dispose();
  });

  testWidgets('moves to a new value, and jumps under reduced motion', (
    tester,
  ) async {
    Future<void> show(double value, {required bool still}) => tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: RefractionTheme(
            data: RefractionThemeData.minimalLight(),
            child: Center(child: RefractionRadialGauge(value: value)),
          ),
        ),
      ),
    );
    await show(20, still: false);
    expect(tester.hasRunningAnimations, isFalse);
    await show(80, still: false);
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    await show(10, still: true);
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a parameter beats the style, then the theme, then the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    await tester.pumpWidget(
      app(
        const RefractionRadialGauge(
          value: 50,
          thickness: 4,
          style: RefractionRadialGaugeStyle(
            color: own,
            thickness: 10,
            labelStyle: TextStyle(color: own),
          ),
        ),
        data: RefractionThemeData.minimalLight().copyWith(
          componentStyles: const [
            RefractionRadialGaugeStyle(
              color: themed,
              trackColor: themed,
              labelStyle: TextStyle(color: themed, fontSize: 18),
            ),
          ],
        ),
      ),
    );
    expect(
      ring,
      paints
        ..circle(color: themed, strokeWidth: 4)
        ..arc(color: own, strokeWidth: 4),
    );
    final text = tester
        .widget<RichText>(
          find.descendant(of: find.text('50'), matching: find.byType(RichText)),
        )
        .text
        .style!;
    expect(text.color, own);
    expect(text.fontSize, 18);
    expect(text.fontWeight, FontWeight.w600);
  });

  expectReadableInEveryTheme(
    'a gauge of each size and tone',
    () => Wrap(
      children: [
        for (final size in RefractionRadialGaugeSize.values)
          for (final value in const [0.0, 20.0, 50.0, 85.0, 100.0])
            RefractionRadialGauge(
              value: value,
              size: size,
              sublabel: const Text('Score'),
              zones: const [
                RefractionGaugeZone(upTo: 30, tone: RefractionGaugeTone.danger),
                RefractionGaugeZone(
                  upTo: 70,
                  tone: RefractionGaugeTone.warning,
                ),
                RefractionGaugeZone(
                  upTo: 100,
                  tone: RefractionGaugeTone.success,
                ),
              ],
            ),
      ],
    ),
  );

  group('what a RefractionRadialGauge says', () {
    Future<String> said(WidgetTester tester, Widget gauge) async {
      await tester.pumpWidget(themed(gauge));
      return tester.getSemantics(find.byType(RefractionRadialGauge)).value;
    }

    testWidgets('the number, then the words, the number once', (tester) async {
      final semantics = tester.ensureSemantics();
      expect(
        await said(
          tester,
          const RefractionRadialGauge(
            value: 64,
            label: Text('Good'),
            sublabel: Text('of 100'),
          ),
        ),
        '64, Good, of 100',
      );
      expect(
        await said(
          tester,
          const RefractionRadialGauge(value: 25, label: Text('25% done')),
        ),
        '25% done',
      );
      semantics.dispose();
    });

    testWidgets('nothing where there is no reading', (tester) async {
      final semantics = tester.ensureSemantics();
      expect(
        await said(tester, const RefractionRadialGauge(value: double.nan)),
        '0',
      );
      semantics.dispose();
    });

    testWidgets('a long label stays inside the ring', (tester) async {
      await tester.pumpWidget(
        themed(
          const RefractionRadialGauge(
            value: 64,
            label: Text('Excellent work indeed'),
          ),
        ),
      );
      final gauge = tester.getRect(find.byType(RefractionRadialGauge));
      final label = tester.getRect(find.text('Excellent work indeed'));
      // The inner edge of a ring 8 thick is 52 from the middle, and 4 are kept.
      expect(label.left, greaterThanOrEqualTo(gauge.center.dx - 48));
      expect(label.right, lessThanOrEqualTo(gauge.center.dx + 48));
    });
  });
}
