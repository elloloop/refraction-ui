import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _shortcuts = [
  RefractionShortcutEntry(keys: ['Mod', 'K'], description: 'Search'),
  RefractionShortcutEntry(
    keys: ['Mod', 'B'],
    description: 'Bold',
    group: 'Editing',
  ),
  RefractionShortcutEntry(
    keys: ['Mod', 'Shift', 'Z'],
    description: 'Redo',
    group: 'Editing',
  ),
];

@widgetbook.UseCase(name: 'Default', type: RefractionShortcutsDialog)
Widget shortcutsDialog(BuildContext context) => RefractionShortcutsDialog(
  shortcuts: _shortcuts,
  includeRegistered: true,
  child: Builder(
    builder: (context) => RefractionButton(
      onPressed: () => RefractionShortcutsDialog.show(
        context,
        shortcuts: _shortcuts,
        includeRegistered: true,
        listOpenShortcut: true,
      ),
      child: const Text('Keyboard shortcuts'),
    ),
  ),
);
