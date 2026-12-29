import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

void _nothing() {}

void _arrow(Path path) => path
  ..moveTo(19, 12)
  ..lineTo(5, 12)
  ..moveTo(11, 6)
  ..lineTo(5, 12)
  ..lineTo(11, 18);

const _back = RefractionIconButton(
  label: 'Back',
  icon: ParityIcon(_arrow),
  onPressed: _nothing,
);
const _actions = <Widget>[
  RefractionIconButton(label: 'Call', icon: MailIcon(), onPressed: _nothing),
  RefractionIconButton(label: 'Add', icon: PlusIcon(), onPressed: _nothing),
];
const _avatar = RefractionAvatar(fallbackText: 'AL', size: 32);

const _full = RefractionPaneHeader(
  leading: _back,
  avatar: _avatar,
  title: Text('Ada Lovelace'),
  subtitle: Text('Online'),
  onTitlePressed: _nothing,
  titleHint: 'Show contact details',
  actions: _actions,
);

final Map<String, WidgetBuilder> examples = {
  'full': (context) => _full,
  'title-only': (context) =>
      const RefractionPaneHeader(title: Text('Messages')),
  'with-subtitle': (context) => const RefractionPaneHeader(
    title: Text('Design review'),
    subtitle: Text('12 members'),
    actions: _actions,
  ),
  'long': (context) => const RefractionPaneHeader(
    leading: _back,
    avatar: _avatar,
    title: Text(
      'Ada Lovelace, Grace Hopper, Alan Turing and everyone else in the group',
    ),
    subtitle: Text(
      'Ada is writing a very long answer about the analytical engine and its many uses',
    ),
    actions: _actions,
  ),
  'tall': (context) => const RefractionPaneHeader(
    title: Text('Ada Lovelace'),
    subtitle: Text('Online'),
    height: 80,
    avatar: _avatar,
  ),
  'button-without-leading': (context) => const RefractionPaneHeader(
    title: Text('Design review'),
    subtitle: Text('12 members'),
    onTitlePressed: _nothing,
  ),
  'rtl': (context) =>
      const Directionality(textDirection: TextDirection.rtl, child: _full),
};
