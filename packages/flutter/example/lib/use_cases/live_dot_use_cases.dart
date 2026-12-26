import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Live and still', type: RefractionLiveDot)
Widget defaultLiveDot(BuildContext context) {
  final colors = context.refractionColors;
  return Center(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 24,
      children: [
        RefractionLiveDot(color: colors.destructiveText, label: 'Recording'),
        const RefractionLiveDot(label: 'On a call'),
        RefractionLiveDot(
          color: colors.pending,
          size: RefractionLiveDot.lg,
          label: 'Checking',
        ),
        RefractionLiveDot(
          live: false,
          color: colors.mutedForeground,
          label: 'Off',
        ),
      ],
    ),
  );
}
