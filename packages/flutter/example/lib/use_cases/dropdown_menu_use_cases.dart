import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

List<RefractionDropdownEntry> _actions() => [
  RefractionDropdownItem(
    icon: const Icon(Icons.edit_outlined),
    label: 'Rename',
    shortcut: 'F2',
    onSelected: () {},
  ),
  RefractionDropdownSubmenu(
    label: 'Move to',
    inset: true,
    children: [
      for (final folder in ['Archive', 'Drafts', 'Shared'])
        RefractionDropdownItem(label: folder, onSelected: () {}),
    ],
  ),
  const RefractionDropdownItem(label: 'Publish', inset: true, disabled: true),
  const RefractionDropdownDivider(),
  RefractionDropdownItem(
    icon: const Icon(Icons.delete_outline),
    label: 'Delete',
    destructive: true,
    onSelected: () {},
  ),
];

@widgetbook.UseCase(name: 'Actions', type: RefractionDropdownMenu)
Widget actionsDropdownMenu(BuildContext context) => RefractionDropdownMenu(
  trigger: RefractionButton(
    variant: RefractionButtonVariant.outline,
    onPressed: () {},
    child: const Text('Actions'),
  ),
  items: _actions(),
);

/// Which of its edges is in line with the trigger.
@widgetbook.UseCase(name: 'Alignment', type: RefractionDropdownMenu)
Widget alignedDropdownMenu(BuildContext context) => Wrap(
  spacing: 12,
  runSpacing: 12,
  children: [
    for (final align in RefractionPlacementAlign.values)
      RefractionDropdownMenu(
        align: align,
        trigger: RefractionButton(
          variant: RefractionButtonVariant.outline,
          onPressed: () {},
          child: Text(align.name),
        ),
        items: _actions(),
      ),
  ],
);

/// The checkable rows of a context menu work here too.
@widgetbook.UseCase(name: 'Checks and choices', type: RefractionDropdownMenu)
Widget checkableDropdownMenu(BuildContext context) {
  var ruler = true;
  var zoom = 100;
  return StatefulBuilder(
    builder: (context, setState) => RefractionDropdownMenu(
      trigger: RefractionButton(
        variant: RefractionButtonVariant.outline,
        onPressed: () {},
        child: const Text('View'),
      ),
      items: [
        RefractionContextMenuCheckboxItem(
          label: 'Ruler',
          checked: ruler,
          onChanged: (value) => setState(() => ruler = value),
        ),
        const RefractionDropdownDivider(),
        RefractionDropdownGroup(
          label: 'Zoom',
          inset: true,
          children: [
            for (final value in [75, 100, 125])
              RefractionContextMenuRadioItem(
                label: '$value%',
                value: value,
                groupValue: zoom,
                onChanged: (value) => setState(() => zoom = value),
              ),
          ],
        ),
      ],
    ),
  );
}
