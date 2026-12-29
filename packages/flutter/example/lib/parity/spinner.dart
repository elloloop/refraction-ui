import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _row(List<Widget> children) => Wrap(
  spacing: 16,
  runSpacing: 16,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: children,
);

Widget _beside(Widget spinner, String words) => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 8,
  children: [spinner, Text(words)],
);

final Map<String, WidgetBuilder> examples = {
  'sizes': (_) => _row(const [
    RefractionSpinner(sizeName: RefractionSpinnerSize.sm),
    RefractionSpinner(),
    RefractionSpinner(sizeName: RefractionSpinnerSize.lg),
  ]),
  'colors': (context) => _row([
    for (final color in [
      context.refractionColors.primary,
      context.refractionColors.success,
      context.refractionColors.destructive,
      context.refractionColors.mutedForeground,
    ])
      RefractionSpinner(sizeName: RefractionSpinnerSize.lg, color: color),
  ]),
  'beside-words': (_) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      _beside(
        const RefractionSpinner(sizeName: RefractionSpinnerSize.sm, label: ''),
        'Loading your messages',
      ),
      _beside(const RefractionSpinner(label: ''), 'Sending the answers'),
      const RefractionSpinner(label: 'Loading the report'),
    ],
  ),
  'large': (_) => _row(const [
    RefractionSpinner(size: 64),
    RefractionSpinner(size: 128, label: 'Loading the page'),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: 320,
      child: Row(
        spacing: 8,
        children: const [
          RefractionSpinner(sizeName: RefractionSpinnerSize.lg, label: ''),
          Text('Loading your messages'),
        ],
      ),
    ),
  ),
};
