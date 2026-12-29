import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: 16,
  children: children,
);

const _notes = 'The new release notes are ready';
const _cafe = 'Café or cafe, CAFE';

final Map<String, WidgetBuilder> examples = {
  'queries': (_) => _column(const [
    RefractionHighlightText(_notes, query: 'release'),
    RefractionHighlightText(_notes, query: 'new '),
    RefractionHighlightText(_notes, terms: ['new', 'ready']),
    RefractionHighlightText('Nothing here matches', query: 'zebra'),
    RefractionHighlightText('Banana bandana', query: 'ana'),
    RefractionHighlightText('Release notes', terms: ['Rel', 'ease']),
  ]),
  'options': (_) => _column(const [
    RefractionHighlightText(_cafe, query: 'cafe'),
    RefractionHighlightText(_cafe, query: 'cafe', caseSensitive: true),
    RefractionHighlightText(_cafe, query: 'cafe', diacriticSensitive: true),
    RefractionHighlightText(
      'The cat will concatenate',
      query: 'cat',
      wholeWord: true,
    ),
    RefractionHighlightText(
      'Straße, Ångström and naïve ŁÓDŹ',
      terms: ['angstrom', 'naive', 'lodz'],
    ),
  ]),
  'ranges': (_) => _column(const [
    RefractionHighlightText(
      'Grace Hopper',
      ranges: [TextRange(start: 0, end: 1), TextRange(start: 6, end: 7)],
    ),
    RefractionHighlightText(
      'Grace Hopper',
      ranges: [TextRange(start: -1, end: 3), TextRange(start: 9, end: 99)],
    ),
  ]),
  'wrapping': (_) => const SizedBox(
    width: 224,
    child: RefractionHighlightText(
      'A match that is long enough to wrap onto the next line keeps its fill on both lines.',
      query: 'long enough to wrap onto the next line',
    ),
  ),
  'sizes': (_) => _column(const [
    RefractionHighlightText(
      'Search the release notes',
      query: 'release',
      style: TextStyle(fontSize: 12, height: 16 / 12),
    ),
    RefractionHighlightText(
      'Search the release notes',
      query: 'release',
      style: TextStyle(fontSize: 14, height: 20 / 14),
    ),
    RefractionHighlightText(
      'Search the release notes',
      query: 'release',
      style: TextStyle(fontSize: 24, height: 32 / 24),
    ),
  ]),
  'rtl': (_) => const Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: double.infinity,
      child: RefractionHighlightText(_notes, query: 'release'),
    ),
  ),
};
