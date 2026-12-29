import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

void _nothing() {}

Widget _row(List<Widget> children) => Wrap(
  spacing: 12,
  runSpacing: 12,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: children,
);

const _looks = [
  (RefractionBadgeVariant.primary, 'New'),
  (RefractionBadgeVariant.secondary, 'Draft'),
  (RefractionBadgeVariant.destructive, 'Failed'),
  (RefractionBadgeVariant.outline, 'Version 2'),
  (RefractionBadgeVariant.success, 'Passed'),
  (RefractionBadgeVariant.warning, 'Expiring'),
  (RefractionBadgeVariant.tertiary, 'Beta'),
  (RefractionBadgeVariant.positive, 'Up 12%'),
  (RefractionBadgeVariant.caution, 'Slowing'),
  (RefractionBadgeVariant.done, 'Done'),
];

final Map<String, WidgetBuilder> examples = {
  'variants': (_) => _row([
    for (final (variant, label) in _looks)
      RefractionBadge(variant: variant, child: Text(label)),
  ]),
  'small': (_) => _row([
    for (final (variant, label) in _looks)
      RefractionBadge(
        size: RefractionBadgeSize.sm,
        variant: variant,
        child: Text(label),
      ),
  ]),
  'content': (_) => _row([
    const RefractionBadge(icon: PlusIcon(), child: Text('Added')),
    const RefractionBadge(
      size: RefractionBadgeSize.sm,
      variant: RefractionBadgeVariant.outline,
      icon: PlusIcon(),
      child: Text('Added'),
    ),
    RefractionBadge(
      variant: RefractionBadgeVariant.secondary,
      child: Text('7'),
    ),
    RefractionBadge(
      variant: RefractionBadgeVariant.secondary,
      child: Text(
        'A label that is long enough to need more than one line on a narrow phone screen',
      ),
    ),
  ]),
  'links': (_) => _row([
    for (final variant in const [
      RefractionBadgeVariant.primary,
      RefractionBadgeVariant.secondary,
      RefractionBadgeVariant.outline,
      RefractionBadgeVariant.destructive,
    ])
      RefractionBadge(
        variant: variant,
        href: '#notes',
        onPressed: _nothing,
        child: Text('${variant.name} notes'),
      ),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: double.infinity,
      child: _row([
        const RefractionBadge(icon: PlusIcon(), child: Text('Added')),
        const RefractionBadge(
          variant: RefractionBadgeVariant.outline,
          child: Text('Version 2'),
        ),
      ]),
    ),
  ),
};
