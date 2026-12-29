import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

void _none() {}
void _pick(RefractionDeviceKind kind, String id) {}

const _cameras = [
  RefractionMediaDeviceOption(id: 'c1', label: 'Built-in camera'),
  RefractionMediaDeviceOption(id: 'c2', label: 'Desk camera'),
];
const _microphones = [
  RefractionMediaDeviceOption(id: 'm1', label: 'Built-in microphone'),
  RefractionMediaDeviceOption(
    id: 'm2',
    label:
        'Headset with a very long name that does not fit in the field at all',
  ),
];
const _speakers = [
  RefractionMediaDeviceOption(id: 's1', label: 'Built-in speakers'),
  RefractionMediaDeviceOption(id: 's2', label: 'Headphones'),
];

final Map<String, WidgetBuilder> examples = {
  'ready': (context) => const RefractionPreCallLobby(
    cameraOn: true,
    micOn: true,
    onToggleCamera: _none,
    onToggleMic: _none,
    onJoin: _none,
    onDeviceChange: _pick,
    micLevel: 0.6,
    cameras: _cameras,
    microphones: _microphones,
    speakers: _speakers,
    selectedCamera: 'c1',
    selectedMicrophone: 'm2',
    selectedSpeaker: 's1',
  ),
  'off': (context) => const RefractionPreCallLobby(
    cameraOn: false,
    micOn: false,
    onToggleCamera: _none,
    onToggleMic: _none,
    onJoin: _none,
    onDeviceChange: _pick,
  ),
  'loud': (context) => const RefractionPreCallLobby(
    cameraOn: true,
    micOn: true,
    onToggleCamera: _none,
    onToggleMic: _none,
    onJoin: _none,
    onDeviceChange: _pick,
    micLevel: 1,
    cameras: _cameras,
    microphones: _microphones,
    joinLabel: 'Join the design review',
  ),
  'preview': (context) => const RefractionPreCallLobby(
    cameraOn: true,
    micOn: true,
    onToggleCamera: _none,
    onToggleMic: _none,
    onJoin: _none,
    onDeviceChange: _pick,
    micLevel: 0.2,
    previewSlot: ColoredBox(
      color: Color(0xFF64748B),
      child: Center(
        child: Text('Your picture', style: TextStyle(color: Colors.white)),
      ),
    ),
  ),
  'rtl': (context) => const Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionPreCallLobby(
      cameraOn: false,
      micOn: true,
      onToggleCamera: _none,
      onToggleMic: _none,
      onJoin: _none,
      onDeviceChange: _pick,
      micLevel: 0.5,
      microphones: _microphones,
      selectedMicrophone: 'm1',
    ),
  ),
};
