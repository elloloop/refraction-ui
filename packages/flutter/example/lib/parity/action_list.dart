import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

void _nothing() {}

Widget _files() => const RefractionActionList(
  semanticLabel: 'Files',
  children: [
    RefractionActionListItem(
      title: Text('Quarterly report'),
      description: Text('Numbers for the first three months'),
      meta: Text('Edited by Ada Lovelace'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [Text('12 pages'), Text('2 May')],
      ),
      onPressed: _nothing,
    ),
    RefractionActionListItem(
      title: Text('Meeting notes'),
      description: Text('Decisions and owners'),
      trailing: Text('Today'),
      onPressed: _nothing,
    ),
    RefractionActionListItem(
      title: Text('Locked draft'),
      description: Text('Only its owner can open it'),
      trailing: Text('Locked'),
      onPressed: null,
    ),
    RefractionActionListItem(title: Text('Shared folder'), onPressed: _nothing),
  ],
);

final Map<String, WidgetBuilder> examples = {
  'files': (_) => _files(),
  'compact': (_) => const RefractionActionList(
    semanticLabel: 'Settings',
    children: [
      RefractionActionListItem(
        density: RefractionActionListDensity.compact,
        title: Text('Profile'),
        onPressed: _nothing,
      ),
      RefractionActionListItem(
        density: RefractionActionListDensity.compact,
        title: Text('Notifications'),
        description: Text('Email and phone'),
        trailing: Text('On'),
        onPressed: _nothing,
      ),
      RefractionActionListItem(
        density: RefractionActionListDensity.compact,
        title: Text('Billing'),
        href: '#billing',
      ),
    ],
  ),
  'card': (context) {
    final theme = RefractionTheme.of(context).data;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colors.card,
        borderRadius: BorderRadius.circular(theme.radiusMd),
        border: Border.all(color: theme.colors.border),
      ),
      // Corners do not pass down to what is in a box, so the list is told them.
      child: RefractionActionList(
        semanticLabel: 'Account',
        style: RefractionActionListStyle(
          borderRadius: BorderRadius.circular(theme.radiusMd),
        ),
        children: const [
          RefractionActionListItem(
            title: Text('Profile'),
            description: Text('Your name and picture'),
            onPressed: _nothing,
          ),
          RefractionActionListItem(
            title: Text('Security'),
            description: Text('Password and sessions'),
            href: '#security',
          ),
        ],
      ),
    );
  },
  'long': (_) => const RefractionActionList(
    semanticLabel: 'Long',
    children: [
      RefractionActionListItem(
        title: Text(
          'A very long title of a document that certainly does not fit on a single line of a phone',
        ),
        description: Text(
          'Its description is long as well, and runs on over several lines so that the trailing words stand beside all of it.',
        ),
        meta: Text('Last edited by Grace Hopper on a Tuesday afternoon'),
        trailing: Text('128 pages'),
        onPressed: _nothing,
      ),
      RefractionActionListItem(
        title: Text(
          'Averyveryveryveryveryveryveryveryveryveryveryveryverylongsinglewordthatmustbreak',
        ),
        onPressed: _nothing,
      ),
    ],
  ),
  'rtl': (_) =>
      Directionality(textDirection: TextDirection.rtl, child: _files()),
};
