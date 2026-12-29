import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

const _people = [
  RefractionAvatar(
    fallbackText: 'Ada Lovelace',
    presence: RefractionPresenceStatus.online,
  ),
  RefractionAvatar(
    fallbackText: 'Grace Hopper',
    presence: RefractionPresenceStatus.away,
  ),
  RefractionAvatar(fallbackText: 'Alan Turing'),
  RefractionAvatar(
    fallbackText: 'Katherine Johnson',
    presence: RefractionPresenceStatus.busy,
  ),
  RefractionAvatar(fallbackText: 'Edsger Dijkstra'),
];
const _photo =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAIAAACQkWg2AAAAHUlEQVR42mOQSzlBEmIY1UATDR+2aJCERjXQRAMARpWLEPRSt3AAAAAASUVORK5CYII=';

Widget _column(List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: 16,
  children: children,
);

void _team(Path path) => path
  ..moveTo(4, 21)
  ..lineTo(4, 3)
  ..lineTo(14, 3)
  ..lineTo(14, 21)
  ..moveTo(14, 9)
  ..lineTo(20, 9)
  ..lineTo(20, 21)
  ..moveTo(2, 21)
  ..lineTo(22, 21);

class _Pressed extends StatefulWidget {
  const _Pressed();

  @override
  State<_Pressed> createState() => _PressedState();
}

class _PressedState extends State<_Pressed> {
  int _pressed = 0;

  @override
  Widget build(BuildContext context) => _column([
    RefractionAvatarGroup(
      semanticLabel: 'Guests',
      avatars: _people,
      max: 3,
      onOverflowPressed: (_) => setState(() => _pressed++),
    ),
    Text('Opened $_pressed times'),
  ]);
}

final Map<String, WidgetBuilder> examples = {
  'sizes': (_) => _column([
    for (final size in RefractionAvatarSize.values)
      RefractionAvatarGroup(sizeName: size, avatars: _people, max: 3),
  ]),
  'all': (_) => const RefractionAvatarGroup(avatars: _people),
  'mixed': (_) => _column(const [
    RefractionAvatarGroup(
      sizeName: RefractionAvatarSize.lg,
      max: 4,
      avatars: [
        RefractionAvatar(
          fallbackText: 'Ada Lovelace',
          imageUrl: _photo,
          presence: RefractionPresenceStatus.online,
        ),
        RefractionAvatar(
          fallbackText: 'Design team',
          shape: RefractionAvatarShape.square,
          icon: ParityIcon(_team),
        ),
        RefractionAvatar(
          fallbackText: 'Analytical Engines',
          shape: RefractionAvatarShape.square,
        ),
        RefractionAvatar(
          fallbackText: 'Alan Turing',
          imageUrl: 'data:image/png;base64,AAAA',
        ),
      ],
    ),
    RefractionAvatarGroup(
      max: 3,
      avatars: [
        RefractionAvatar(
          fallbackText: 'Ada Lovelace',
          presence: RefractionPresenceStatus.online,
        ),
        RefractionAvatar(
          fallbackText: 'Grace Hopper',
          presence: RefractionPresenceStatus.away,
        ),
      ],
    ),
  ]),
  'overflow': (_) => const _Pressed(),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: 340,
      child: _column(const [RefractionAvatarGroup(avatars: _people, max: 3)]),
    ),
  ),
};
