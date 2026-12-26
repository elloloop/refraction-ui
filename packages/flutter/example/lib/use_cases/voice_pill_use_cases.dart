import 'package:flutter/material.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:refraction_ui/refraction_ui.dart';

@widgetbook.UseCase(name: 'Default AI', type: RefractionVoicePill)
Widget defaultVoicePill(BuildContext context) {
  return const RefractionVoicePill(
    label: 'Listening...',
    sub: 'AI Voice',
    intensity: 0.5,
    speaker: RefractionVoicePillSpeaker.ai,
    position: RefractionVoicePillPosition.inline,
  );
}

@widgetbook.UseCase(name: 'User Muted', type: RefractionVoicePill)
Widget userMutedVoicePill(BuildContext context) {
  return const RefractionVoicePill(
    label: 'Muted',
    speaker: RefractionVoicePillSpeaker.user,
    muted: true,
    position: RefractionVoicePillPosition.inline,
  );
}

@widgetbook.UseCase(name: 'With a mute button', type: RefractionVoicePill)
Widget muteableVoicePill(BuildContext context) => const _MuteablePill();

class _MuteablePill extends StatefulWidget {
  const _MuteablePill();

  @override
  State<_MuteablePill> createState() => _MuteablePillState();
}

class _MuteablePillState extends State<_MuteablePill> {
  bool _muted = false;

  @override
  Widget build(BuildContext context) => RefractionVoicePill(
    speaker: RefractionVoicePillSpeaker.custom,
    customSpeakerLabel: 'Mary Jane Watson',
    label: 'Mary Jane',
    sub: _muted ? 'Muted' : 'Speaking',
    intensity: 0.6,
    muted: _muted,
    onToggleMute: () => setState(() => _muted = !_muted),
    position: RefractionVoicePillPosition.inline,
  );
}
