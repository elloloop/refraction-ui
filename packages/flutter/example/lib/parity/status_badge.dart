import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

void _check(Path path) => path
  ..moveTo(5, 12)
  ..lineTo(10, 17)
  ..lineTo(20, 7);

const _checkIcon = ParityIcon(_check);

Widget _row(List<Widget> children) => Wrap(
  spacing: 12,
  runSpacing: 12,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: children,
);

final Map<String, WidgetBuilder> examples = {
  'dots': (context) {
    final colors = RefractionTheme.of(context).data.colors;
    return _row([
      for (final (name, color) in [
        ('primary', colors.primary),
        ('success', colors.success),
        ('destructive', colors.destructive),
        ('warning', colors.warning),
        ('info', colors.info),
        ('pending', colors.pending),
        ('neutral', colors.neutral),
        ('muted', colors.mutedForeground),
      ])
        RefractionStatusBadge(label: name, dotColor: color),
    ]);
  },
  'variants': (_) => _row([
    for (final variant in const [
      RefractionBadgeVariant.primary,
      RefractionBadgeVariant.secondary,
      RefractionBadgeVariant.destructive,
      RefractionBadgeVariant.outline,
      RefractionBadgeVariant.success,
      RefractionBadgeVariant.warning,
      RefractionBadgeVariant.tertiary,
      RefractionBadgeVariant.positive,
      RefractionBadgeVariant.caution,
      RefractionBadgeVariant.done,
    ])
      RefractionStatusBadge(variant: variant, label: variant.name),
  ]),
  'marks': (_) => _row(const [
    RefractionStatusBadge(label: 'Allowed', icon: _checkIcon),
    RefractionStatusBadge(
      label: 'Passed',
      variant: RefractionBadgeVariant.success,
      icon: _checkIcon,
    ),
    RefractionStatusBadge(
      label: 'Stored',
      variant: RefractionBadgeVariant.secondary,
      icon: _checkIcon,
    ),
    RefractionStatusBadge(label: 'Off'),
  ]),
  'pulsing': (context) => _row([
    const RefractionStatusBadge(label: 'Checking…', pulsing: true),
    const RefractionStatusBadge(
      label: 'Deploying',
      variant: RefractionBadgeVariant.primary,
      pulsing: true,
    ),
    RefractionStatusBadge(
      label: 'Retrying',
      variant: RefractionBadgeVariant.secondary,
      pulsing: true,
      dotColor: RefractionTheme.of(context).data.colors.info,
    ),
  ]),
  'long': (context) => SizedBox(
    width: 240,
    child: Align(
      alignment: Alignment.centerLeft,
      child: RefractionStatusBadge(
        label: 'Waiting for Ada Lovelace to approve the change',
        dotColor: RefractionTheme.of(context).data.colors.warning,
      ),
    ),
  ),
  'rtl': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: double.infinity,
      child: _row([
        const RefractionStatusBadge(label: 'Allowed', icon: _checkIcon),
        RefractionStatusBadge(
          label: 'Online',
          dotColor: RefractionTheme.of(context).data.colors.success,
        ),
      ]),
    ),
  ),
};
