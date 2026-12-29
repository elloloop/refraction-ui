import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _list = [
  RefractionShortcutEntry(
    keys: ['Mod', 'K'],
    description: 'Search',
    group: 'General',
  ),
  RefractionShortcutEntry(
    keys: ['Mod', 'S'],
    description: 'Save',
    group: 'General',
  ),
  RefractionShortcutEntry(
    keys: ['Mod', 'Z'],
    description: 'Undo',
    group: 'Editing',
  ),
  RefractionShortcutEntry(
    keys: ['Mod', 'Y'],
    description: 'Redo',
    group: 'Editing',
  ),
  RefractionShortcutEntry(
    keys: ['Mod', 'Shift', 'Z'],
    description: 'Redo',
    group: 'Editing',
  ),
  RefractionShortcutEntry(keys: ['Escape'], description: 'Close'),
];

final _many = [
  const RefractionShortcutEntry(
    keys: ['Mod', 'Alt', 'Shift', 'P'],
    description:
        'Open the notes on the analytical engine, with every table and the whole of the second pass',
    group: 'Zeta',
  ),
  for (final (key, name) in const [
    ('1', 'Item 10'),
    ('2', 'Item 2'),
    ('3', 'Éclair'),
    ('4', 'apple'),
    ('5', 'Zebra'),
  ])
    RefractionShortcutEntry(
      keys: ['Mod', key],
      description: name,
      group: 'Order',
    ),
  for (var i = 1; i <= 12; i++)
    RefractionShortcutEntry(
      keys: ['Alt', 'F$i'],
      description: 'Panel $i',
      group: 'Panels',
    ),
];

Widget _dialog(
  List<RefractionShortcutEntry> shortcuts, {
  bool openShortcut = true,
}) => RefractionShortcutsDialog(
  shortcuts: shortcuts,
  openShortcut: openShortcut,
  child: Builder(
    builder: (context) => RefractionButton(
      variant: RefractionButtonVariant.outline,
      onPressed: () => RefractionShortcutsDialog.show(
        context,
        shortcuts: shortcuts,
        listOpenShortcut: openShortcut,
      ),
      child: const Text('Shortcuts'),
    ),
  ),
);

final Map<String, WidgetBuilder> examples = {
  'list': (context) => _dialog(_list),
  'many': (context) => _dialog(_many),
  'empty': (context) => _dialog(const [], openShortcut: false),
};
