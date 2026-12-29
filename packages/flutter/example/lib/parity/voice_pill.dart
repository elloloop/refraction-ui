import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _inline = RefractionVoicePillPosition.inline;

Widget _column(List<Widget> children, {double width = 360}) => SizedBox(
  width: width,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: children,
  ),
);

/// The whole screen, over the padding of the page: a floating pill lies on it.
Widget _screen(Widget child) => Builder(
  builder: (context) {
    final screen = MediaQuery.sizeOf(context);
    return SizedBox(
      width: screen.width - 48,
      height: screen.height - 48,
      child: OverflowBox(
        maxWidth: screen.width,
        maxHeight: screen.height,
        child: SizedBox(
          width: screen.width,
          height: screen.height,
          child: child,
        ),
      ),
    );
  },
);

class _Muting extends StatefulWidget {
  const _Muting();

  @override
  State<_Muting> createState() => _MutingState();
}

class _MutingState extends State<_Muting> {
  bool _muted = false;

  @override
  Widget build(BuildContext context) => RefractionVoicePill(
    position: _inline,
    speaker: RefractionVoicePillSpeaker.ai,
    label: 'Speaking',
    sub: 'Tap to mute',
    muted: _muted,
    onToggleMute: () => setState(() => _muted = !_muted),
  );
}

final Map<String, WidgetBuilder> examples = {
  'speakers': (context) => _column(const [
    RefractionVoicePill(
      position: _inline,
      speaker: RefractionVoicePillSpeaker.ai,
      label: 'Listening',
    ),
    RefractionVoicePill(
      position: _inline,
      speaker: RefractionVoicePillSpeaker.user,
      label: 'Speaking',
    ),
    RefractionVoicePill(
      position: _inline,
      speaker: RefractionVoicePillSpeaker.custom,
      customSpeakerLabel: 'Ada Lovelace',
      label: 'Waiting',
    ),
    RefractionVoicePill(position: _inline, label: 'No speaker named'),
  ]),
  'details': (context) => _column([
    const RefractionVoicePill(
      position: _inline,
      speaker: RefractionVoicePillSpeaker.ai,
      label: 'Speaking',
      sub: 'Answering your question',
    ),
    const RefractionVoicePill(
      position: _inline,
      speaker: RefractionVoicePillSpeaker.user,
      label: 'Muted',
      sub: 'Nobody can hear you',
      muted: true,
    ),
    RefractionVoicePill(
      position: _inline,
      speaker: RefractionVoicePillSpeaker.user,
      label: 'Muted',
      muted: true,
      onToggleMute: () {},
    ),
  ]),
  'mute': (context) => _column(const [_Muting()]),
  'intensity': (context) => _column(const [
    RefractionVoicePill(
      position: _inline,
      speaker: RefractionVoicePillSpeaker.ai,
      label: 'Quiet',
      intensity: 0.2,
    ),
    RefractionVoicePill(
      position: _inline,
      speaker: RefractionVoicePillSpeaker.user,
      label: 'Loud',
      intensity: 1,
    ),
    RefractionVoicePill(
      position: _inline,
      speaker: RefractionVoicePillSpeaker.custom,
      customSpeakerLabel: 'Grace Hopper',
      label: 'Middle',
      intensity: 0.6,
    ),
  ]),
  'long': (context) => _column([
    RefractionVoicePill(
      position: _inline,
      speaker: RefractionVoicePillSpeaker.ai,
      label: 'Speaking about a very long subject that will not fit in one line',
      sub:
          'And a second line that also goes on and on until it has to be cut off',
      onToggleMute: () {},
    ),
  ], width: 320),
  'avatar': (context) => _column(const [
    RefractionVoicePill(
      position: _inline,
      speaker: RefractionVoicePillSpeaker.custom,
      customSpeakerLabel: 'Ada Lovelace',
      label: 'Speaking',
      avatar: Text('★'),
    ),
  ]),
  'floating': (context) => _screen(
    RefractionVoicePill(
      speaker: RefractionVoicePillSpeaker.ai,
      label: 'Listening',
      onToggleMute: () {},
    ),
  ),
  'floating-corner': (context) => _screen(
    const RefractionVoicePill(
      position: RefractionVoicePillPosition.topEnd,
      speaker: RefractionVoicePillSpeaker.user,
      label: 'Speaking',
    ),
  ),
  'right-to-left': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([
      RefractionVoicePill(
        position: _inline,
        speaker: RefractionVoicePillSpeaker.ai,
        label: 'Speaking',
        sub: 'Answering',
        onToggleMute: () {},
      ),
      const RefractionVoicePill(
        position: _inline,
        speaker: RefractionVoicePillSpeaker.user,
        label: 'Listening',
      ),
    ]),
  ),
};
