import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Each variant with a word it suits.
const _variants = [
  (RefractionBadgeVariant.primary, 'New'),
  (RefractionBadgeVariant.secondary, 'Draft'),
  (RefractionBadgeVariant.outline, 'Read only'),
  (RefractionBadgeVariant.success, 'Paid'),
  (RefractionBadgeVariant.warning, 'Due soon'),
  (RefractionBadgeVariant.destructive, 'Overdue'),
  (RefractionBadgeVariant.tertiary, 'Beta'),
  (RefractionBadgeVariant.positive, 'On track'),
  (RefractionBadgeVariant.caution, 'At risk'),
  (RefractionBadgeVariant.done, 'Shipped'),
];

@widgetbook.UseCase(name: 'Variants and sizes', type: RefractionBadge)
Widget badgeVariants(BuildContext context) => SizedBox(
  width: 420,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      for (final size in RefractionBadgeSize.values)
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (variant, label) in _variants)
              RefractionBadge(variant: variant, size: size, child: Text(label)),
          ],
        ),
    ],
  ),
);

@widgetbook.UseCase(name: 'With an icon, and as a link', type: RefractionBadge)
Widget badgeContent(BuildContext context) => Wrap(
  spacing: 12,
  runSpacing: 12,
  children: [
    const RefractionBadge(
      variant: RefractionBadgeVariant.success,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [Icon(Icons.check, size: 12), Text('Verified')],
      ),
    ),
    const RefractionBadge(child: Text('8')),
    RefractionBadge(
      variant: RefractionBadgeVariant.outline,
      onPressed: () {},
      child: const Text('Release notes'),
    ),
  ],
);
