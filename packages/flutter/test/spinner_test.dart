import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/theme/hsl_color.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  final spinner = find.byType(RefractionSpinner);

  CircularProgressIndicator ring(WidgetTester tester) =>
      tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );

  testWidgets('turns, in the size it is given', (tester) async {
    await tester.pumpWidget(themed(const RefractionSpinner()));
    expect(tester.getSize(spinner), const Size(24, 24));
    expect(ring(tester).value, isNull);
    expect(ring(tester).strokeWidth, 3);
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pumpWidget(themed(const RefractionSpinner(size: 40)));
    expect(tester.getSize(spinner), const Size(40, 40));
    expect(ring(tester).strokeWidth, 5);
  });

  testWidgets('stands still under reduced motion', (tester) async {
    await tester.pumpWidget(
      themed(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: RefractionSpinner(),
        ),
      ),
    );
    await tester.pump();
    expect(ring(tester).value, 0.75);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('says that something loads, and never a percentage', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final reduceMotion in [false, true]) {
      await tester.pumpWidget(
        themed(
          MediaQuery(
            data: MediaQueryData(disableAnimations: reduceMotion),
            child: const RefractionSpinner(),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Loading')),
        isSemantics(label: 'Loading', value: '', isLiveRegion: true),
      );
    }

    await tester.pumpWidget(
      themed(const RefractionSpinner(label: 'Loading your messages')),
    );
    expect(find.bySemanticsLabel('Loading your messages'), findsOneWidget);
    expect(find.bySemanticsLabel('Loading'), findsNothing);
    handle.dispose();
  });

  testWidgets('is silent when the words beside it say it', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        const Row(children: [RefractionSpinner(label: ''), Text('Saving')]),
      ),
    );
    expect(find.semantics.byLabel('Loading'), findsNothing);
    expect(find.semantics.byLabel('Saving'), findsOne);
    handle.dispose();
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    const track = Color(0xFF778899);
    final branded = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionSpinnerStyle(
          color: brand,
          trackColor: track,
          size: 32,
          strokeWidth: 2,
        ),
      ],
    );
    await tester.pumpWidget(themed(const RefractionSpinner(), theme: branded));
    expect(tester.getSize(spinner), const Size(32, 32));
    expect(ring(tester).color, brand);
    expect(ring(tester).backgroundColor, track);
    expect(ring(tester).strokeWidth, 2);

    await tester.pumpWidget(
      themed(
        const RefractionSpinner(style: RefractionSpinnerStyle(color: own)),
        theme: branded,
      ),
    );
    expect(ring(tester).color, own);
    expect(tester.getSize(spinner), const Size(32, 32));

    await tester.pumpWidget(
      themed(
        const RefractionSpinner(
          color: track,
          size: 12,
          style: RefractionSpinnerStyle(color: own),
        ),
        theme: branded,
      ),
    );
    expect(ring(tester).color, track);
    expect(tester.getSize(spinner), const Size(12, 12));
  });

  testWidgets('can be seen on every surface of every theme', (tester) async {
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      await tester.pumpWidget(themed(const RefractionSpinner(), theme: data));
      final colors = data.colors;
      for (final surface in [colors.background, colors.card, colors.muted]) {
        expect(
          ColorMath.contrast(ring(tester).color!, surface),
          greaterThanOrEqualTo(3),
          reason: name,
        );
      }
    }
  });
}
