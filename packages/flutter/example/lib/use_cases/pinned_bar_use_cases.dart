import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _items = [
  RefractionPinnedItem(
    id: '1',
    author: 'Ada Lovelace',
    snippet: 'The review is on Thursday at 10. Bring your notes.',
  ),
  RefractionPinnedItem(
    id: '2',
    author: 'Grace Hopper',
    snippet: 'The build is green again.',
  ),
  RefractionPinnedItem(
    id: '3',
    author: 'Alan Turing',
    snippet: 'Please read the plan before you comment on it.',
  ),
];

@widgetbook.UseCase(name: 'Default', type: RefractionPinnedBar)
Widget defaultPinnedBar(BuildContext context) => SizedBox(
  width: 640,
  child: RefractionPinnedBar(
    items: _items,
    onOpen: (_) {},
    onOpenList: () {},
    onUnpin: (_) {},
  ),
);

@widgetbook.UseCase(name: 'In a narrow place', type: RefractionPinnedBar)
Widget narrowPinnedBar(BuildContext context) => SizedBox(
  width: 340,
  child: RefractionPinnedBar(
    items: _items,
    initialIndex: 1,
    onOpen: (_) {},
    onOpenList: () {},
    onUnpin: (_) {},
  ),
);

@widgetbook.UseCase(name: 'Small', type: RefractionPinnedBar)
Widget collapsedPinnedBar(BuildContext context) => const SizedBox(
  width: 340,
  child: RefractionPinnedBar(items: _items, initiallyCollapsed: true),
);
