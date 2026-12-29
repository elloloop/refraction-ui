import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

const _account = [
  ('Account', 'Your name and your address.'),
  ('Password', 'Change your password here.'),
  ('Sessions', 'Where you are signed in.'),
];

const _team = [
  ('General', 'The name of the team.'),
  ('Members', 'Who is in the team.'),
  ('Billing', 'What the team pays for.'),
];

const _many = [
  'Overview',
  'Analytics',
  'Reports',
  'Notifications',
  'Integrations',
  'Permissions',
];

Widget _sections(
  List<(String, String)> sections, [
  Axis orientation = Axis.horizontal,
]) => RefractionTabs(
  orientation: orientation,
  tabs: [for (final (name, _) in sections) name],
  children: [for (final (_, text) in sections) Text(text)],
);

final Map<String, WidgetBuilder> examples = {
  'basic': (_) => _sections(_account),
  'icons': (_) => const RefractionTabs.items(
    items: [
      RefractionTabItem(
        label: 'Inbox',
        icon: MailIcon(),
        child: Text('Two new letters.'),
      ),
      RefractionTabItem(
        label: 'Drafts',
        icon: PlusIcon(),
        child: Text('Nothing begun.'),
      ),
      RefractionTabItem(label: 'Archive', enabled: false, child: Text('')),
      RefractionTabItem(label: 'Sent', child: Text('Nothing sent.')),
    ],
  ),
  'vertical': (_) => _sections(_team, Axis.vertical),
  'many': (_) => RefractionTabs(
    tabs: _many,
    children: [for (final name in _many) Text('The $name panel.')],
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: _sections(_account),
    ),
  ),
};
