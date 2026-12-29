import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../../flutter/test/theme_sweep.dart';

export '../../flutter/test/theme_sweep.dart';

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

/// The fill of the box that [inside] is drawn on.
Color fillAround(WidgetTester tester, Finder inside) {
  final boxes = tester.widgetList<DecoratedBox>(
    find.ancestor(of: inside, matching: find.byType(DecoratedBox)),
  );
  return boxes
      .map((box) => (box.decoration as BoxDecoration).color)
      .firstWhere((color) => color != null && color.a > 0)!;
}

/// Draws what [build] returns in every theme, and expects each of the icons and
/// texts that [marks] finds to be told from the fill around it, whether the
/// picture below is white or black: 4.5 to 1 for text and 3 to 1 for icons.
void expectReadableOnAnyPicture(
  String description,
  Widget Function() build,
  List<Finder> Function() marks,
) {
  testWidgets('$description is readable on any picture', (tester) async {
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(name),
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: RefractionTheme(
              data: data,
              child: Scaffold(body: build()),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      for (final mark in marks()) {
        final widget = tester.widget(mark);
        final color = switch (widget) {
          Icon(:final color) =>
            color ?? IconTheme.of(tester.element(mark)).color!,
          RefractionIcon(:final color) =>
            color ?? IconTheme.of(tester.element(mark)).color!,
          Text(:final style) =>
            style?.color ??
                DefaultTextStyle.of(tester.element(mark)).style.color!,
          _ => throw ArgumentError('$widget is no icon and no text'),
        };
        for (final picture in const [Colors.white, Colors.black]) {
          final ground = Color.alphaBlend(fillAround(tester, mark), picture);
          expect(
            _contrast(color, ground),
            greaterThanOrEqualTo(widget is Text ? 4.5 : 3),
            reason: '$mark in $name on $picture',
          );
        }
      }
    }
  });
}
