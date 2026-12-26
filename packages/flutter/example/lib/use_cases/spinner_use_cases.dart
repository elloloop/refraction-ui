import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Sizes', type: RefractionSpinner)
Widget spinnerSizes(BuildContext context) => const Center(
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 24,
    children: [
      RefractionSpinner(size: 16),
      RefractionSpinner(),
      RefractionSpinner(size: 40),
    ],
  ),
);

@widgetbook.UseCase(name: 'Beside words', type: RefractionSpinner)
Widget spinnerBesideWords(BuildContext context) {
  final colors = context.refractionColors;
  return Center(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        // The words say it already.
        RefractionSpinner(size: 16, label: '', color: colors.primaryText),
        Text(
          'Checking your card',
          style: TextStyle(color: colors.mutedForeground),
        ),
      ],
    ),
  );
}
