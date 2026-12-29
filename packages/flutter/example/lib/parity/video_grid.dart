import 'package:flutter/material.dart';

import 'package:refraction_ui_media/refraction_ui_media.dart';

const _names = [
  'Ada Lovelace',
  'Grace Hopper',
  'Alan Turing',
  'Edsger Dijkstra',
  'Barbara Liskov',
  'Donald Knuth',
  'Frances Allen',
  'John Backus',
  'Radia Perlman',
  'Ken Thompson',
  'Margaret Hamilton',
  'Dennis Ritchie',
];

List<RefractionVideoTileData> _people(int count) => [
  for (var i = 0; i < count; i++)
    RefractionVideoTileData(
      id: 'p$i',
      name: _names[i],
      micState: i == 1
          ? RefractionVideoTileMicState.muted
          : RefractionVideoTileMicState.on,
      speaking: i == 2,
      handRaised: i == 3,
    ),
];

/// As wide as the page, as a block is on the web.
Widget _wide(Widget child) => SizedBox(width: double.infinity, child: child);

final Map<String, WidgetBuilder> examples = {
  'one': (context) => _wide(RefractionVideoGrid(participants: _people(1))),
  'four': (context) => _wide(RefractionVideoGrid(participants: _people(4))),
  'five': (context) => _wide(RefractionVideoGrid(participants: _people(5))),
  'nine': (context) => _wide(
    RefractionVideoGrid(
      participants: _people(8),
      layout: RefractionVideoGridLayout.grid,
    ),
  ),
  'speaker': (context) => _wide(
    RefractionVideoGrid(
      participants: _people(8),
      layout: RefractionVideoGridLayout.speaker,
      spotlightId: 'p1',
    ),
  ),
  'media': (context) => _wide(
    RefractionVideoGrid(
      participants: _people(3),
      renderMedia: (context, participant, region) =>
          const SizedBox.expand(child: ColoredBox(color: Color(0xFF2A6F97))),
    ),
  ),
  'empty': (context) => _wide(const RefractionVideoGrid(participants: [])),
  'right-to-left': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: _wide(RefractionVideoGrid(participants: _people(5))),
  ),
};
