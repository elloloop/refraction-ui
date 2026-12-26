import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/theme/hsl_color.dart';

import 'theme_sweep.dart';

typedef _Triple = (double, double, double);

/// How a color is seen, by Machado, Oliveira and Fernandes (2009) at full
/// severity, for linear RGB. The web components are measured the same way.
const _visions = <String, List<_Triple>>{
  'by most people': [(1, 0, 0), (0, 1, 0), (0, 0, 1)],
  'with protanopia': [
    (0.152286, 1.052583, -0.204868),
    (0.114503, 0.786281, 0.099216),
    (-0.003882, -0.048116, 1.051998),
  ],
  'with deuteranopia': [
    (0.367322, 0.860646, -0.227968),
    (0.280085, 0.672501, 0.047413),
    (-0.01182, 0.04294, 0.968881),
  ],
};

_Triple _times(List<_Triple> matrix, _Triple v) {
  double row(_Triple m) => m.$1 * v.$1 + m.$2 * v.$2 + m.$3 * v.$3;
  return (row(matrix[0]), row(matrix[1]), row(matrix[2]));
}

_Triple _each(_Triple v, double Function(double) change) =>
    (change(v.$1), change(v.$2), change(v.$3));

/// The place of [color] in OKLab, as it is seen in [vision].
_Triple _seen(Color color, List<_Triple> vision) {
  final linear = _each(
    (color.r, color.g, color.b),
    (c) => c <= 0.04045
        ? c / 12.92
        : math.pow((c + 0.055) / 1.055, 2.4).toDouble(),
  );
  final light = _each(_times(vision, linear), (c) => c.clamp(0.0, 1.0));
  final cones = _times(const [
    (0.4122214708, 0.5363325363, 0.0514459929),
    (0.2119034982, 0.6806995451, 0.1073969566),
    (0.0883024619, 0.2817188376, 0.6299787005),
  ], light);
  return _times(const [
    (0.2104542553, 0.793617785, -0.0040720468),
    (1.9779984951, -2.428592205, 0.4505937099),
    (0.0259040371, 0.7827717662, -0.808675766),
  ], _each(cones, (c) => math.pow(c, 1 / 3).toDouble()));
}

/// How far apart two colors look. Black and white are 100 apart.
double _distance(Color a, Color b, List<_Triple> vision) {
  final (l1, a1, b1) = _seen(a, vision);
  final (l2, a2, b2) = _seen(b, vision);
  final (dl, da, db) = (l1 - l2, a1 - a2, b1 - b2);
  return 100 * math.sqrt(dl * dl + da * da + db * db);
}

List<Color> _series(RefractionColors colors) => [
  colors.chart1,
  colors.chart2,
  colors.chart3,
  colors.chart4,
  colors.chart5,
];

void main() {
  for (final MapEntry(key: name, value: theme) in themeSweep.entries) {
    final colors = theme.colors;
    final series = _series(colors);

    test('chart colors of $name stand out from the card', () {
      for (final (i, color) in series.indexed) {
        expect(
          ColorMath.contrast(color, colors.card),
          greaterThanOrEqualTo(3),
          reason: 'chart${i + 1}',
        );
      }
    });

    for (final MapEntry(key: people, value: vision) in _visions.entries) {
      // Lines cross and points mix, so any two of the five can meet.
      test('chart colors of $name are told apart $people', () {
        for (var i = 0; i < series.length; i++) {
          for (var j = 0; j < i; j++) {
            final least = switch (name) {
              // One hue: a step of lightness, and more from the one before.
              'monoLight' || 'monoDark' => i - j == 1 ? 14 : 7,
              _ => people == 'by most people' ? 15 : 8,
            };
            expect(
              _distance(series[i], series[j], vision),
              greaterThanOrEqualTo(least),
              reason: 'chart${j + 1} and chart${i + 1}',
            );
          }
        }
      });
    }
  }

  test('a primary too light for the card is darker in a chart', () {
    final colors = RefractionColors.fintechLight;
    expect(ColorMath.contrast(colors.primary, colors.card), lessThan(3));
    expect(
      HSLColor.fromColor(colors.chart1).hue,
      closeTo(HSLColor.fromColor(colors.primary).hue, 1),
    );
  });

  test('chart colors follow a primary of your own, and show on the card', () {
    const yellow = Color(0xFFFACC15);
    final before = RefractionColors.refractionLight;
    final colors = before.copyWith(primary: yellow) as RefractionColors;
    final series = _series(colors);
    expect(
      HSLColor.fromColor(series.first).hue,
      closeTo(HSLColor.fromColor(yellow).hue, 1),
    );
    expect(series.toSet().intersection(_series(before).toSet()), isEmpty);
    for (final color in series) {
      expect(ColorMath.contrast(color, colors.card), greaterThanOrEqualTo(3));
    }
  });

  test('a gray primary has the chart colors of the default palette', () {
    const gray = Color(0xFF444444);
    for (final palette in [
      RefractionColors.refractionLight,
      RefractionColors.refractionDark,
    ]) {
      final colors = palette.copyWith(primary: gray) as RefractionColors;
      expect(_series(colors).skip(1), _series(palette).skip(1));
    }
  });

  test('a chart color of your own is taken as it is', () {
    const pale = Color(0xFFFFF7CC);
    final colors =
        RefractionColors.refractionLight.copyWith(chart1: pale, chart4: pale)
            as RefractionColors;
    expect([colors.chart1, colors.chart4], [pale, pale]);
    expect(colors.chart2, RefractionColors.refractionLight.chart2);
  });
}
