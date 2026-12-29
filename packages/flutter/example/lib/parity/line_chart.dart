import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _labels = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
const _revenue = RefractionLineSeries(
  name: 'Revenue',
  data: [12, 18, 15, 24, 28, 35],
);
const _costs = RefractionLineSeries(
  name: 'Costs',
  data: [8, 11, 14, 13, 17, 19],
);

Widget _two({bool area = false}) => RefractionSeriesLineChart(
  semanticLabel: 'Revenue and costs',
  labels: _labels,
  series: const [_revenue, _costs],
  area: area,
);

final Map<String, WidgetBuilder> examples = {
  'two': (_) => _two(),
  'one': (_) => const RefractionSeriesLineChart(
    semanticLabel: 'Revenue',
    labels: _labels,
    series: [_revenue],
  ),
  'area': (_) => _two(area: true),
  'rtl': (_) => Directionality(textDirection: TextDirection.rtl, child: _two()),
};
