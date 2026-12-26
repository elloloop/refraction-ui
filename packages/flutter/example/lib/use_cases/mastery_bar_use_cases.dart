import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionMasteryBar)
Widget masteryBarDefaultUseCase(BuildContext context) {
  return const RefractionMasteryBar(
    value: 75.0,
    leadingLabel: 'Flutter',
    label: 'Advanced',
  );
}

@widgetbook.UseCase(name: 'Muted Large', type: RefractionMasteryBar)
Widget masteryBarMutedLargeUseCase(BuildContext context) {
  return const RefractionMasteryBar(
    value: 40.0,
    leadingLabel: 'React',
    label: 'Intermediate',
    size: RefractionMasteryBarSize.lg,
    muted: true,
  );
}

@widgetbook.UseCase(name: 'Sizes', type: RefractionMasteryBar)
Widget masteryBarSizesUseCase(BuildContext context) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 24,
    children: [
      for (final size in RefractionMasteryBarSize.values)
        RefractionMasteryBar(
          value: 60,
          leadingLabel: 'French for travellers',
          label: '60%',
          size: size,
        ),
    ],
  );
}

@widgetbook.UseCase(name: 'Branded', type: RefractionMasteryBar)
Widget masteryBarBrandedUseCase(BuildContext context) {
  final colors = context.refractionColors;
  return RefractionMasteryBar(
    value: 60,
    leadingLabel: 'French for travellers',
    label: '12 of 20 lessons',
    style: RefractionMasteryBarStyle(
      color: colors.info,
      trackColor: colors.info.withValues(alpha: 0.2),
      height: 3,
      borderRadius: BorderRadius.zero,
      leadingLabelStyle: const TextStyle(fontWeight: FontWeight.w400),
      labelStyle: TextStyle(color: colors.foreground),
    ),
  );
}
