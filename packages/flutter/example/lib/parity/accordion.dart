import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _questions = [
  (
    'cancel',
    'Can I cancel at any time?',
    'Yes. Nothing is charged after that.',
  ),
  (
    'data',
    'Where is my data kept?',
    'In the region you choose for the workspace.',
  ),
  ('refunds', 'Do you offer refunds?', 'Within thirty days of a payment.'),
];

const _long = [
  (
    'export',
    'What happens to the letters, drawings and tables of a workspace when its last member leaves it?',
    'They are kept for ninety days. In that time anyone who was a member can ask for a copy of everything, and after it they are deleted for good.',
  ),
  ('short', 'Is there a free plan?', 'Yes.'),
];

List<RefractionAccordionItem> _items(
  List<(String, String, String)> items, [
  String? off,
]) => [
  for (final (value, title, text) in items)
    RefractionAccordionItem(
      value: value,
      enabled: value != off,
      title: Text(title),
      content: Text(text),
    ),
];

final Map<String, WidgetBuilder> examples = {
  'basic': (_) => RefractionAccordion(children: _items(_questions)),
  'multiple': (_) => RefractionAccordion(
    allowMultiple: true,
    initialValue: const ['cancel', 'data'],
    children: _items(_questions),
  ),
  'disabled': (_) => RefractionAccordion(children: _items(_questions, 'data')),
  'long': (_) => RefractionAccordion(
    initialValue: const ['export'],
    children: _items(_long),
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionAccordion(
      initialValue: const ['cancel'],
      children: _items(_questions),
    ),
  ),
};
