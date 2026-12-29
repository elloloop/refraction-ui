import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

void _nothing() {}

final _leading = IconTheme.merge(
  data: IconThemeData(size: 20),
  child: MailIcon(),
);

Widget _archive(String title) => RefractionListItemAction(
  icon: const PlusIcon(),
  label: 'Archive $title',
  onPressed: _nothing,
);

Widget _inbox() => RefractionListItemGroup(
  semanticLabel: 'Inbox',
  children: [
    RefractionListItem(
      title: const Text('Design review'),
      subtitle: const Text('Ada Lovelace shared the new drawings'),
      meta: const Text('09:41'),
      leading: _leading,
      action: _archive('Design review'),
      selected: true,
      onTap: _nothing,
    ),
    RefractionListItem(
      title: const Text('Release notes'),
      subtitle: const Text('Grace Hopper left two comments'),
      meta: const Text('Mon'),
      leading: _leading,
      action: _archive('Release notes'),
      emphasized: true,
      trailing: const Text('3'),
      onTap: _nothing,
    ),
    const RefractionListItem(
      title: Text('Weekly plan'),
      subtitle: Text('Nothing to do here'),
      trailing: Text('12 files'),
      onTap: _nothing,
    ),
    const RefractionListItem(
      title: Text('A row that only shows'),
      meta: Text('2 May'),
    ),
  ],
);

class _Choice extends StatefulWidget {
  const _Choice();

  @override
  State<_Choice> createState() => _ChoiceState();
}

class _ChoiceState extends State<_Choice> {
  String chosen = 'Ada Lovelace';

  @override
  Widget build(BuildContext context) => RefractionListItemGroup(
    kind: RefractionListKind.choice,
    semanticLabel: 'Reviewer',
    children: [
      for (final name in const ['Ada Lovelace', 'Grace Hopper', 'Alan Turing'])
        RefractionListItem(
          title: Text(name),
          subtitle: const Text('Available'),
          selected: chosen == name,
          onTap: () => setState(() => chosen = name),
        ),
    ],
  );
}

final Map<String, WidgetBuilder> examples = {
  'inbox': (_) => _inbox(),
  'compact': (_) => RefractionListItemGroup(
    semanticLabel: 'Folders',
    children: [
      RefractionListItem(
        density: RefractionListItemDensity.compact,
        title: Text('All files'),
        meta: Text('128'),
        leading: _leading,
        selected: true,
        onTap: _nothing,
      ),
      RefractionListItem(
        density: RefractionListItemDensity.compact,
        title: Text('Shared with me'),
        meta: Text('14'),
        leading: _leading,
        onTap: _nothing,
      ),
      RefractionListItem(
        density: RefractionListItemDensity.compact,
        title: const Text('Archive'),
        subtitle: const Text('Older than a year'),
        leading: _leading,
        action: _archive('Archive'),
        onTap: _nothing,
      ),
    ],
  ),
  'choice': (_) => const _Choice(),
  'long': (_) => RefractionListItemGroup(
    semanticLabel: 'Long',
    children: [
      RefractionListItem(
        title: const Text(
          'A very long subject line that cannot possibly fit on one line of a phone screen',
        ),
        subtitle: const Text(
          'And a preview of the message which is also much longer than the room that is left for it',
        ),
        meta: const Text('Yesterday'),
        leading: _leading,
        trailing: const Text('24 replies'),
        action: _archive('long message'),
        onTap: _nothing,
      ),
    ],
  ),
  'rtl': (_) =>
      Directionality(textDirection: TextDirection.rtl, child: _inbox()),
};
