import 'package:flutter/material.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:refraction_ui/refraction_ui.dart';

@widgetbook.UseCase(name: 'Default', type: RefractionRadialGauge)
Widget defaultRadialGauge(BuildContext context) {
  return const Center(child: RefractionRadialGauge(value: 65.0));
}

@widgetbook.UseCase(name: 'Large with Sublabel', type: RefractionRadialGauge)
Widget largeRadialGauge(BuildContext context) {
  return const Center(
    child: RefractionRadialGauge(
      value: 85.0,
      size: RefractionRadialGaugeSize.lg,
      sublabel: Text('SCORE'),
    ),
  );
}

@widgetbook.UseCase(name: 'Colored Zones', type: RefractionRadialGauge)
Widget coloredZonesRadialGauge(BuildContext context) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const RefractionRadialGauge(
          value: 20.0,
          sublabel: Text('Danger'),
          zones: [
            RefractionGaugeZone(upTo: 30.0, tone: RefractionGaugeTone.danger),
            RefractionGaugeZone(upTo: 70.0, tone: RefractionGaugeTone.warning),
            RefractionGaugeZone(upTo: 100.0, tone: RefractionGaugeTone.success),
          ],
        ),
        const SizedBox(height: 20.0),
        const RefractionRadialGauge(
          value: 55.0,
          sublabel: Text('Warning'),
          zones: [
            RefractionGaugeZone(upTo: 30.0, tone: RefractionGaugeTone.danger),
            RefractionGaugeZone(upTo: 70.0, tone: RefractionGaugeTone.warning),
            RefractionGaugeZone(upTo: 100.0, tone: RefractionGaugeTone.success),
          ],
        ),
        const SizedBox(height: 20.0),
        const RefractionRadialGauge(
          value: 95.0,
          sublabel: Text('Success'),
          zones: [
            RefractionGaugeZone(upTo: 30.0, tone: RefractionGaugeTone.danger),
            RefractionGaugeZone(upTo: 70.0, tone: RefractionGaugeTone.warning),
            RefractionGaugeZone(upTo: 100.0, tone: RefractionGaugeTone.success),
          ],
        ),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'Sizes', type: RefractionRadialGauge)
Widget sizesRadialGauge(BuildContext context) {
  return Center(
    child: Wrap(
      spacing: 24,
      runSpacing: 24,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final size in RefractionRadialGaugeSize.values)
          RefractionRadialGauge(
            value: 72,
            size: size,
            sublabel: const Text('Score'),
          ),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'Branded', type: RefractionRadialGauge)
Widget brandedRadialGauge(BuildContext context) {
  final colors = context.refractionColors;
  return Center(
    child: RefractionRadialGauge(
      value: 72,
      semanticLabel: 'Score',
      sublabel: const Text('Score'),
      style: RefractionRadialGaugeStyle(
        color: colors.info,
        trackColor: colors.info.withValues(alpha: 0.2),
        thickness: 4,
        size: 140,
        labelStyle: const TextStyle(fontSize: 32, fontWeight: FontWeight.w300),
        sublabelStyle: TextStyle(color: colors.foreground),
      ),
    ),
  );
}
