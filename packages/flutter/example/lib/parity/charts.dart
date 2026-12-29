import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
const _revenue = [32.0, 38.0, 35.0, 44.0, 41.0, 52.0];
const _change = [12.0, -8.0, 20.0, -15.0, 6.0];
const _visits = [18.0, 22.0, 21.0, 36.0, 31.0, 49.0];
const _hours = <double>[
  1, 1, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 5, 5, 6, 6, 7, 8, 9, 10, 12, 13, 16, //
];
const _articles = <(double, double)>[
  (2, 3.1), (3, 4.4), (4, 3.8), (5, 6.2), (6, 5.4), //
  (8, 7.1), (10, 8.8), (12, 10.7), (14, 12.6), (18, 17.2),
];
const _traffic = [
  RefractionPieChartDataPoint(value: 420, label: 'Direct'),
  RefractionPieChartDataPoint(value: 310, label: 'Search'),
  RefractionPieChartDataPoint(value: 180, label: 'Social'),
  RefractionPieChartDataPoint(value: 90, label: 'Email'),
];
const _yTicks = [
  RefractionChartTick(0),
  RefractionChartTick(20),
  RefractionChartTick(40),
  RefractionChartTick(60),
];

// The margins the examples with numbers along the axes are given.
const _margin = EdgeInsets.fromLTRB(44, 16, 16, 36);

Widget _sized(Widget chart, [double width = 320, double height = 240]) =>
    SizedBox(width: width, height: height, child: chart);

List<RefractionChartDataPoint> _months6() => [
  for (var i = 0; i < _months.length; i++)
    RefractionChartDataPoint(
      x: i.toDouble(),
      y: _revenue[i],
      label: _months[i],
    ),
];

Widget _bars() => _sized(
  RefractionBarChart(
    data: _months6(),
    padding: _margin,
    maxY: 60,
    yTicks: _yTicks,
    name: 'Revenue',
    semanticLabel: 'Revenue by month',
  ),
);

final Map<String, WidgetBuilder> examples = {
  'bars': (_) => _bars(),
  'plain': (_) => _sized(
    RefractionBarChart(
      data: [
        for (var i = 0; i < _change.length; i++)
          RefractionChartDataPoint(
            x: i.toDouble(),
            y: _change[i],
            label: _months[i],
          ),
      ],
      semanticLabel: 'Change by month',
    ),
  ),
  'line': (_) => _sized(
    RefractionLineChart(
      data: [
        for (var i = 0; i < _visits.length; i++)
          RefractionChartDataPoint(x: i + 1.0, y: _visits[i]),
      ],
      padding: _margin,
      minX: 1,
      maxX: 6,
      minY: 0,
      maxY: 60,
      xTicks: [for (var i = 1; i <= 6; i++) RefractionChartTick(i.toDouble())],
      yTicks: _yTicks,
      area: true,
      showDots: true,
      name: 'Visits',
      semanticLabel: 'Visits by week',
    ),
  ),
  'histogram': (_) => _sized(
    const RefractionHistogram(data: _hours, semanticLabel: 'Hours to reply'),
  ),
  'scatter': (_) => _sized(
    RefractionScatterPlot(
      data: [
        for (final (x, y) in _articles) RefractionChartDataPoint(x: x, y: y),
      ],
      semanticLabel: 'Reading time',
    ),
  ),
  'pie': (_) => _sized(
    const RefractionPieChart(data: _traffic, semanticLabel: 'Visits by source'),
    240,
    240,
  ),
  'donut': (_) => _sized(
    const RefractionPieChart(
      data: _traffic,
      holeRadius: 60,
      meantSize: 240,
      semanticLabel: 'Visits by source',
    ),
    240,
    240,
  ),
  'empty': (_) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      _sized(
        const RefractionBarChart(data: [], semanticLabel: 'No revenue yet'),
        320,
        160,
      ),
      _sized(
        const RefractionPieChart(data: [], semanticLabel: 'No visits yet'),
        160,
        160,
      ),
    ],
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: Align(alignment: Alignment.topRight, child: _bars()),
  ),
};
