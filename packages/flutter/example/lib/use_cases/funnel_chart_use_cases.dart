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
