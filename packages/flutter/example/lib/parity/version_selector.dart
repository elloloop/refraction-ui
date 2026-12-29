import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _versions = [
  RefractionVersionOption(value: '3.0', label: 'v3.0.0', isLatest: true),
  RefractionVersionOption(value: '2.4', label: 'v2.4.1'),
  RefractionVersionOption(value: '2.0', label: 'v2.0.0'),
  RefractionVersionOption(
    value: 'long',
    label: 'v1.0.0-beta.4 with the old storage format',
  ),
];

Widget _pick(
  String label, {
  String? chosen,
  bool invalid = false,
  bool disabled = false,
  RefractionSelectSize? size,
}) => RefractionVersionSelector(
  versions: _versions,
  semanticLabel: label,
  initialValue: chosen,
  invalid: invalid,
  disabled: disabled,
  size: size,
  onChanged: (_) {},
);

Widget _column(List<Widget> children) => SizedBox(
  width: 240,
  child: Column(
    spacing: 16,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: children,
  ),
);

final Map<String, WidgetBuilder> examples = {
  'states': (_) => _column([
    _pick('Version'),
    _pick('Current', chosen: '3.0'),
    _pick('Invalid', invalid: true),
    _pick('Disabled', chosen: '2.4', disabled: true),
    _pick('Long', chosen: 'long'),
  ]),
  'sizes': (_) => _column([
    _pick('Small', chosen: '3.0', size: RefractionSelectSize.sm),
    _pick('Default', chosen: '3.0'),
    _pick('Large', chosen: '3.0', size: RefractionSelectSize.lg),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([_pick('Version'), _pick('Current', chosen: '3.0')]),
  ),
};
