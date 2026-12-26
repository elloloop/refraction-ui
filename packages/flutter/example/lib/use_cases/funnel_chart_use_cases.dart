import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Sign-up funnel', type: RefractionFunnelChart)
Widget defaultFunnelChart(BuildContext context) => const SizedBox(
  width: 360,
  child: RefractionFunnelChart(
    steps: [
      RefractionFunnelStep(
        label: 'Visitors',
        description: 'Opened the page',
        value: 12500,
      ),
      RefractionFunnelStep(label: 'Sign-ups', value: 3100),
      RefractionFunnelStep(label: 'Purchases', value: 420),
    ],
  ),
);

@widgetbook.UseCase(name: 'A brand of its own', type: RefractionFunnelChart)
Widget brandedFunnelChart(BuildContext context) {
  const violet = Color(0xFF7C3AED);
  return const SizedBox(
    width: 360,
    child: RefractionFunnelChart(
      style: RefractionFunnelChartStyle(
        borderRadius: BorderRadius.zero,
        barColor: Color(0x247C3AED),
        barBorderColor: violet,
        barBorderWidth: 2,
        iconColor: violet,
        valueStyle: TextStyle(fontSize: 20),
      ),
      steps: [
        RefractionFunnelStep(label: 'Visitors', value: 12500),
        RefractionFunnelStep(label: 'Sign-ups', value: 9100),
        RefractionFunnelStep(label: 'Purchases', value: 7420),
      ],
    ),
  );
}
