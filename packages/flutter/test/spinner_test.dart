import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/spinner_ring.dart';
import 'package:refraction_ui/src/theme/hsl_color.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  final spinner = find.byType(RefractionSpinner);

  CircularProgressIndicator ring(WidgetTester tester) =>
      tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );

  Color drawn(Color color) => color.withValues(alpha: SpinnerRing.arcOpacity);

  testWidgets('turns, in the size it is given', (tester) async {
    await tester.pumpWidget(themed(const RefractionSpinner()));
    expect(tester.getSize(spinner), const Size(24, 24));
    expect(ring(tester).value, SpinnerRing.arc);
    expect(ring(tester).strokeWidth, 4);
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pumpWidget(themed(const RefractionSpinner(size: 40)));
    expect(tester.getSize(spinner), const Size(40, 40));
    expect(ring(tester).strokeWidth, closeTo(6.67, 0.01));
  });

  testWidgets('has three named sizes, and pixels win over a name', (
    tester,
  ) async {
    for (final (name, size) in [
      (RefractionSpinnerSize.sm, 16.0),
      (RefractionSpinnerSize.md, 24.0),
      (RefractionSpinnerSize.lg, 40.0),
    ]) {
      await tester.pumpWidget(themed(RefractionSpinner(sizeName: name)));
      expect(tester.getSize(spinner), Size.square(size));
    }
    await tester.pumpWidget(
      themed(
        const RefractionSpinner(size: 10, sizeName: RefractionSpinnerSize.lg),
      ),
    );
    expect(tester.getSize(spinner), const Size(10, 10));
  });

  testWidgets('a style corrects the plain size and single named ones', (
    tester,
  ) async {
    const look = RefractionSpinnerStyle(
      size: 30,
      strokeWidth: 2,
      sizes: {
        RefractionSpinnerSize.lg: RefractionSpinnerStyle(
          size: 56,
          strokeWidth: 6,
        ),
      },
    );
    for (final (name, size, stroke) in [
      (null, 30.0, 2.0),
      (RefractionSpinnerSize.sm, 16.0, 2.0),
      (RefractionSpinnerSize.md, 30.0, 2.0),
      (RefractionSpinnerSize.lg, 56.0, 6.0),
    ]) {
      await tester.pumpWidget(
        themed(RefractionSpinner(sizeName: name, style: look)),
      );
      expect(tester.getSize(spinner), Size.square(size), reason: '$name');
      // A width is one in a drawing 24 wide.
      expect(
        ring(tester).strokeWidth,
        closeTo(stroke * size / 24, 0.001),
        reason: '$name',
      );
    }
  });

  testWidgets('turns at one pace, once in the time its style gives', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionSpinner(
          style: RefractionSpinnerStyle(duration: Duration(seconds: 2)),
        ),
      ),
    );
    double turns() => tester
        .widget<RotationTransition>(
          find.descendant(
            of: spinner,
            matching: find.byType(RotationTransition),
          ),
        )
        .turns
        .value;
    expect(turns(), 0);
    await tester.pump(const Duration(milliseconds: 500));
    expect(turns(), closeTo(0.25, 0.001));
    await tester.pump(const Duration(milliseconds: 500));
    expect(turns(), closeTo(0.5, 0.001));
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
    expect(ring(tester).value, SpinnerRing.arc);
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
        const Row(
          children: [
            RefractionSpinner(label: ''),
            Text('Saving'),
          ],
        ),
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
    expect(ring(tester).color, drawn(brand));
    expect(ring(tester).backgroundColor, track);
    expect(ring(tester).strokeWidth, closeTo(2 * 32 / 24, 0.001));

    await tester.pumpWidget(
      themed(
        const RefractionSpinner(style: RefractionSpinnerStyle(color: own)),
        theme: branded,
      ),
    );
    expect(ring(tester).color, drawn(own));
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
    expect(ring(tester).color, drawn(track));
    expect(tester.getSize(spinner), const Size(12, 12));
  });

  testWidgets('can be seen on every surface of every theme', (tester) async {
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      final colors = data.colors;
      await tester.pumpWidget(
        themed(
          DefaultTextStyle(
            style: TextStyle(color: colors.foreground),
            child: const RefractionSpinner(),
          ),
          theme: data,
        ),
      );
      for (final surface in [colors.background, colors.card, colors.muted]) {
        expect(
          ColorMath.contrast(
            Color.alphaBlend(ring(tester).color!, surface),
            surface,
          ),
          greaterThanOrEqualTo(3),
          reason: name,
        );
      }
    }
  });

  testWidgets('has the colour of the words around it', (tester) async {
    await tester.pumpWidget(
      themed(
        const DefaultTextStyle(
          style: TextStyle(color: Color(0xFF00FF00)),
          child: RefractionSpinner(),
        ),
      ),
    );
    expect(ring(tester).color, drawn(const Color(0xFF00FF00)));
  });

  testWidgets('a stroke width grows with the ring, as on the web', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionSpinner(
          size: 48,
          style: RefractionSpinnerStyle(strokeWidth: 3),
        ),
      ),
    );
    expect(ring(tester).strokeWidth, 6);
  });
}
