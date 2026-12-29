import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

void _nothing() {}
void _take(RefractionPinnedItem item) {}

const _items = [
  RefractionPinnedItem(
    id: 'a',
    author: 'Ada Lovelace',
    snippet: 'The review is on Thursday at ten.',
  ),
  RefractionPinnedItem(
    id: 'b',
    author: 'Grace Hopper',
    snippet: 'Please read the notes before we meet.',
  ),
  RefractionPinnedItem(
    id: 'c',
    author: 'Alan Turing',
    snippet: 'The room has changed to the second floor.',
  ),
];
const _long = [
  RefractionPinnedItem(
    id: 'a',
    author:
        'Augusta Ada King, Countess of Lovelace and first of the programmers',
    snippet:
        'The analytical engine weaves algebraical patterns just as the loom weaves flowers and leaves, and this line goes on and on.',
  ),
  RefractionPinnedItem(
    id: 'b',
    author: 'Grace Hopper',
    snippet: 'Please read the notes before we meet.',
  ),
];

const _three = RefractionPinnedBar(
  items: _items,
  onOpen: _take,
  onOpenList: _nothing,
  onUnpin: _take,
);

final Map<String, WidgetBuilder> examples = {
  'three': (context) => _three,
  'one': (context) => RefractionPinnedBar(
    items: [_items[0]],
    onOpen: _take,
    onOpenList: _nothing,
    onUnpin: _take,
  ),
  'long': (context) => const RefractionPinnedBar(
    items: _long,
    onOpen: _take,
    onOpenList: _nothing,
    onUnpin: _take,
  ),
  'without-actions': (context) => const RefractionPinnedBar(items: _items),
  'starts-collapsed': (context) => const RefractionPinnedBar(
    items: _items,
    initiallyCollapsed: true,
    onOpen: _take,
  ),
  'starts-second': (context) =>
      const RefractionPinnedBar(items: _items, initialIndex: 1, onOpen: _take),
  'empty': (context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      Text('Above'),
      RefractionPinnedBar(items: []),
      Text('Below'),
    ],
  ),
  'rtl': (context) =>
      const Directionality(textDirection: TextDirection.rtl, child: _three),
};
