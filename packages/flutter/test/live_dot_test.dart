import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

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

  final opacity = find.descendant(
    of: find.byType(RefractionLiveDot),
    matching: find.byType(Opacity),
  );

  double haloOpacity(WidgetTester tester) =>
      tester.widget<Opacity>(opacity).opacity;

  List<Color?> fills(WidgetTester tester) => tester
      .widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(RefractionLiveDot),
          matching: find.byType(DecoratedBox),
        ),
      )
      .map((box) => (box.decoration as BoxDecoration).color)
      .toList();

  testWidgets('breathes while live and rests at the end of each breath', (
    tester,
  ) async {
    await tester.pumpWidget(app(const RefractionLiveDot()));
    expect(haloOpacity(tester), 0.75);

    await tester.pump(const Duration(milliseconds: 200));
    expect(haloOpacity(tester), inExclusiveRange(0, 0.75));

    await tester.pump(const Duration(milliseconds: 700));
    expect(haloOpacity(tester), 0);
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('keeps its size and theme colour', (tester) async {
    await tester.pumpWidget(app(const RefractionLiveDot()));
    expect(tester.getSize(find.byType(RefractionLiveDot)), const Size(8, 8));
    expect(fills(tester), everyElement(theme.colors.success));

    await tester.pumpWidget(
      app(RefractionLiveDot(size: 14, color: theme.colors.destructive)),
    );
    expect(tester.getSize(find.byType(RefractionLiveDot)), const Size(14, 14));
    expect(fills(tester), everyElement(theme.colors.destructive));
  });

  testWidgets('has the sizes of the scale', (tester) async {
    for (final (size, expected) in [
      (RefractionLiveDot.xs, 6.0),
      (RefractionLiveDot.sm, 8.0),
      (RefractionLiveDot.md, 10.0),
      (RefractionLiveDot.lg, 12.0),
    ]) {
      await tester.pumpWidget(app(RefractionLiveDot(size: size)));
      expect(
        tester.getSize(find.byType(RefractionLiveDot)),
        Size.square(expected),
      );
    }
  });

  testWidgets('a brand can make it square, its halo too', (tester) async {
    final corners = BorderRadius.circular(1);
    await tester.pumpWidget(
      app(
        RefractionLiveDot(style: RefractionLiveDotStyle(borderRadius: corners)),
      ),
    );
    final faces = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(RefractionLiveDot),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => box.decoration as BoxDecoration);
    expect(faces, hasLength(2));
    for (final face in faces) {
      expect(face.shape, BoxShape.rectangle);
      expect(face.borderRadius, corners);
    }
  });

  testWidgets('is a plain, still dot when not live, and starts again', (
    tester,
  ) async {
    await tester.pumpWidget(app(const RefractionLiveDot()));
    await tester.pumpWidget(app(const RefractionLiveDot(live: false)));
    await tester.pump();
    expect(opacity, findsNothing);
    expect(tester.hasRunningAnimations, isFalse);

    await tester.pumpWidget(app(const RefractionLiveDot()));
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('holds its halo still under reduced motion', (tester) async {
    await tester.pumpWidget(app(const RefractionLiveDot()));
    await tester.pumpWidget(app(const RefractionLiveDot(), reduceMotion: true));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(haloOpacity(tester), 0.4);
  });

  testWidgets('has a name only when it is given one', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(app(const RefractionLiveDot(label: 'Recording')));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Recording')),
      isSemantics(label: 'Recording', isImage: true),
    );

    await tester.pumpWidget(app(const RefractionLiveDot(label: '  ')));
    expect(
      find.descendant(
        of: find.byType(RefractionLiveDot),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final branded = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionLiveDotStyle(
          color: brand,
          size: 11,
          duration: Duration(seconds: 4),
        ),
      ],
    );
    await tester.pumpWidget(themed(const RefractionLiveDot(), theme: branded));
    expect(fills(tester), everyElement(brand));
    expect(tester.getSize(find.byType(RefractionLiveDot)), const Size(11, 11));
    // Three quarters of a breath, after which the halo is gone.
    await tester.pump(const Duration(milliseconds: 1000));
    expect(haloOpacity(tester), greaterThan(0));
    await tester.pump(const Duration(milliseconds: 2100));
    expect(haloOpacity(tester), 0);

    await tester.pumpWidget(
      themed(
        const RefractionLiveDot(style: RefractionLiveDotStyle(color: own)),
        theme: branded,
      ),
    );
    expect(fills(tester), everyElement(own));
    expect(tester.getSize(find.byType(RefractionLiveDot)), const Size(11, 11));
  });

  testWidgets('can be told from the surface in every theme', (tester) async {
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      for (final color in [
        data.colors.success,
        data.colors.warning,
        data.colors.info,
        data.colors.pending,
        data.colors.destructiveText,
      ]) {
        await tester.pumpWidget(
          themed(RefractionLiveDot(live: false, color: color), theme: data),
        );
        expect(tester.takeException(), isNull, reason: name);
        expect(fills(tester), everyElement(color), reason: name);
      }
    }
  });
}
