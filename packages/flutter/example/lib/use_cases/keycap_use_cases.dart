import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'States and sizes', type: RefractionKeycap)
Widget defaultKeycap(BuildContext context) {
  return const Wrap(
    spacing: 12,
    runSpacing: 12,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      RefractionKeycap(
        size: RefractionKeycapSize.sm,
        legend: RefractionKeyLegend('K'),
      ),
      RefractionKeycap(legend: RefractionKeyLegend('Mod')),
      RefractionKeycap(
        size: RefractionKeycapSize.lg,
        legend: RefractionKeyLegend('Shift'),
      ),
      RefractionKeycap(pressed: true, legend: RefractionKeyLegend('A')),
      RefractionKeycap(highlighted: true, legend: RefractionKeyLegend('S')),
      RefractionKeycap(
        minWidth: 120,
        legend: RefractionKeyLegend(
          'Space',
          show: RefractionKeyLegendShow.word,
        ),
      ),
    ],
  );
}

@widgetbook.UseCase(name: 'Apple and other', type: RefractionKeyLegend)
Widget defaultKeyLegend(BuildContext context) {
  return Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      for (final platform in RefractionKeyPlatform.values)
        for (final word in ['Mod', 'Option', 'Enter'])
          RefractionKeycap(
            legend: RefractionKeyLegend(
              word,
              platform: platform,
              show: RefractionKeyLegendShow.both,
              side: word == 'Option' ? RefractionKeySide.right : null,
            ),
          ),
    ],
  );
}
