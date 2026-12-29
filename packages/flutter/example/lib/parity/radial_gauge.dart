import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _row(List<Widget> children) => Wrap(
  spacing: 16,
  runSpacing: 16,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: children,
);

const _zones = [
  RefractionGaugeZone(upTo: 30, tone: RefractionGaugeTone.danger),
  RefractionGaugeZone(upTo: 70, tone: RefractionGaugeTone.warning),
  RefractionGaugeZone(upTo: 100, tone: RefractionGaugeTone.success),
];

final Map<String, WidgetBuilder> examples = {
  'values': (_) => _row([
    for (final value in const [0, 25, 64, 98, 100])
      RefractionRadialGauge(
        value: value.toDouble(),
        semanticLabel: 'Score $value',
      ),
  ]),
  'sizes': (_) => _row(const [
    RefractionRadialGauge(
      size: RefractionRadialGaugeSize.sm,
      value: 64,
      label: Text('Good'),
      sublabel: Text('of 100'),
      semanticLabel: 'Small score',
    ),
    RefractionRadialGauge(
      value: 64,
      label: Text('Good'),
      sublabel: Text('of 100'),
      semanticLabel: 'Medium score',
    ),
    RefractionRadialGauge(
      size: RefractionRadialGaugeSize.lg,
      value: 64,
      label: Text('Good'),
      sublabel: Text('of 100'),
      semanticLabel: 'Large score',
    ),
    RefractionRadialGauge(
      size: RefractionRadialGaugeSize.sm,
      value: 64,
      semanticLabel: 'Small number',
    ),
    RefractionRadialGauge(
      size: RefractionRadialGaugeSize.lg,
      value: 64,
      sublabel: Text('points'),
      semanticLabel: 'Large number',
    ),
  ]),
  'zones': (_) => _row(const [
    RefractionRadialGauge(value: 20, zones: _zones, semanticLabel: 'Low'),
    RefractionRadialGauge(value: 55, zones: _zones, semanticLabel: 'Middle'),
    RefractionRadialGauge(value: 88, zones: _zones, semanticLabel: 'High'),
    RefractionRadialGauge(
      value: 70,
      zones: _zones,
      semanticLabel: 'On the line',
    ),
  ]),
  'long': (_) => _row(const [
    RefractionRadialGauge(value: 66.66, semanticLabel: 'Fraction'),
    RefractionRadialGauge(
      value: 3,
      min: 1,
      max: 5,
      label: Text('Excellent work'),
      sublabel: Text('out of five stars'),
      semanticLabel: 'Long words',
    ),
    RefractionRadialGauge(
      size: RefractionRadialGaugeSize.sm,
      value: 42,
      label: Text('Outstanding'),
      sublabel: Text('this whole term'),
      semanticLabel: 'Long words, small',
    ),
    RefractionRadialGauge(
      value: 42,
      showValue: false,
      semanticLabel: 'No number',
    ),
    RefractionRadialGauge(value: 42, thickness: 16, semanticLabel: 'Thick'),
    RefractionRadialGauge(value: 240, semanticLabel: 'Past the end'),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _row(const [
      RefractionRadialGauge(
        value: 25,
        label: Text('25%'),
        sublabel: Text('done'),
        semanticLabel: 'Progress',
      ),
      RefractionRadialGauge(value: 75, semanticLabel: 'Score'),
    ]),
  ),
};
