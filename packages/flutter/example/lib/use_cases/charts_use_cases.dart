import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

Widget _sized(Widget chart, {double width = 420, double height = 240}) =>
    SizedBox(width: width, height: height, child: chart);

const _money = [
  RefractionChartDataPoint(x: 0, y: 4200, label: 'Jan'),
  RefractionChartDataPoint(x: 1, y: 5800, label: 'Feb'),
  RefractionChartDataPoint(x: 2, y: 5100, label: 'Mar'),
  RefractionChartDataPoint(x: 3, y: 7400, label: 'Apr'),
  RefractionChartDataPoint(x: 4, y: 6900, label: 'May'),
  RefractionChartDataPoint(x: 5, y: 8600, label: 'Jun'),
];

const _thousands = [
  RefractionChartTick(0),
  RefractionChartTick(2500),
  RefractionChartTick(5000),
  RefractionChartTick(7500),
  RefractionChartTick(10000),
];

String _dollars(double value) => '\$${value.toStringAsFixed(0)}';

@widgetbook.UseCase(name: 'Default', type: RefractionLineChart)
Widget defaultLineChart(BuildContext context) => _sized(
  const RefractionLineChart(
    semanticLabel: 'Revenue by month',
    name: 'Revenue',
    data: _money,
    minY: 0,
    maxY: 10000,
    area: true,
    showDots: true,
    yTicks: _thousands,
    xTicks: [
      RefractionChartTick(0, 'Jan'),
      RefractionChartTick(1, 'Feb'),
      RefractionChartTick(2, 'Mar'),
      RefractionChartTick(3, 'Apr'),
      RefractionChartTick(4, 'May'),
      RefractionChartTick(5, 'Jun'),
    ],
    formatValue: _dollars,
  ),
);

@widgetbook.UseCase(name: 'Small, without text', type: RefractionLineChart)
Widget smallLineChart(BuildContext context) => _sized(
  const RefractionLineChart(
    semanticLabel: 'Revenue by month',
    data: _money,
    showGrid: false,
    padding: EdgeInsets.all(4),
  ),
  width: 160,
  height: 48,
);

@widgetbook.UseCase(name: 'Default', type: RefractionBarChart)
Widget defaultBarChart(BuildContext context) => _sized(
  const RefractionBarChart(
    semanticLabel: 'Revenue by month',
    name: 'Revenue',
    data: _money,
    maxY: 10000,
    yTicks: _thousands,
    formatValue: _dollars,
  ),
);

@widgetbook.UseCase(name: 'Below zero', type: RefractionBarChart)
Widget negativeBarChart(BuildContext context) => _sized(
  const RefractionBarChart(
    semanticLabel: 'Change by quarter',
    data: [
      RefractionChartDataPoint(x: 0, y: 12, label: 'Q1'),
      RefractionChartDataPoint(x: 1, y: -8, label: 'Q2'),
      RefractionChartDataPoint(x: 2, y: 3, label: 'Q3'),
      RefractionChartDataPoint(x: 3, y: 17, label: 'Q4'),
    ],
  ),
);

@widgetbook.UseCase(name: 'With a style', type: RefractionBarChart)
Widget brandedBarChart(BuildContext context) => _sized(
  const RefractionBarChart(
    semanticLabel: 'Revenue by month',
    data: _money,
    barColor: Color(0xFF0F766E),
    formatValue: _dollars,
    style: RefractionChartsStyle(
      barBorderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      gridColor: Color(0x330F766E),
      axisStyle: TextStyle(color: Color(0xFF0F766E)),
      tooltipColor: Color(0xFF134E4A),
      tooltipBorderColor: Color(0xFF134E4A),
      tooltipStyle: TextStyle(color: Color(0xFFFFFFFF)),
      tooltipBorderRadius: BorderRadius.all(Radius.circular(12)),
      focusRingColor: Color(0xFF0F766E),
    ),
  ),
);

@widgetbook.UseCase(name: 'Default', type: RefractionHistogram)
Widget defaultHistogram(BuildContext context) => _sized(
  RefractionHistogram(
    semanticLabel: 'Response times in milliseconds',
    data: [
      for (var i = 0; i < 90; i++) 120.0 + (i * i * 7 % 60) + (i % 9) * 4,
      for (var i = 0; i < 12; i++) 180.0 + i * 6,
    ],
    bins: 12,
  ),
);

@widgetbook.UseCase(name: 'Default', type: RefractionScatterPlot)
Widget defaultScatterPlot(BuildContext context) => _sized(
  const RefractionScatterPlot(
    semanticLabel: 'Rent by floor area',
    data: [
      RefractionChartDataPoint(x: 28, y: 620, label: 'Studio'),
      RefractionChartDataPoint(x: 41, y: 790, label: 'Old town'),
      RefractionChartDataPoint(x: 55, y: 930, label: 'Station'),
      RefractionChartDataPoint(x: 62, y: 880, label: 'Hillside'),
      RefractionChartDataPoint(x: 74, y: 1240, label: 'Harbour'),
      RefractionChartDataPoint(x: 90, y: 1310, label: 'Park'),
    ],
  ),
);

const _sources = [
  RefractionPieChartDataPoint(value: 46, label: 'Search'),
  RefractionPieChartDataPoint(value: 27, label: 'Direct'),
  RefractionPieChartDataPoint(value: 18, label: 'Social'),
  RefractionPieChartDataPoint(value: 9, label: 'Email'),
];

@widgetbook.UseCase(name: 'Default', type: RefractionPieChart)
Widget defaultPieChart(BuildContext context) => _sized(
  const RefractionPieChart(
    semanticLabel: 'Visits by source',
    data: _sources,
    formatValue: _percent,
  ),
);

@widgetbook.UseCase(name: 'Ring', type: RefractionPieChart)
Widget ringPieChart(BuildContext context) => _sized(
  const RefractionPieChart(
    semanticLabel: 'Visits by source',
    data: _sources,
    holeRadius: 60,
    formatValue: _percent,
  ),
);

@widgetbook.UseCase(name: 'Nothing yet', type: RefractionPieChart)
Widget emptyPieChart(BuildContext context) => _sized(
  const RefractionPieChart(semanticLabel: 'Visits by source', data: []),
);

String _percent(double value) => '${value.toStringAsFixed(0)}%';
