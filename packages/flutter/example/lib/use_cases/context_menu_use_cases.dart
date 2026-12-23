import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'On a file', type: RefractionContextMenu)
Widget defaultContextMenu(BuildContext context) => const _FileMenu();

class _FileMenu extends StatefulWidget {
  const _FileMenu();

  @override
  State<_FileMenu> createState() => _FileMenuState();
}

class _FileMenuState extends State<_FileMenu> {
  bool _hidden = false;
  String _sort = 'name';

  @override
  Widget build(BuildContext context) => RefractionContextMenu(
    items: [
      RefractionContextMenuItem(
        label: 'Rename',
        icon: const Icon(Icons.edit_outlined),
        onSelected: () {},
      ),
      RefractionContextMenuItem(
        label: 'Delete',
        icon: const Icon(Icons.delete_outline),
        destructive: true,
        onSelected: () {},
      ),
      const RefractionDropdownDivider(),
      RefractionContextMenuCheckboxItem(
        label: 'Show hidden files',
        checked: _hidden,
        onChanged: (value) => setState(() => _hidden = value),
      ),
      const RefractionDropdownDivider(),
      for (final (value, label) in [('name', 'By name'), ('date', 'By date')])
        RefractionContextMenuRadioItem<String>(
          label: label,
          value: value,
          groupValue: _sort,
          onChanged: (value) => setState(() => _sort = value),
        ),
    ],
    child: const SizedBox(
      width: 280,
      height: 120,
      child: Center(child: Text('Right click or long press here')),
    ),
  );
}
