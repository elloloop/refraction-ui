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

/// In every state, from right to left, narrow, and with long words.
@widgetbook.UseCase(name: 'Everything', type: RefractionVoiceNote)
Widget everythingVoiceNote(BuildContext context) => SingleChildScrollView(
  padding: const EdgeInsets.all(16),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      for (final status in RefractionVoiceNoteStatus.values)
        RefractionVoiceNote(
          samples: _samples,
          status: status,
          position: switch (status) {
            RefractionVoiceNoteStatus.idle ||
            RefractionVoiceNoteStatus.loading => Duration.zero,
            RefractionVoiceNoteStatus.ended => const Duration(seconds: 45),
            _ => const Duration(seconds: 12),
          },
          duration: const Duration(seconds: 45),
          onPlay: () {},
          onPause: () {},
          onSeek: (_) {},
        ),
      const Directionality(
        textDirection: TextDirection.rtl,
        child: _Player(initialPlaybackRate: 1.5),
      ),
      const SizedBox(width: 224, child: _Player()),
      SizedBox(
        width: 224,
        child: RefractionVoiceNote(
          samples: const [],
          status: RefractionVoiceNoteStatus.error,
          labels: const RefractionVoiceNoteLabels(
            error:
                'This voice note was recorded in a format that this phone '
                'cannot play',
          ),
          onPlay: () {},
          onPause: () {},
          onSeek: (_) {},
        ),
      ),
    ],
  ),
);

/// A brand's own look, from the style alone.
@widgetbook.UseCase(name: 'Branded', type: RefractionVoiceNote)
Widget brandedVoiceNote(BuildContext context) {
  final colors = RefractionTheme.of(context).colors;
  return _Player(
    style: RefractionVoiceNoteStyle(
      background: colors.foreground,
      foreground: colors.background,
      timeColor: colors.background,
      playedColor: colors.background,
      unplayedColor: colors.background.withValues(alpha: 0.4),
      playheadColor: Colors.transparent,
      borderWidth: 0,
      borderRadius: BorderRadius.circular(999),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
  );
}

/// Stands in for the app's audio player: it keeps a place and plays nothing.
class _Player extends StatefulWidget {
  final double initialPlaybackRate;
  final RefractionVoiceNoteStyle? style;

  const _Player({this.initialPlaybackRate = 1, this.style});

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
    initialPlaybackRate: widget.initialPlaybackRate,
    style: widget.style,
  );
}
