import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Conversations', type: RefractionListItem)
Widget defaultListItem(BuildContext context) => SizedBox(
  width: 360,
  child: RefractionListItemGroup(
    kind: RefractionListKind.navigation,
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
        action: RefractionIconButton(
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

class _Choices extends StatefulWidget {
  const _Choices();

  @override
  State<_Choices> createState() => _ChoicesState();
}

class _ChoicesState extends State<_Choices> {
  static const _names = ['Ada Lovelace', 'Alan Turing', 'Grace Hopper'];
  String _chosen = _names[1];

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 260,
    child: RefractionListItemGroup(
      kind: RefractionListKind.choice,
      children: [
        for (final name in _names)
          RefractionListItem(
            title: Text(name),
            density: RefractionListItemDensity.compact,
            selected: name == _chosen,
            trailing: name == _chosen
                ? const Icon(Icons.check, size: 16)
                : null,
            onTap: () => setState(() => _chosen = name),
          ),
      ],
    ),
  );
}
