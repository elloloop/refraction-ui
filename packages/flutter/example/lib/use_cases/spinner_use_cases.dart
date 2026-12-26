import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Sizes', type: RefractionSpinner)
Widget spinnerSizes(BuildContext context) => const Center(
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 24,
    children: [
      RefractionSpinner(sizeName: RefractionSpinnerSize.sm),
      RefractionSpinner(),
      RefractionSpinner(sizeName: RefractionSpinnerSize.lg),
      RefractionSpinner(size: 56),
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
        RefractionSpinner(
          sizeName: RefractionSpinnerSize.sm,
          label: '',
          color: colors.primaryText,
        ),
        Text(
          'Checking your card',
          style: TextStyle(color: colors.mutedForeground),
        ),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'Branded', type: RefractionSpinner)
Widget spinnerBranded(BuildContext context) {
  final colors = context.refractionColors;
  return Center(
    child: RefractionSpinner(
      sizeName: RefractionSpinnerSize.lg,
      style: RefractionSpinnerStyle(
        color: colors.primaryText,
        trackColor: colors.accent,
        strokeWidth: 4,
        duration: const Duration(milliseconds: 1600),
      ),
    ),
  );
}
