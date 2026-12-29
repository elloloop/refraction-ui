import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

class _Area extends StatelessWidget {
  const _Area();

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Container(
      width: 240,
      height: 96,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: theme.colors.border),
        borderRadius: BorderRadius.circular(theme.radiusSm),
      ),
      child: const Text(
        'Message',
        style: TextStyle(fontSize: 14, height: 20 / 14),
      ),
    );
  }
}

Widget _actions() => RefractionContextMenu(
  semanticLabel: 'Message actions',
  items: [
    RefractionContextMenuItem(
      icon: const PlusIcon(),
      label: 'Reply',
      shortcut: 'R',
      onSelected: () {},
    ),
    RefractionContextMenuItem(
      icon: const MailIcon(),
      label: 'Forward',
      shortcut: 'F',
      onSelected: () {},
    ),
    const RefractionContextMenuItem(label: 'Edit', disabled: true),
    RefractionDropdownSubmenu(
      label: 'Move to',
      children: [
        RefractionContextMenuItem(label: 'Archive', onSelected: () {}),
        RefractionContextMenuItem(label: 'Later', onSelected: () {}),
      ],
    ),
    const RefractionDropdownDivider(),
    RefractionContextMenuItem(
      label: 'Delete',
      destructive: true,
      onSelected: () {},
    ),
  ],
  child: const _Area(),
);

class _Choices extends StatefulWidget {
  const _Choices();

  @override
  State<_Choices> createState() => _ChoicesState();
}

class _ChoicesState extends State<_Choices> {
  bool _ruler = true;
  bool _comments = false;
  String _zoom = '100';

  @override
  Widget build(BuildContext context) => RefractionContextMenu(
    semanticLabel: 'View',
    items: [
      RefractionContextMenuCheckboxItem(
        label: 'Ruler',
        checked: _ruler,
        onChanged: (value) => setState(() => _ruler = value),
      ),
      RefractionContextMenuCheckboxItem(
        label: 'Comments',
        checked: _comments,
        onChanged: (value) => setState(() => _comments = value),
      ),
      const RefractionDropdownDivider(),
      RefractionDropdownGroup(
        label: 'Zoom',
        inset: true,
        children: [
          for (final (value, label) in [('100', 'Whole page'), ('50', 'Half')])
            RefractionContextMenuRadioItem<String>(
              label: label,
              value: value,
              groupValue: _zoom,
              onChanged: (value) => setState(() => _zoom = value),
            ),
        ],
      ),
    ],
    child: const _Area(),
  );
}

final Map<String, WidgetBuilder> examples = {
  'actions': (_) => _actions(),
  'choices': (_) => const _Choices(),
  'corner': (_) => Padding(
    padding: const EdgeInsets.only(top: 640),
    child: Align(alignment: Alignment.topRight, child: _actions()),
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: double.infinity,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: _actions(),
      ),
    ),
  ),
};
