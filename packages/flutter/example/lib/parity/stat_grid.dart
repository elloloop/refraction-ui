import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

RefractionStatGridItem _item(
  String value,
  String label, {
  String? description,
  RefractionStatTone tone = RefractionStatTone.standard,
}) => RefractionStatGridItem(
  value: Text(value),
  label: Text(label),
  description: description == null ? null : Text(description),
  tone: tone,
);

final _figures = [
  _item('10k+', 'Students'),
  _item(r'$4.2M', 'Raised'),
  _item('99.9%', 'Uptime'),
];

final _dashboard = [
  _item(
    r'$48.2k',
    'Revenue',
    description: '+12% vs last month',
    tone: RefractionStatTone.positive,
  ),
  _item(
    r'$1,204',
    'Refunds',
    description: '+3% vs last month',
    tone: RefractionStatTone.negative,
  ),
  _item(
    '37',
    'Open tickets',
    description: '9 older than a week',
    tone: RefractionStatTone.caution,
  ),
  _item('1,284', 'Orders'),
];

final Map<String, WidgetBuilder> examples = {
  'plain': (_) => RefractionStatGrid(items: _figures),
  'cards': (_) => RefractionStatGrid(
    variant: RefractionStatGridVariant.card,
    layout: RefractionStatGridLayout.labelFirst,
    columns: RefractionStatGrid.auto,
    items: _dashboard,
  ),
  'tones': (_) => RefractionStatGrid(columns: 4, items: _dashboard),
  'one': (_) => RefractionStatGrid(
    items: [_item('42', 'Answers', description: 'Counted this week')],
  ),
  'two': (_) => RefractionStatGrid(
    variant: RefractionStatGridVariant.card,
    items: _figures.sublist(0, 2),
  ),
  'long': (_) => RefractionStatGrid(
    variant: RefractionStatGridVariant.card,
    items: [
      _item(
        '1,000,000,000,000,000,000,000',
        'Instructions carried out by the analytical engine since it started',
      ),
      _item(
        '7',
        'Short',
        description:
            'A line that explains at some length how this figure was counted, and from what.',
      ),
      _item('12', 'Teams'),
    ],
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionStatGrid(
      variant: RefractionStatGridVariant.card,
      items: _dashboard.sublist(0, 3),
    ),
  ),
  'empty': (_) => const Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      RefractionStatGrid(items: []),
      Text('Below an empty grid.'),
    ],
  ),
};
