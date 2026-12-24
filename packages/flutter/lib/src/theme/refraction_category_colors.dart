import 'package:flutter/material.dart';
import 'hsl_color.dart';
import 'refraction_theme.dart';

/// The colours of one category: a speaker, a tag or a series.
///
/// Unlike a status colour, a category has no meaning of its own. It only tells
/// one thing apart from its neighbours, so every theme has the same eight.
///
/// ```dart
/// final colors = RefractionCategoryColors.of(
///   context,
///   RefractionCategoryColors.categoryFor(speaker.id),
/// );
/// ```
@immutable
class RefractionCategoryColors {
  /// A solid mark, such as a dot or a line. It can be seen on [wash] and on the
  /// theme's background.
  final Color dot;

  /// A pale surface.
  final Color wash;

  /// Text on [wash].
  final Color foreground;

  const RefractionCategoryColors._({
    required this.dot,
    required this.wash,
    required this.foreground,
  });

  /// How many categories there are: they are numbered from 1.
  static const int count = 8;

  /// The colours of [category], from 1 to [count], on the theme's background.
  static RefractionCategoryColors of(BuildContext context, int category) {
    RangeError.checkValueInInterval(category, 1, count, 'category');
    final background = context.refractionColors.background;
    final dark =
        ThemeData.estimateBrightnessForColor(background) == Brightness.dark;
    return (dark ? _dark : _light)[category - 1];
  }

  /// The category of [key]: always the same one for the same key, on every
  /// platform and in the web components too.
  ///
  /// The key counts exactly as it is written, so a stable id is better than a
  /// name that a person may change.
  static int categoryFor(String key) {
    // 32-bit FNV-1a over the UTF-16 code units.
    var hash = 0x811c9dc5;
    for (final unit in key.codeUnits) {
      hash ^= unit;
      // The prime is 2^24 + 0x193. In two parts, the product stays below 2^53,
      // where a number on the web is still exact.
      hash = ((hash & 0xff) * 0x1000000 + hash * 0x193) & 0xffffffff;
    }
    return hash % count + 1;
  }

  static List<RefractionCategoryColors> _parse(
    List<(String, String, String)> tokens,
  ) => [
    for (final (dot, wash, foreground) in tokens)
      RefractionCategoryColors._(
        dot: HslColor.parse(dot),
        wash: HslColor.parse(wash),
        foreground: HslColor.parse(foreground),
      ),
  ];

  static final _light = _parse(const [
    ('250 55% 55%', '250 60% 95%', '250 50% 30%'),
    ('173 80% 32%', '173 55% 92%', '173 80% 20%'),
    ('36 92% 36%', '42 90% 91%', '30 80% 24%'),
    ('330 65% 50%', '330 70% 95%', '330 65% 30%'),
    ('210 85% 45%', '210 85% 94%', '210 80% 28%'),
    ('142 65% 32%', '142 55% 92%', '142 70% 20%'),
    ('6 78% 50%', '6 85% 95%', '6 75% 32%'),
    ('285 55% 50%', '285 60% 95%', '285 55% 30%'),
  ]);

  static final _dark = _parse(const [
    ('250 70% 70%', '250 30% 20%', '250 80% 88%'),
    ('173 60% 50%', '173 40% 16%', '173 60% 80%'),
    ('38 90% 58%', '38 40% 17%', '42 90% 80%'),
    ('330 70% 68%', '330 30% 20%', '330 80% 87%'),
    ('210 85% 65%', '210 40% 19%', '210 90% 86%'),
    ('142 55% 52%', '142 35% 16%', '142 55% 80%'),
    ('6 85% 66%', '6 35% 19%', '6 90% 87%'),
    ('285 60% 70%', '285 30% 20%', '285 70% 88%'),
  ]);
}
