import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionTooltip)
Widget defaultTooltip(BuildContext context) {
  return const Center(
    child: RefractionTooltip(
      message: Text('Add to library'),
      child: Icon(Icons.library_add),
    ),
  );
}

@widgetbook.UseCase(name: 'Sides', type: RefractionTooltip)
Widget tooltipSides(BuildContext context) => Center(
  child: Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      for (final placement in RefractionPlacement.values)
        RefractionTooltip(
          placement: placement,
          message: const Text('Archive conversation'),
          child: RefractionButton(
            variant: RefractionButtonVariant.outline,
            onPressed: () {},
            child: Text(placement.name),
          ),
        ),
    ],
  ),
);

@widgetbook.UseCase(name: 'Rich Content', type: RefractionTooltip)
Widget richTooltip(BuildContext context) {
  return const Center(
    child: RefractionTooltip(
      message: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.info_outline, size: 14),
          SizedBox(width: 6),
          Text('Pro feature'),
        ],
      ),
      child: Text('Hover me'),
    ),
  );
}
