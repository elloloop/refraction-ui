import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(List<Widget> children) => ConstrainedBox(
  constraints: const BoxConstraints(maxWidth: 320),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: children,
  ),
);

Widget _line(Widget bars, String words) => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 12,
  children: [bars, Text(words)],
);

const _levels = [
  0.1,
  0.3,
  0.55,
  0.8,
  1.0,
  0.7,
  0.45,
  0.9,
  0.6,
  0.35,
  0.2,
  0.05,
];
final _flat = List<double>.filled(15, 1);

final Map<String, WidgetBuilder> examples = {
  'given': (_) => _column([
    const RefractionLevelBars(levels: _levels, label: 'Recording level'),
    RefractionLevelBars(levels: _flat),
    RefractionLevelBars(levels: _flat, taper: true),
    const RefractionLevelBars(levels: _levels, taper: true),
  ]),
  'colors': (context) {
    final colors = context.refractionColors;
    return _column([
      for (final (color, words) in [
        (colors.primary, 'primary'),
        (colors.foreground, 'foreground'),
        (colors.success, 'success'),
        (colors.destructiveText, 'destructive'),
        (colors.warning, 'warning'),
        (colors.info, 'info'),
        (colors.pending, 'pending'),
        (colors.neutral, 'neutral'),
        (colors.mutedForeground, 'muted'),
      ])
        _line(RefractionLevelBars(levels: _levels, color: color), words),
    ]);
  },
  'sizes': (_) => _column(const [
    RefractionLevelBars(levels: _levels, height: 12, barWidth: 2, gap: 1),
    RefractionLevelBars(levels: _levels, height: 48, barWidth: 6, gap: 3),
    RefractionLevelBars(levels: _levels, height: 96, barWidth: 12, gap: 8),
    RefractionLevelBars(levels: _levels, gap: 0),
  ]),
  'edges': (_) => _column([
    _line(
      const RefractionLevelBars(
        levels: [2, -1, double.nan, 0.02, 0, 0.5],
        label: 'Odd readings',
      ),
      'Odd readings',
    ),
    _line(const RefractionLevelBars(levels: [0, 0, 0, 0]), 'Silent'),
    _line(const RefractionLevelBars(levels: []), 'Empty'),
  ]),
  'live': (context) => _column([
    const RefractionLiveLevelBars(level: 0.6, label: 'Microphone level'),
    const RefractionLiveLevelBars(level: 0),
    RefractionLiveLevelBars(
      level: 1,
      bars: 32,
      height: 40,
      color: context.refractionColors.destructiveText,
    ),
  ]),
  'live-first': (_) => _column(const [
    RefractionLiveLevelBars(
      level: 0.8,
      interval: Duration(minutes: 1),
      label: 'Microphone level',
    ),
    RefractionLiveLevelBars(
      level: 0.8,
      interval: Duration(minutes: 1),
      bars: 6,
      barWidth: 8,
      gap: 4,
    ),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: 320,
      child: _column([
        _line(const RefractionLevelBars(levels: _levels), 'Recording level'),
        const RefractionLiveLevelBars(
          level: 0.8,
          interval: Duration(minutes: 1),
        ),
      ]),
    ),
  ),
};
