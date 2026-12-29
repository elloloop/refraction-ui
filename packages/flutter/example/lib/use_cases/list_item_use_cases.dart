import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Conversations', type: RefractionListItem)
Widget defaultListItem(BuildContext context) => SizedBox(
  width: 360,
  child: RefractionListItemGroup(
    kind: RefractionListKind.navigation,
    semanticLabel: 'Conversations',
    children: [
      RefractionListItem(
        leading: const Icon(Icons.person_outline),
        title: const Text('Ada Lovelace'),
        subtitle: const Text('The notes on the engine are ready to read'),
        meta: const Text('09:41'),
        trailing: const RefractionBadge(child: Text('3')),
        emphasized: true,
        onTap: () {},
      ),
      RefractionListItem(
        leading: const Icon(Icons.group_outlined),
        title: const Text('Design review'),
        subtitle: const Text('Grace: see you there'),
        meta: const Text('Tuesday'),
        selected: true,
        action: RefractionListItemAction(
          icon: const Icon(Icons.more_horiz),
          label: 'More for Design review',
          onPressed: () {},
        ),
        onTap: () {},
      ),
      RefractionListItem(
        leading: const Icon(Icons.person_outline),
        title: const Text('Alan Turing'),
        subtitle: const Text('Thanks!'),
        meta: const Text('1 June'),
        onTap: () {},
      ),
    ],
  ),
);

@widgetbook.UseCase(name: 'Choices', type: RefractionListItemGroup)
Widget choiceListItems(BuildContext context) => const _Choices();

@widgetbook.UseCase(name: 'Links', type: RefractionListItem)
Widget linkListItems(BuildContext context) => SizedBox(
  width: 360,
  child: RefractionListItemGroup(
    semanticLabel: 'Settings',
    children: [
      for (final (title, subtitle) in const [
        ('Profile', 'Your name and picture'),
        ('Notifications', 'What reaches you, and when'),
        ('Billing', 'Plans and invoices'),
      ])
        RefractionListItem(
          title: Text(title),
          subtitle: Text(subtitle),
          selected: title == 'Profile',
          href: '/settings/${title.toLowerCase()}',
          onTap: () {},
        ),
    ],
  ),
);

@widgetbook.UseCase(name: 'More than one', type: RefractionListItemGroup)
Widget multiselectableListItems(BuildContext context) =>
    const _Choices(multiselectable: true);

class _Choices extends StatefulWidget {
  final bool multiselectable;

  const _Choices({this.multiselectable = false});

  @override
  State<_Choices> createState() => _ChoicesState();
}

class _ChoicesState extends State<_Choices> {
  static const _names = ['Ada Lovelace', 'Alan Turing', 'Grace Hopper'];
  final _chosen = {_names[1]};

  void _choose(String name) => setState(() {
    if (!widget.multiselectable) _chosen.clear();
    if (!_chosen.remove(name)) _chosen.add(name);
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 260,
    child: RefractionListItemGroup(
      kind: RefractionListKind.choice,
      multiselectable: widget.multiselectable,
      semanticLabel: 'People',
      children: [
        for (final name in _names)
          RefractionListItem(
            title: Text(name),
            density: RefractionListItemDensity.compact,
            selected: _chosen.contains(name),
            trailing: _chosen.contains(name)
                ? const Icon(Icons.check, size: 16)
                : null,
            onTap: () => _choose(name),
          ),
      ],
    ),
  );
}
