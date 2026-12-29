import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

const _words = [
  'Mod',
  'Shift',
  'Alt',
  'Ctrl',
  'Meta',
  'Enter',
  'Backspace',
  'Delete',
  'Escape',
  'Tab',
  'ArrowUp',
  'ArrowDown',
  'ArrowLeft',
  'ArrowRight',
  'K',
];

const _apple = RefractionKeyPlatform.apple;
const _other = RefractionKeyPlatform.other;

Widget _row(List<Widget> children) => Wrap(
  spacing: 12,
  runSpacing: 12,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: children,
);

Widget _key(
  String word,
  RefractionKeyPlatform platform, {
  RefractionKeycapSize size = RefractionKeycapSize.md,
  bool pressed = false,
  bool highlighted = false,
  double? minWidth,
}) => RefractionKeycap(
  size: size,
  pressed: pressed,
  highlighted: highlighted,
  minWidth: minWidth,
  legend: RefractionKeyLegend(word, platform: platform),
);

Widget _large(Widget legend, {String? semanticLabel}) => RefractionKeycap(
  size: RefractionKeycapSize.lg,
  semanticLabel: semanticLabel,
  legend: legend,
);

final Map<String, WidgetBuilder> examples = {
  'sizes': (_) => _row([
    for (final size in RefractionKeycapSize.values)
      _key('K', _apple, size: size),
    for (final size in RefractionKeycapSize.values)
      _key('Enter', _other, size: size),
  ]),
  'apple': (_) => _row([for (final word in _words) _key(word, _apple)]),
  'other': (_) => _row([for (final word in _words) _key(word, _other)]),
  'states': (_) => _row([
    _key('A', _other),
    _key('B', _other, pressed: true),
    _key('C', _other, highlighted: true),
    _key('D', _other, pressed: true, highlighted: true),
    _key('Space', _other, size: RefractionKeycapSize.lg, minWidth: 160),
  ]),
  'legends': (_) => _row([
    _large(
      const RefractionKeyLegend(
        'Shift',
        side: RefractionKeySide.right,
        platform: _apple,
      ),
    ),
    _large(
      const RefractionKeyLegend(
        'Mod',
        show: RefractionKeyLegendShow.both,
        platform: _apple,
      ),
    ),
    _large(
      const RefractionKeyLegend(
        'Mod',
        show: RefractionKeyLegendShow.word,
        side: RefractionKeySide.left,
        platform: _other,
      ),
    ),
    _large(
      const RefractionKeyLegend(
        'Escape',
        show: RefractionKeyLegendShow.both,
        platform: _other,
      ),
    ),
    _large(
      const RefractionKeyLegend('Add', icon: PlusIcon(), platform: _other),
      semanticLabel: 'Add a line',
    ),
  ]),
  'text': (context) => Text.rich(
    TextSpan(
      style: RefractionTheme.of(
        context,
      ).data.resolvedTypography.body.copyWith(fontSize: 14, height: 20 / 14),
      children: [
        const TextSpan(text: 'Press '),
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: _key('Mod', _other, size: RefractionKeycapSize.sm),
        ),
        const TextSpan(text: ' and '),
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: _key('K', _other, size: RefractionKeycapSize.sm),
        ),
        const TextSpan(text: ' to search.'),
      ],
    ),
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: double.infinity,
      child: _row([
        _large(
          const RefractionKeyLegend(
            'Shift',
            side: RefractionKeySide.right,
            platform: _apple,
          ),
        ),
        _key('ArrowLeft', _other),
      ]),
    ),
  ),
};
