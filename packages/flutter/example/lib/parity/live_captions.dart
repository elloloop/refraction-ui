import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _cues = [
  RefractionCaptionCue(
    id: '1',
    speaker: 'Ada Lovelace',
    text: 'Shall we start with the engine?',
  ),
  RefractionCaptionCue(
    id: '2',
    speaker: 'Grace Hopper',
    text: 'Yes, the compiler is ready.',
  ),
  RefractionCaptionCue(
    id: '3',
    speaker: 'Alan Turing',
    text: 'I will take notes while',
    isFinal: false,
  ),
];

final Map<String, WidgetBuilder> examples = {
  'talk': (context) => const RefractionLiveCaptions(cues: _cues),
  'three': (context) => const RefractionLiveCaptions(cues: _cues, maxLines: 3),
  'long': (context) => const RefractionLiveCaptions(
    cues: [
      RefractionCaptionCue(
        id: '1',
        speaker: 'Augusta Ada King, Countess of Lovelace',
        text:
            'The analytical engine weaves algebraical patterns just as the loom weaves flowers and leaves, and it might act upon other things besides number.',
      ),
      RefractionCaptionCue(
        id: '2',
        text:
            'Antidisestablishmentarianism-pneumonoultramicroscopicsilicovolcanoconiosis-supercalifragilisticexpialidocious',
      ),
    ],
  ),
  'over': (context) => const SizedBox(
    height: 260,
    child: ColoredBox(
      color: Color(0xFF64748B),
      child: Stack(
        children: [
          RefractionLiveCaptions(
            cues: _cues,
            position: RefractionLiveCaptionsPosition.absolutePosition,
          ),
        ],
      ),
    ),
  ),
  'empty': (context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Before'),
      RefractionLiveCaptions(cues: []),
      Text('After'),
    ],
  ),
  'rtl': (context) => const Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionLiveCaptions(cues: _cues),
  ),
};
