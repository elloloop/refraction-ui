import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

final _samples = List.generate(60, (i) => ((i * 37 + 11) % 100) / 100);

/// A note with the state an app keeps for it: what plays and where it is.
class _Note extends StatefulWidget {
  const _Note({
    this.samples,
    this.status = RefractionVoiceNoteStatus.idle,
    this.initialRate = 1,
    this.rates,
    this.labels = const RefractionVoiceNoteLabels(),
  });

  final List<double>? samples;
  final RefractionVoiceNoteStatus status;
  final double initialRate;
  final List<double>? rates;
  final RefractionVoiceNoteLabels labels;

  @override
  State<_Note> createState() => _NoteState();
}

class _NoteState extends State<_Note> {
  late RefractionVoiceNoteStatus _status = widget.status;
  Duration _position = Duration.zero;

  @override
  Widget build(BuildContext context) => RefractionVoiceNote(
    samples: widget.samples ?? _samples,
    duration: const Duration(seconds: 45),
    status: _status,
    position: _position,
    initialPlaybackRate: widget.initialRate,
    playbackRates: widget.rates ?? const [1, 1.5, 2],
    labels: widget.labels,
    onPlay: () => setState(() => _status = RefractionVoiceNoteStatus.playing),
    onPause: () => setState(() => _status = RefractionVoiceNoteStatus.paused),
    onSeek: (position) => setState(() => _position = position),
  );
}

Widget _width(Widget child, [double size = 360]) =>
    SizedBox(width: size, child: child);

final Map<String, WidgetBuilder> examples = {
  'idle': (context) => _width(const _Note()),
  'no-samples': (context) => _width(const _Note(samples: [])),
  'speed': (context) => _width(const _Note(initialRate: 2)),
  'loading': (context) =>
      _width(const _Note(status: RefractionVoiceNoteStatus.loading)),
  'error': (context) =>
      _width(const _Note(status: RefractionVoiceNoteStatus.error)),
  'words': (context) => _width(
    const _Note(
      rates: [0.75, 1.25],
      initialRate: 0.75,
      labels: RefractionVoiceNoteLabels(
        play: 'Abspielen',
        seek: 'Suchen',
        group: 'Sprachnachricht',
      ),
    ),
  ),
  'narrow': (context) => _width(const _Note(), 200),
  'right-to-left': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: _width(const _Note()),
  ),
};
