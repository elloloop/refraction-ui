import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  Widget buildApp(Widget child) {
    return RefractionTheme(
      data: RefractionThemeData.light(),
      child: MaterialApp(home: Scaffold(body: child)),
    );
  }

  group('RefractionWaveform', () {
    testWidgets('1. renders silent waveform without samples', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildApp(const RefractionWaveform(paused: true)));
      expect(find.byType(RefractionWaveform), findsOneWidget);
    });

    for (var variant in WaveformVariant.values) {
      testWidgets('renders variant ${variant.name}', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          buildApp(RefractionWaveform(variant: variant, paused: true)),
        );
        expect(find.byType(RefractionWaveform), findsOneWidget);
      });
    }

    final testLengths = [1, 2, 10, 48, 100, 1024, 2048];
    for (var length in testLengths) {
      testWidgets('handles sample length $length', (WidgetTester tester) async {
        final samples = List.generate(length, (i) => (i / length) * 2 - 1.0);
        await tester.pumpWidget(
          buildApp(RefractionWaveform(samples: samples, paused: true)),
        );
        expect(find.byType(RefractionWaveform), findsOneWidget);
      });
    }

    final barCounts = [1, 10, 48, 100, 1024, 2048];
    for (var count in barCounts) {
      testWidgets('handles barCount $count', (WidgetTester tester) async {
        await tester.pumpWidget(
          buildApp(RefractionWaveform(barCount: count, paused: true)),
        );
        expect(find.byType(RefractionWaveform), findsOneWidget);
      });
    }

    final intensities = [0.0, 0.5, 1.0, 1.5, -0.5, double.nan];
    for (var intensity in intensities) {
      testWidgets('handles intensity $intensity', (WidgetTester tester) async {
        await tester.pumpWidget(
          buildApp(RefractionWaveform(intensity: intensity, paused: true)),
        );
        expect(find.byType(RefractionWaveform), findsOneWidget);
      });
    }

    final amplitudes = [0.0, 0.5, 1.0, 2.0, -1.0, double.nan];
    for (var amplitude in amplitudes) {
      testWidgets('handles amplitude $amplitude', (WidgetTester tester) async {
        await tester.pumpWidget(
          buildApp(RefractionWaveform(amplitude: amplitude, paused: true)),
        );
        expect(find.byType(RefractionWaveform), findsOneWidget);
      });
    }

    final smoothings = [0.0, 0.5, 0.8, 0.99, 1.5, -0.5, double.nan];
    for (var smoothing in smoothings) {
      testWidgets('handles smoothing $smoothing', (WidgetTester tester) async {
        await tester.pumpWidget(
          buildApp(RefractionWaveform(smoothing: smoothing, paused: true)),
        );
        expect(find.byType(RefractionWaveform), findsOneWidget);
      });
    }

    testWidgets('handles paused state changes', (WidgetTester tester) async {
      await tester.pumpWidget(buildApp(const RefractionWaveform(paused: true)));
      await tester.pumpWidget(
        buildApp(const RefractionWaveform(paused: false)),
      );
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pumpWidget(buildApp(const RefractionWaveform(paused: true)));
      expect(find.byType(RefractionWaveform), findsOneWidget);
    });

    testWidgets('respects explicit width and height', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionWaveform(width: 200, height: 100, paused: true),
        ),
      );
      final sizedBox = tester.widget<SizedBox>(
        find
            .ancestor(
              of: find.byType(CustomPaint),
              matching: find.byType(SizedBox),
            )
            .first,
      );
      expect(sizedBox.width, 200);
      expect(sizedBox.height, 100);
    });

    testWidgets('falls back to default height and full width', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildApp(const RefractionWaveform(paused: true)));
      final sizedBox = tester.widget<SizedBox>(
        find
            .ancestor(
              of: find.byType(CustomPaint),
              matching: find.byType(SizedBox),
            )
            .first,
      );
      expect(sizedBox.width, double.infinity);
      expect(sizedBox.height, 80.0);
    });

    testWidgets('respects custom color', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionWaveform(color: Colors.red, paused: true)),
      );
      expect(find.byType(RefractionWaveform), findsOneWidget);
    });

    testWidgets('handles samples with NaN and Infinity', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionWaveform(
            samples: [
              double.nan,
              double.infinity,
              double.negativeInfinity,
              0.0,
            ],
            paused: true,
          ),
        ),
      );
      expect(find.byType(RefractionWaveform), findsOneWidget);
    });

    testWidgets('handles dynamic sample updates', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionWaveform(samples: [0.1, 0.2], paused: false)),
      );
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pumpWidget(
        buildApp(
          const RefractionWaveform(samples: [0.5, 0.6, 0.7], paused: false),
        ),
      );
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.byType(RefractionWaveform), findsOneWidget);
    });

    testWidgets('has correct semantics', (WidgetTester tester) async {
      await tester.pumpWidget(buildApp(const RefractionWaveform(paused: true)));
      expect(find.bySemanticsLabel('Audio waveform'), findsOneWidget);

      await tester.pumpWidget(
        buildApp(
          const RefractionWaveform(paused: true, semanticLabel: 'Your voice'),
        ),
      );
      expect(find.bySemanticsLabel('Your voice'), findsOneWidget);
      expect(find.bySemanticsLabel('Audio waveform'), findsNothing);
    });
  });

  group('how a waveform is drawn', () {
    final painted = find.descendant(
      of: find.byType(RefractionWaveform),
      matching: find.byType(CustomPaint),
    );

    Future<void> draw(
      WidgetTester tester,
      RefractionWaveform waveform, [
      List<RefractionComponentStyle<dynamic>> styles = const [],
    ]) => tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light().copyWith(componentStyles: styles),
          child: Center(child: waveform),
        ),
      ),
    );

    testWidgets('in the primary color, with round bars', (tester) async {
      await draw(
        tester,
        const RefractionWaveform(
          samples: [1],
          barCount: 1,
          width: 10,
          paused: true,
        ),
      );
      expect(
        painted,
        paints..something((method, arguments) {
          if (method != #drawRRect) return false;
          final bar = arguments[0] as RRect;
          return bar.tlRadiusX >= bar.width / 2 &&
              (arguments[1] as Paint).color.toARGB32() ==
                  RefractionThemeData.light().colors.primary.toARGB32();
        }),
      );
    });

    testWidgets(
      'a parameter beats the style, then the theme, then the tokens',
      (tester) async {
        const own = Color(0xFF112233);
        const themed = Color(0xFF445566);
        const styles = [RefractionWaveformStyle(color: themed, height: 50)];
        const line = WaveformVariant.line;

        await draw(
          tester,
          const RefractionWaveform(variant: line, paused: true),
          styles,
        );
        expect(painted, paints..path(color: themed));
        expect(tester.getSize(find.byType(RefractionWaveform)).height, 50);

        await draw(
          tester,
          const RefractionWaveform(
            variant: line,
            paused: true,
            height: 60,
            style: RefractionWaveformStyle(color: own, height: 70),
          ),
          styles,
        );
        expect(painted, paints..path(color: own));
        expect(tester.getSize(find.byType(RefractionWaveform)).height, 60);
      },
    );

    testWidgets('half as loud at half the height, given levels or not', (
      tester,
    ) async {
      Future<double> loudest(double intensity) async {
        await draw(
          tester,
          RefractionWaveform(
            key: ValueKey(intensity),
            intensity: intensity,
            width: 480,
            height: 100,
            paused: true,
          ),
        );
        var most = 0.0;
        expect(
          painted,
          paints..everything((method, arguments) {
            if (method == #drawRRect) {
              most = math.max(most, (arguments[0] as RRect).height);
            }
            return true;
          }),
        );
        return most;
      }

      final full = await loudest(1);
      expect(full, greaterThan(40));
      expect(await loudest(0.5), closeTo(full / 2, 0.01));
    });

    testWidgets('its rings keep a strength their color already has', (
      tester,
    ) async {
      await draw(
        tester,
        const RefractionWaveform(
          variant: WaveformVariant.rings,
          color: Color(0x80112233),
          paused: true,
        ),
      );
      expect(
        painted,
        paints..something(
          (method, arguments) =>
              method == #drawCircle &&
              ((arguments[2] as Paint).color.a - 0x80 / 0xFF * 0.62).abs() <
                  0.01,
        ),
      );
    });

    testWidgets('still samples exactly as given, however often it is built', (
      tester,
    ) async {
      RefractionWaveform still(double level) => RefractionWaveform(
        samples: [level],
        barCount: 1,
        width: 10,
        height: 100,
        paused: true,
      );
      PaintPattern bar(double height) => paints
        ..something(
          (method, arguments) =>
              method == #drawRRect &&
              ((arguments[0] as RRect).height - height).abs() < 0.01,
        );
      await draw(tester, still(1));
      expect(painted, bar(100));
      await draw(tester, still(0.5));
      expect(painted, bar(50));
    });
  });

  testWidgets('has a width in a row that sets none', (tester) async {
    await tester.pumpWidget(
      RefractionTheme(
        data: RefractionThemeData.light(),
        child: const MaterialApp(
          home: Scaffold(body: Row(children: [RefractionWaveform()])),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(RefractionWaveform)).width, 300);
  });
}
