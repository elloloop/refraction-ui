import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _items = [
  RefractionTocItem(id: 'introduction', text: 'Introduction'),
  RefractionTocItem(id: 'installation', text: 'Installation'),
  RefractionTocItem(id: 'usage', text: 'Usage'),
];

const _deep = [
  RefractionTocItem(id: 'engine', text: 'The engine', level: 2),
  RefractionTocItem(id: 'store', text: 'The store', level: 3),
  RefractionTocItem(id: 'columns', text: 'Columns of wheels', level: 4),
  RefractionTocItem(id: 'mill', text: 'The mill', level: 3),
  RefractionTocItem(id: 'cards', text: 'The cards', level: 2),
];

const _long = [
  RefractionTocItem(
    id: 'translator',
    text: 'Notes by the translator on the sketch of the Analytical Engine',
  ),
  RefractionTocItem(
    id: 'numbers',
    text:
        'How the numbers of Bernoulli are worked out, one operation after another',
    level: 3,
  ),
  RefractionTocItem(id: 'end', text: 'Conclusion'),
];

void _go(String id) {}

Widget _contents(List<RefractionTocItem> items, String active) =>
    RefractionTableOfContents(
      items: items,
      activeId: active,
      onActiveIdChange: _go,
    );

final Map<String, WidgetBuilder> examples = {
  'basic': (_) => _contents(_items, 'introduction'),
  'deep': (_) => _contents(_deep, 'columns'),
  'unmarked': (_) => _contents(_items, ''),
  'long': (_) => SizedBox(width: 240, child: _contents(_long, 'numbers')),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: _contents(_deep, 'store'),
    ),
  ),
};
