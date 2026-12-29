import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

const _sizes = RefractionAvatarSize.values;
const _photo =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAIAAACQkWg2AAAAHUlEQVR42mOQSzlBEmIY1UATDR+2aJCERjXQRAMARpWLEPRSt3AAAAAASUVORK5CYII=';

Widget _row(List<Widget> children) => Wrap(
  spacing: 12,
  runSpacing: 12,
  crossAxisAlignment: WrapCrossAlignment.center,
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

RefractionAvatar _person(
  String name, {
  RefractionAvatarSize? size,
  RefractionAvatarShape shape = RefractionAvatarShape.circle,
  RefractionPresenceStatus? presence,
  String? imageUrl,
  Widget? icon,
}) => RefractionAvatar(
  fallbackText: name,
  semanticLabel: name,
  sizeName: size,
  shape: shape,
  presence: presence,
  imageUrl: imageUrl,
  icon: icon,
);

final Map<String, WidgetBuilder> examples = {
  'sizes': (_) => _row([
    for (final size in _sizes) _person('Ada Lovelace', size: size),
    _person('Grace'),
    _person('Wilma Wong'),
  ]),
  'shapes': (_) => _row([
    for (final size in _sizes)
      _person(
        'Analytical Engines',
        size: size,
        shape: RefractionAvatarShape.square,
      ),
    _person(
      'Design team',
      shape: RefractionAvatarShape.square,
      icon: const ParityIcon(_team),
    ),
    _person(
      'Design team',
      size: RefractionAvatarSize.xl,
      icon: const ParityIcon(_team),
    ),
  ]),
  'presence': (_) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      _row([
        for (final status in const [
          RefractionPresenceStatus.online,
          RefractionPresenceStatus.away,
          RefractionPresenceStatus.busy,
          RefractionPresenceStatus.dnd,
          RefractionPresenceStatus.offline,
        ])
          _person('Ada Lovelace', presence: status),
      ]),
      _row([
        for (final size in _sizes)
          _person(
            'Grace Hopper',
            size: size,
            presence: RefractionPresenceStatus.online,
          ),
      ]),
      _row([
        for (final size in _sizes)
          _person(
            'Alan Turing',
            size: size,
            shape: RefractionAvatarShape.square,
            presence: RefractionPresenceStatus.busy,
          ),
      ]),
    ],
  ),
  'images': (_) => _row([
    for (final size in _sizes)
      _person('Ada Lovelace', size: size, imageUrl: _photo),
    _person(
      'Grace Hopper',
      shape: RefractionAvatarShape.square,
      presence: RefractionPresenceStatus.online,
      imageUrl: _photo,
    ),
    _person('Alan Turing', imageUrl: 'data:image/png;base64,AAAA'),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: 340,
      child: _row([
        _person('Ada Lovelace', presence: RefractionPresenceStatus.online),
        _person(
          'Grace Hopper',
          shape: RefractionAvatarShape.square,
          size: RefractionAvatarSize.lg,
          presence: RefractionPresenceStatus.away,
        ),
      ]),
    ),
  ),
};
