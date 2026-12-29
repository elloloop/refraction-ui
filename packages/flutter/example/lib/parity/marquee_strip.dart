import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _places = ['Harbour Kitchen', 'Café Lumen', 'The Long Table'];
const _many = [
  ..._places,
  'North Pier',
  'Ada’s Corner',
  'The Analytical Engine',
  'Compiler Street Bakery',
  'Difference Hall',
];

Widget _box(Widget child) => SizedBox(width: 340, child: child);

final Map<String, WidgetBuilder> examples = {
  'still': (_) =>
      _box(const RefractionMarqueeStrip(label: 'Poured at', items: _places)),
  'bare': (_) => _box(const RefractionMarqueeStrip(items: _places)),
  'long': (_) => const RefractionMarqueeStrip(label: 'Poured at', items: _many),
  'moving': (_) =>
      _box(const RefractionMarqueeStrip(scroll: true, items: _many)),
  'short': (_) => _box(
    const RefractionMarqueeStrip(
      scroll: true,
      label: 'Poured at',
      items: ['Café Lumen', 'North Pier'],
    ),
  ),
  'empty': (_) =>
      _box(const RefractionMarqueeStrip(label: 'Poured at', items: [])),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _box(
      const RefractionMarqueeStrip(label: 'Poured at', items: _places),
    ),
  ),
};
