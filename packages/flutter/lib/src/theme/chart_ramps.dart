import 'package:flutter/material.dart';

import 'hsl_color.dart';

/// The second to the fifth color for series, for the [primary] that is the
/// first one, or null when there are none for it.
///
/// They are chosen with their primary: each is 3:1 on the card, and any two of
/// the five can be told apart, by people who see less red or green too.
/// `chart_colors_test.dart` measures it.
///
/// Black, white and gray have the ones of the default theme, for a light and a
/// [dark] background.
List<Color>? chartRamp(Color primary, {required bool dark}) =>
    _ramps[primary.toARGB32()] ??
    (ColorMath.chroma(primary) < 0.2 ? (dark ? _onDark : _onLight) : null);

final _onLight = _parse(const [
  '171 88% 34%',
  '33 87% 44%',
  '331 65% 46%',
  '202 96% 42%',
]);
final _onDark = _parse(const [
  '173 70% 50%',
  '38 92% 60%',
  '331 60% 65%',
  '201 94% 56%',
]);

List<Color> _parse(List<String> colors) => [
  for (final color in colors) HslColor.parse(color),
];

final _ramps = {
  for (final (primary, colors) in _chosen) primary.toARGB32(): _parse(colors),
};

final _chosen = <(Color, List<String>)>[
  // The themes of the web components, with the same colors as there.
  (
    HslColor.parse('250 50% 50%'),
    ['171 88% 34%', '33 87% 44%', '331 65% 46%', '202 96% 42%'],
  ),
  (
    HslColor.parse('250 50% 65%'),
    ['173 70% 50%', '38 92% 60%', '331 60% 65%', '201 94% 56%'],
  ),
  (
    HslColor.parse('220 90% 45%'),
    ['160 67% 39%', '37 81% 44%', '280 48% 45%', '350 60% 50%'],
  ),
  (
    HslColor.parse('220 85% 60%'),
    ['160 55% 48%', '38 85% 58%', '280 45% 55%', '350 55% 59%'],
  ),
  (
    HslColor.parse('350 85% 46%'),
    ['199 70% 42%', '155 60% 40%', '269 55% 54%', '34 83% 45%'],
  ),
  (
    HslColor.parse('350 80% 65%'),
    ['194 65% 53%', '155 64% 50%', '268 45% 62%', '45 80% 58%'],
  ),
  (
    HslColor.parse('190 80% 32%'),
    ['33 83% 46%', '252 65% 55%', '340 60% 48%', '159 74% 38%'],
  ),
  (
    HslColor.parse('190 70% 50%'),
    ['35 80% 58%', '252 55% 65%', '340 55% 60%', '159 74% 50%'],
  ),
  (
    HslColor.parse('265 80% 55%'),
    ['190 80% 40%', '54 76% 36%', '340 65% 52%', '140 60% 30%'],
  ),
  (
    HslColor.parse('265 75% 65%'),
    ['190 75% 52%', '55 75% 58%', '340 55% 60%', '140 50% 50%'],
  ),
  // Grays, not in order of lightness: neighbors have to be further apart.
  (
    HslColor.parse('210 10% 23%'),
    ['210 10% 39%', '210 10% 57%', '210 10% 31%', '210 10% 48%'],
  ),
  (
    HslColor.parse('210 10% 80%'),
    ['210 10% 60%', '210 10% 40%', '210 10% 70%', '210 10% 50%'],
  ),
  (
    HslColor.parse('134 100% 42%'),
    ['179 80% 36%', '269 80% 46%', '334 80% 46%', '74 69% 27%'],
  ),
  (
    HslColor.parse('133.7 100% 51%'),
    ['179 80% 60%', '269 80% 60%', '349 80% 60%', '74 69% 47%'],
  ),
  (
    HslColor.parse('3 100% 70%'),
    ['44 71% 31%', '140 81% 35%', '218 80% 50%', '306 80% 44%'],
  ),
  (
    HslColor.parse('2.8 100% 74.5%'),
    ['48 80% 55%', '138 80% 67%', '218 80% 63%', '311 80% 60%'],
  ),
  (
    HslColor.parse('243.8 75.4% 58.6%'),
    ['290 71% 41%', '19 75% 42%', '100 74% 38%', '189 63% 44%'],
  ),
  (
    HslColor.parse('238.8 83.7% 66.3%'),
    ['284 63% 66%', '14 80% 60%', '94 80% 60%', '179 80% 60%'],
  ),
  (
    HslColor.parse('217.2 91.2% 59.8%'),
    ['262 80% 46%', '352 80% 47%', '74 74% 36%', '157 65% 31%'],
  ),
  (
    HslColor.parse('213.1 93.9% 67.8%'),
    ['258 80% 60%', '348 80% 60%', '65 79% 60%', '157 80% 60%'],
  ),
];
