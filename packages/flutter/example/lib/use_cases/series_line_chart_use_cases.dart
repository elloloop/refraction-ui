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

@widgetbook.UseCase(name: 'With a style', type: RefractionSeriesLineChart)
Widget brandedSeriesLineChart(BuildContext context) => const SizedBox(
  width: 420,
  child: RefractionSeriesLineChart(
    semanticLabel: 'Share of visitors that sign up, by month',
    height: 200,
    labels: _months,
    series: [
      RefractionLineSeries(
        name: 'Sign-up rate',
        data: [0.021, 0.024, 0.031, 0.028, 0.036, 0.042],
        color: Color(0xFF0F766E),
      ),
    ],
    formatValue: _percent,
    style: RefractionSeriesLineChartStyle(
      lineWidth: 3,
      areaOpacity: 0.3,
      tooltipColor: Color(0xFF134E4A),
      tooltipBorderColor: Color(0xFF134E4A),
      tooltipStyle: TextStyle(color: Color(0xFFFFFFFF)),
      tooltipNameStyle: TextStyle(color: Color(0xFF99F6E4)),
      tooltipBorderRadius: BorderRadius.all(Radius.circular(12)),
    ),
  ),
);

String _percent(double value) => '${(value * 100).toStringAsFixed(1)}%';
