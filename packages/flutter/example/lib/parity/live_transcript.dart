import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _talk = [
  RefractionTranscriptEntry(
    id: '1',
    speaker: 'Ada Lovelace',
    side: RefractionTranscriptSide.me,
    timestamp: '10:00',
    text: 'Shall we start with the engine?',
  ),
  RefractionTranscriptEntry(
    id: '2',
    speaker: 'Ada Lovelace',
    side: RefractionTranscriptSide.me,
    timestamp: '10:00',
    text: 'I have the notes here.',
  ),
  RefractionTranscriptEntry(
    id: '3',
    speaker: 'Grace Hopper',
    side: RefractionTranscriptSide.them,
    timestamp: '10:01',
    speakerColor: Color(0xFF0F766E),
    text:
        'Yes. The compiler is ready, and it turns the whole program into machine words without anybody doing it by hand.',
  ),
  RefractionTranscriptEntry(
    id: '4',
    speaker: 'Alan Turing',
    timestamp: '10:02',
    text: 'A line with no side at all.',
  ),
  RefractionTranscriptEntry(
    id: '5',
    speaker: 'Grace Hopper',
    side: RefractionTranscriptSide.them,
    interim: true,
    text: 'And one more thing about',
  ),
];

final _many = [
  for (var i = 0; i < 30; i++)
    RefractionTranscriptEntry(
      id: '$i',
      speaker: i % 4 < 2 ? 'Ada Lovelace' : 'Grace Hopper',
      text: 'Line number ${i + 1} of the meeting.',
    ),
];

final Map<String, WidgetBuilder> examples = {
  'talk': (context) => const RefractionLiveTranscript(entries: _talk),
  'compact': (context) =>
      const RefractionLiveTranscript(compact: true, entries: _talk),
  'scroll': (context) => SizedBox(
    height: 320,
    child: RefractionLiveTranscript(autoFollow: true, entries: _many),
  ),
  'still': (context) =>
      SizedBox(height: 320, child: RefractionLiveTranscript(entries: _many)),
  'empty': (context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Before'),
      RefractionLiveTranscript(entries: []),
      Text('After'),
    ],
  ),
  'rtl': (context) => const Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionLiveTranscript(entries: _talk),
  ),
};
