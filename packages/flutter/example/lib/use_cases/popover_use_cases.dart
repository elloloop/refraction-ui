import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionPopover)
Widget defaultPopover(BuildContext context) {
  return RefractionPopover(
    trigger: RefractionButton(
      onPressed: () {},
      child: const Text('Open Popover'),
    ),
    content: const Text('Popover Content'),
  );
}

@widgetbook.UseCase(name: 'With Offset', type: RefractionPopover)
Widget offsetPopover(BuildContext context) {
  return RefractionPopover(
    sideOffset: 20,
    trigger: RefractionButton(
      onPressed: () {},
      child: const Text('Open Popover with Offset'),
    ),
    content: const Text('Popover Content'),
  );
}

@widgetbook.UseCase(name: 'Sides', type: RefractionPopover)
Widget popoverSides(BuildContext context) => Wrap(
  spacing: 12,
  runSpacing: 12,
  children: [
    for (final placement in RefractionPlacement.values)
      RefractionPopover(
        placement: placement,
        style: const RefractionPopoverStyle(width: 208),
        trigger: RefractionButton(
          variant: RefractionButtonVariant.outline,
          onPressed: () {},
          child: Text(placement.name),
        ),
        content: const Text('12 GB of 15 GB used'),
      ),
  ],
);

/// In a narrow window it is a sheet, which stays above the keyboard.
@widgetbook.UseCase(name: 'Sheet on a phone', type: RefractionPopover)
Widget popoverSheet(BuildContext context) => RefractionPopover(
  sheetOnPhone: true,
  semanticLabel: 'Filter',
  trigger: RefractionButton(
    variant: RefractionButtonVariant.outline,
    onPressed: () {},
    child: const Text('Filter'),
  ),
  content: Builder(
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        const RefractionField(
          label: 'Owner',
          child: RefractionInput(placeholder: 'Anyone'),
        ),
        RefractionButton(
          size: RefractionButtonSize.sm,
          onPressed: () => RefractionPopover.close(context),
          child: const Text('Apply'),
        ),
      ],
    ),
  ),
);
