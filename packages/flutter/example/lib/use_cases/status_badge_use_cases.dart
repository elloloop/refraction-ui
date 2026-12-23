import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Permission states', type: RefractionStatusBadge)
Widget defaultStatusBadge(BuildContext context) {
  final colors = context.refractionColors;
  return Center(
    child: Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        RefractionStatusBadge(label: 'Allowed', dotColor: colors.success),
        RefractionStatusBadge(label: 'Off', dotColor: colors.mutedForeground),
        const RefractionStatusBadge(label: 'Checking…', pulsing: true),
        const RefractionStatusBadge(
          label: 'Blocked',
          variant: RefractionBadgeVariant.destructive,
          icon: Icon(Icons.block),
        ),
        const RefractionStatusBadge(
          label: 'Optional',
          variant: RefractionBadgeVariant.secondary,
        ),
      ],
    ),
  );
}
