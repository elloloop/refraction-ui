import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

List<RefractionDropdownEntry> _actions() => [
  RefractionDropdownGroup(
    label: 'Document',
    children: [
      RefractionDropdownItem(
        icon: const PlusIcon(),
        label: 'New copy',
        shortcut: 'Ctrl+D',
        onSelected: () {},
      ),
      RefractionDropdownItem(
        icon: const MailIcon(),
        label: 'Email',
        shortcut: 'Ctrl+E',
        onSelected: () {},
      ),
      const RefractionDropdownItem(label: 'Publish', disabled: true),
      RefractionDropdownItem(label: 'Rename', onSelected: () {}),
    ],
  ),
  const RefractionDropdownDivider(),
  RefractionDropdownItem(label: 'Delete', destructive: true, onSelected: () {}),
];

Widget _trigger(String name, {bool disabled = false}) => RefractionButton(
  variant: RefractionButtonVariant.outline,
  onPressed: disabled ? null : () {},
  child: Text(name),
);

Widget _menu(
  String name, {
  RefractionPlacementAlign align = RefractionPlacementAlign.start,
  bool disabled = false,
}) => RefractionDropdownMenu(
  semanticLabel: name,
  width: 224,
  align: align,
  trigger: _trigger(name, disabled: disabled),
  items: _actions(),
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
  Widget build(BuildContext context) => RefractionDropdownMenu(
    semanticLabel: 'View',
    width: 224,
    trigger: _trigger('View'),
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
      const RefractionDropdownDivider(),
      RefractionDropdownSubmenu(
        label: 'Export',
        inset: true,
        children: [
          RefractionDropdownItem(label: 'As text', onSelected: () {}),
          RefractionDropdownItem(label: 'As a picture', onSelected: () {}),
        ],
      ),
      RefractionDropdownItem(label: 'Print', inset: true, onSelected: () {}),
    ],
  );
}

final Map<String, WidgetBuilder> examples = {
  'actions': (_) => _menu('Actions'),
  'plain': (_) => RefractionDropdownMenu(
    semanticLabel: 'Move',
    trigger: _trigger('Move'),
    items: [
      for (final label in [
        'Up',
        'Down',
        'To the archive of finished work from earlier years',
      ])
        RefractionDropdownItem(label: label, onSelected: () {}),
    ],
  ),
  'choices': (_) => const _Choices(),
  'aligns': (_) => SizedBox(
    width: double.infinity,
    child: Column(
      spacing: 12,
      children: [
        _menu('Centre', align: RefractionPlacementAlign.center),
        _menu('End', align: RefractionPlacementAlign.end),
      ],
    ),
  ),
  'bottom': (_) => Padding(
    padding: const EdgeInsets.only(top: 640),
    child: _menu('Actions'),
  ),
  'disabled': (_) => _menu('Actions', disabled: true),
  'rtl': (_) => const Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: double.infinity,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: _Choices(),
      ),
    ),
  ),
};
