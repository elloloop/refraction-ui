import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

final List<RefractionTranscriptEntry> _demoTranscript = [
  const RefractionTranscriptEntry(
    id: '1',
    speaker: 'Sarah Connor',
    text: 'Hello everyone, let\'s get started.',
    timestamp: '10:00 AM',
    speakerColor: Colors.blue,
  ),
  const RefractionTranscriptEntry(
    id: '2',
    speaker: 'Sarah Connor',
    text: 'Did we resolve the latency issue in the video grid component?',
    timestamp: '10:01 AM',
    speakerColor: Colors.blue,
  ),
  const RefractionTranscriptEntry(
    id: '3',
    speaker: 'John Doe',
    text: 'Yes, we optimized the sliver layout constraints.',
    timestamp: '10:02 AM',
    speakerColor: Colors.green,
  ),
];

@widgetbook.UseCase(name: 'Default', type: RefractionLiveTranscript)
Widget liveTranscriptDefaultUseCase(BuildContext context) {
  return RefractionLiveTranscript(
    entries: _demoTranscript,
  );
}

@widgetbook.UseCase(name: 'Compact', type: RefractionLiveTranscript)
Widget liveTranscriptCompactUseCase(BuildContext context) {
  return RefractionLiveTranscript(
    entries: _demoTranscript,
    compact: true,
  );
}

const _call = [
  RefractionTranscriptEntry(
    id: '1',
    speaker: 'Sam',
    side: RefractionTranscriptSide.them,
    text: 'Thanks for making the time today.',
    timestamp: '0:00',
  ),
  RefractionTranscriptEntry(
    id: '2',
    speaker: 'You',
    side: RefractionTranscriptSide.me,
    text: 'Happy to. Shall we start with the timeline?',
    timestamp: '0:03',
  ),
  RefractionTranscriptEntry(
    id: '3',
    speaker: 'Sam',
    side: RefractionTranscriptSide.them,
    text: 'Yes. The first draft is nearly done.',
    timestamp: '0:07',
  ),
];

@widgetbook.UseCase(name: 'Me and them', type: RefractionLiveTranscript)
Widget liveTranscriptSidesUseCase(BuildContext context) {
  return const RefractionLiveTranscript(
    entries: [
      ..._call,
      RefractionTranscriptEntry(
        id: '4',
        speaker: 'Sam',
        side: RefractionTranscriptSide.them,
        text: 'I can share it by',
        interim: true,
      ),
    ],
  );
}

@widgetbook.UseCase(name: 'Auto-follow', type: RefractionLiveTranscript)
Widget liveTranscriptAutoFollowUseCase(BuildContext context) {
  return const _LiveCall();
}

/// A call whose recogniser hears a little more with each press.
class _LiveCall extends StatefulWidget {
  const _LiveCall();

  @override
  State<_LiveCall> createState() => _LiveCallState();
}

class _LiveCallState extends State<_LiveCall> {
  static const _heard = ['Who', 'Who reviews', 'Who reviews it first?'];

  List<RefractionTranscriptEntry> _entries = _call;
  int _results = 0;

  void _next() => setState(() {
        final part = _results % _heard.length;
        final line = _results++ ~/ _heard.length;
        final me = line.isEven;
        _entries = applyTranscriptUpdate(
          _entries,
          RefractionTranscriptEntry(
            id: 'heard-$line',
            speaker: me ? 'You' : 'Sam',
            side: me
                ? RefractionTranscriptSide.me
                : RefractionTranscriptSide.them,
            text: _heard[part],
            interim: part < _heard.length - 1,
          ),
        );
      });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          SizedBox(
            width: 420,
            height: 260,
            child: RefractionCard(
              padding: EdgeInsets.zero,
              child: RefractionLiveTranscript(
                entries: _entries,
                autoFollow: true,
              ),
            ),
          ),
          RefractionButton(
            size: RefractionButtonSize.sm,
            onPressed: _next,
            child: const Text('Next result'),
          ),
        ],
      ),
    );
  }
}
