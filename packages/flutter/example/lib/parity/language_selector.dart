import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _languages = [
  LanguageOption(value: 'en', label: 'English'),
  LanguageOption(value: 'fr', label: 'Français'),
  LanguageOption(value: 'de', label: 'Deutsch'),
  LanguageOption(value: 'es', label: 'Español'),
  LanguageOption(value: 'pt', label: 'Português (Brasil)'),
];

const _regions = [
  LanguageOption(value: 'en', label: 'English', group: 'Europe'),
  LanguageOption(value: 'fr', label: 'Français', group: 'Europe'),
  LanguageOption(value: 'id', label: 'Bahasa Indonesia', group: 'Asia'),
  LanguageOption(value: 'vi', label: 'Tiếng Việt', group: 'Asia'),
  LanguageOption(value: 'eo', label: 'Esperanto'),
];

Widget _pick(
  String label, {
  List<String>? chosen,
  List<LanguageOption> options = _languages,
  bool multiple = false,
  bool invalid = false,
  bool disabled = false,
  RefractionSelectSize? size,
}) => RefractionLanguageSelector(
  options: options,
  semanticLabel: label,
  initialValue: chosen,
  multiple: multiple,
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
    _pick('Language'),
    _pick('Reading', chosen: ['fr']),
    _pick('Invalid', invalid: true),
    _pick('Disabled', chosen: ['de'], disabled: true),
  ]),
  'sizes': (_) => _column([
    _pick('Small', chosen: ['en'], size: RefractionSelectSize.sm),
    _pick('Default', chosen: ['en']),
    _pick('Large', chosen: ['en'], size: RefractionSelectSize.lg),
  ]),
  'multiple': (_) => _column([
    _pick('Spoken', chosen: ['en', 'fr'], multiple: true),
    _pick('Written', chosen: ['en', 'fr', 'de', 'es', 'pt'], multiple: true),
  ]),
  'groups': (_) => _column([
    _pick('Region', chosen: ['id'], options: _regions),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([
      _pick('Language'),
      _pick('Reading', chosen: ['fr']),
    ]),
  ),
};
