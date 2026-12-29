import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _people = [
  'Ada Lovelace',
  'Grace Hopper',
  'Alan Turing',
  'Katherine Johnson',
  'Edsger Dijkstra',
];

List<Widget> _cards(int count, [int long = -1]) => [
  for (final (index, name) in _people.take(count).indexed)
    RefractionCard(
      paddingSize: RefractionCardPadding.compact,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RefractionCardTitle(name, size: RefractionCardTitleSize.sm),
          RefractionCardDescription(
            index == long
                ? 'Wrote the first notes on the engine, at length, with a table of every step it would take.'
                : 'Writes notes.',
          ),
        ],
      ),
    ),
];

final Map<String, WidgetBuilder> examples = {
  'three': (_) => RefractionCardGrid(children: _cards(3)),
  'two': (_) => RefractionCardGrid(columns: 2, children: _cards(4)),
  'uneven': (_) => RefractionCardGrid(children: _cards(5, 1)),
  'four': (_) => RefractionCardGrid(columns: 4, children: _cards(5)),
  'one': (_) => RefractionCardGrid(children: _cards(1)),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionCardGrid(children: _cards(4, 0)),
  ),
};
