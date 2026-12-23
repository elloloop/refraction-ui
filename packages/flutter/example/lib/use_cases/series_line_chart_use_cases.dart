import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];

@widgetbook.UseCase(name: 'Two lines', type: RefractionSeriesLineChart)
Widget defaultSeriesLineChart(BuildContext context) => const SizedBox(
  width: 420,
  child: RefractionSeriesLineChart(
    semanticLabel: 'Visitors and sign-ups by month',
    labels: _months,
    series: [
      RefractionLineSeries(
        name: 'Visitors',
        data: [820, 932, 901, 1290, 1330, 1520],
      ),
      RefractionLineSeries(
        name: 'Sign-ups',
        data: [220, 282, 340, 420, 390, 610],
      ),
    ],
  ),
);

@widgetbook.UseCase(
  name: 'One line with a gap',
  type: RefractionSeriesLineChart,
)
Widget areaSeriesLineChart(BuildContext context) => const SizedBox(
  width: 420,
  child: RefractionSeriesLineChart(
    semanticLabel: 'Balance by month',
    height: 180,
    showLegend: false,
    labels: _months,
    series: [
      RefractionLineSeries(name: 'Balance', data: [12, 18, null, -6, 9, 22]),
    ],
  ),
);
