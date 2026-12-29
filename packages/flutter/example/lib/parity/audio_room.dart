import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _meeting = [
  RefractionAudioParticipant(id: 'a', name: 'Ada Lovelace', speaking: true),
  RefractionAudioParticipant(id: 'g', name: 'Grace Hopper', muted: true),
  RefractionAudioParticipant(
    id: 'k',
    name: 'Katherine Johnson',
    handRaised: true,
  ),
  RefractionAudioParticipant(
    id: 'm',
    name: 'Margaret Hamilton',
    muted: true,
    handRaised: true,
  ),
  RefractionAudioParticipant(id: 't', name: 'Alan Turing'),
];

const _names = [
  'Ada Lovelace',
  'Grace Hopper',
  'Alan Turing',
  'Edsger Dijkstra',
  'Barbara Liskov',
  'Donald Knuth',
  'Radia Perlman',
  'Tim Berners-Lee',
  'Hedy Lamarr',
  'Claude Shannon',
];

final _crowd = [
  for (final (i, name) in _names.indexed)
    RefractionAudioParticipant(
      id: '$i',
      name: name,
      speaking: i == 2,
      muted: i % 4 == 1,
      handRaised: i == 5,
    ),
];

const _long = [
  RefractionAudioParticipant(
    id: 'a',
    name: 'Augusta Ada King, Countess of Lovelace',
    speaking: true,
  ),
  RefractionAudioParticipant(
    id: 'w',
    name: 'Wolfeschlegelsteinhausenbergerdorff',
    muted: true,
  ),
  RefractionAudioParticipant(id: 'c', name: 'Cher'),
];

Widget _screen(List<RefractionAudioParticipant> people) =>
    SizedBox(height: 700, child: RefractionAudioRoom(participants: people));

final Map<String, WidgetBuilder> examples = {
  'meeting': (context) => _screen(_meeting),
  'one': (context) => _screen(const [
    RefractionAudioParticipant(
      id: 'a',
      name: 'Ada Lovelace',
      speaking: true,
      muted: true,
      handRaised: true,
    ),
  ]),
  'crowd': (context) => _screen(_crowd),
  'long': (context) => _screen(_long),
  'in-column': (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Before the room'),
      RefractionAudioRoom(participants: _meeting.sublist(0, 2)),
      const Text('After the room'),
    ],
  ),
  'rtl': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: _screen(_meeting),
  ),
};
