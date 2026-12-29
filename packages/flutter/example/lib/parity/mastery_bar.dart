import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(List<Widget> children) => ConstrainedBox(
  constraints: const BoxConstraints(maxWidth: 320),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: children,
  ),
);

const _fractions =
    'Adding and subtracting fractions whose denominators are not the same';
const _lessons = '4 of 10 lessons, the next one on Tuesday morning';

final Map<String, WidgetBuilder> examples = {
  'labelled': (_) => _column(const [
    RefractionMasteryBar(value: 72, leadingLabel: 'Fractions', label: '72%'),
    RefractionMasteryBar(value: 35, leadingLabel: 'Decimals'),
    RefractionMasteryBar(value: 90, label: 'Nearly there'),
    RefractionMasteryBar(value: 50),
    RefractionMasteryBar(
      value: 48,
      leadingLabel: 'Geometry',
      label: '48%',
      muted: true,
    ),
  ]),
  'sizes': (_) => _column(const [
    RefractionMasteryBar(
      value: 60,
      size: RefractionMasteryBarSize.sm,
      leadingLabel: 'Small',
      label: '60%',
    ),
    RefractionMasteryBar(value: 60, leadingLabel: 'Medium', label: '60%'),
    RefractionMasteryBar(
      value: 60,
      size: RefractionMasteryBarSize.lg,
      leadingLabel: 'Large',
      label: '60%',
    ),
  ]),
  'edges': (_) => _column(const [
    RefractionMasteryBar(value: 0, leadingLabel: 'Not begun', label: '0%'),
    RefractionMasteryBar(value: 1, leadingLabel: 'Just begun', label: '1%'),
    RefractionMasteryBar(value: 100, leadingLabel: 'Mastered', label: '100%'),
    RefractionMasteryBar(value: 150, leadingLabel: 'Past the end'),
    RefractionMasteryBar(value: -5, leadingLabel: 'Before the start'),
    RefractionMasteryBar(value: 33.33, leadingLabel: 'A third', label: '33%'),
  ]),
  'long': (_) => _column(const [
    RefractionMasteryBar(value: 40, leadingLabel: _fractions, label: '4 of 10'),
    RefractionMasteryBar(value: 40, leadingLabel: 'Ratios', label: _lessons),
    RefractionMasteryBar(value: 40, leadingLabel: _fractions, label: _lessons),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column(const [
      RefractionMasteryBar(value: 72, leadingLabel: 'Fractions', label: '72%'),
      RefractionMasteryBar(value: 25, label: 'Just begun'),
    ]),
  ),
};
