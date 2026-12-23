import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

final List<double> _samples = [
  for (var i = 0; i < 48; i++) 0.2 + 0.8 * math.sin(i * 0.7).abs(),
];

@widgetbook.UseCase(name: 'Playing', type: RefractionVoiceNote)
Widget defaultVoiceNote(BuildContext context) => const _Player();

@widgetbook.UseCase(name: 'Failed', type: RefractionVoiceNote)
Widget failedVoiceNote(BuildContext context) => RefractionVoiceNote(
  samples: _samples,
  status: RefractionVoiceNoteStatus.error,
  onPlay: () {},
  onPause: () {},
  onSeek: (_) {},
);

/// Stands in for the app's audio player: it keeps a place and plays nothing.
class _Player extends StatefulWidget {
  const _Player();

  @override
  State<_Player> createState() => _PlayerState();
}

class _PlayerState extends State<_Player> {
  var _status = RefractionVoiceNoteStatus.paused;
  var _position = const Duration(seconds: 12);

  @override
  Widget build(BuildContext context) => RefractionVoiceNote(
    samples: _samples,
    status: _status,
    position: _position,
    duration: const Duration(seconds: 45),
    onPlay: () => setState(() => _status = RefractionVoiceNoteStatus.playing),
    onPause: () => setState(() => _status = RefractionVoiceNoteStatus.paused),
    onSeek: (position) => setState(() => _position = position),
  );
}
