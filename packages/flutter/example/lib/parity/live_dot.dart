import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  mainAxisSize: MainAxisSize.min,
  spacing: 16,
  children: children,
);

Widget _line(Widget dot, String words) => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 12,
  children: [dot, Text(words)],
);

const _sizes = [
  (RefractionLiveDot.xs, 'Extra small'),
  (RefractionLiveDot.sm, 'Small'),
  (RefractionLiveDot.md, 'Medium'),
  (RefractionLiveDot.lg, 'Large'),
  (24.0, 'Of my own'),
];

final Map<String, WidgetBuilder> examples = {
  'colors': (context) {
    final colors = context.refractionColors;
    return _column([
      for (final (color, words) in [
        (colors.success, 'success'),
        (colors.primary, 'primary'),
        (colors.destructiveText, 'destructive'),
        (colors.warning, 'warning'),
        (colors.info, 'info'),
        (colors.pending, 'pending'),
        (colors.neutral, 'neutral'),
        (colors.mutedForeground, 'muted'),
      ])
        _line(RefractionLiveDot(color: color), words),
    ]);
  },
  'sizes': (_) => _column([
    for (final (size, words) in _sizes)
      _line(RefractionLiveDot(size: size), words),
  ]),
  'still': (context) => _column([
    for (final (size, words) in _sizes)
      _line(
        RefractionLiveDot(
          size: size,
          live: false,
          color: context.refractionColors.destructiveText,
        ),
        words,
      ),
  ]),
  'alone': (context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 24,
    children: [
      RefractionLiveDot(
        color: context.refractionColors.destructiveText,
        label: 'Recording',
      ),
      const RefractionLiveDot(label: 'Online', size: RefractionLiveDot.lg),
      RefractionLiveDot(
        color: context.refractionColors.mutedForeground,
        live: false,
        label: 'Offline',
        size: RefractionLiveDot.lg,
      ),
    ],
  ),
  'rtl': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: 320,
      child: _column([
        _line(
          RefractionLiveDot(color: context.refractionColors.destructiveText),
          'Recording',
        ),
        _line(
          RefractionLiveDot(
            live: false,
            color: context.refractionColors.mutedForeground,
          ),
          'Offline',
        ),
      ]),
    ),
  ),
};
