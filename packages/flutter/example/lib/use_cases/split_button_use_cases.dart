import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

final _items = <RefractionDropdownEntry>[
  RefractionDropdownItem(label: 'Save a copy', onSelected: () {}),
  RefractionDropdownItem(label: 'Save as a draft', onSelected: () {}),
  const RefractionDropdownDivider(),
  RefractionDropdownItem(label: 'Publish', onSelected: () {}),
];

@widgetbook.UseCase(name: 'Variants', type: RefractionSplitButton)
Widget splitButtonVariants(BuildContext context) => Wrap(
  spacing: 12,
  runSpacing: 12,
  children: [
    for (final variant in RefractionButtonVariant.values)
      RefractionSplitButton(
        variant: variant,
        onPressed: () {},
        items: _items,
        child: const Text('Save'),
      ),
  ],
);

@widgetbook.UseCase(name: 'Disabled and loading', type: RefractionSplitButton)
Widget splitButtonDisabled(BuildContext context) => Wrap(
  spacing: 12,
  runSpacing: 12,
  children: [
    RefractionSplitButton(
      onPressed: () {},
      items: _items,
      menuEnabled: false,
      child: const Text('No menu'),
    ),
    RefractionSplitButton(
      onPressed: null,
      items: _items,
      child: const Text('No main action'),
    ),
    RefractionSplitButton(
      onPressed: () {},
      items: _items,
      isLoading: true,
      loadingLabel: 'Saving…',
      child: const Text('Save the changes'),
    ),
  ],
);

@widgetbook.UseCase(name: 'With a shortcut', type: RefractionSplitButton)
Widget splitButtonShortcut(BuildContext context) => RefractionShortcutProvider(
  child: RefractionSplitButton(
    onPressed: () {},
    items: _items,
    shortcut: 'Alt+S',
    child: const Text('Save'),
  ),
);
