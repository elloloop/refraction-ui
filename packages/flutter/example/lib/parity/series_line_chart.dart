import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
const _names = ['North', 'South', 'East', 'West', 'Central', 'Overseas'];

String _money(double n) {
  final digits = n.round().toString();
  final grouped = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return '\$$grouped';
}

String _millions(double n) {
  final m = n / 1000000;
  return '\$${m == m.roundToDouble() ? m.round() : m}M';
}

final Map<String, WidgetBuilder> examples = {
  'many': (_) => RefractionSeriesLineChart(
    semanticLabel: 'Orders each day',
    labels: [for (var i = 1; i <= 30; i++) '$i June'],
    series: [
      RefractionLineSeries(
        name: 'Orders',
        data: [for (var i = 0; i < 30; i++) 40.0 + ((i * 17) % 23)],
      ),
    ],
  ),
  'money': (_) => const RefractionSeriesLineChart(
    semanticLabel: 'Sales',
    labels: _months,
    series: [
      RefractionLineSeries(
        name: 'Sales',
        data: [1250000, 1480000, 1320000, 1900000, 2100000, 2450000],
      ),
    ],
    formatValue: _money,
    formatTick: _millions,
  ),
  'negative': (_) => const RefractionSeriesLineChart(
    semanticLabel: 'Balance',
    labels: _months,
    series: [
      RefractionLineSeries(name: 'Balance', data: [-12, -4, 6, 2, -8, 15]),
    ],
    area: true,
  ),
  'gaps': (_) => const RefractionSeriesLineChart(
    semanticLabel: 'Readings',
    labels: _months,
    series: [
      RefractionLineSeries(name: 'Sensor A', data: [3, 5, null, 6, null, 9]),
      RefractionLineSeries(name: 'Sensor B', data: [null, 2, 4, 3, 5, null]),
    ],
    noValueLabel: 'none',
  ),
  'colours': (_) => RefractionSeriesLineChart(
    semanticLabel: 'Sales by region',
    labels: _months,
    series: [
      for (var s = 0; s < _names.length; s++)
        RefractionLineSeries(
          name: '${_names[s]} region',
          data: [
            for (var i = 0; i < _months.length; i++)
              (10 + s * 7 + ((i * (s + 3)) % 5)).toDouble(),
          ],
        ),
    ],
    height: 300,
  ),
  'bare': (context) => RefractionSeriesLineChart(
    semanticLabel: 'Visits',
    labels: _months,
    series: [
      RefractionLineSeries(
        name: 'Visits',
        color: context.refractionTheme.colors.destructive,
        data: const [5, 9, 7, 12, 10, 14],
      ),
    ],
    showLegend: false,
    height: 140,
  ),
  'single': (_) => const RefractionSeriesLineChart(
    semanticLabel: 'One reading',
    labels: ['Today'],
    series: [
      RefractionLineSeries(name: 'Reading', data: [7]),
    ],
  ),
  'empty': (_) => const RefractionSeriesLineChart(
    semanticLabel: 'Nothing yet',
    labels: [],
    series: [],
  ),
};
