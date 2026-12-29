import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _people = {
  'ada': 'Ada Lovelace',
  'grace': 'Grace Hopper',
  'alan': 'Alan Turing',
  'katherine': 'Katherine Johnson',
  'barbara': 'Barbara Liskov',
};
const _team = [
  RefractionHierarchyItem(id: 'ada'),
  RefractionHierarchyItem(id: 'grace', parentId: 'ada'),
  RefractionHierarchyItem(id: 'alan', parentId: 'ada'),
  RefractionHierarchyItem(id: 'katherine', parentId: 'grace'),
  RefractionHierarchyItem(id: 'barbara', parentId: 'grace'),
];

Widget _card(BuildContext context, String id) => Container(
  padding: const EdgeInsets.all(12),
  alignment: AlignmentDirectional.topStart,
  decoration: BoxDecoration(
    border: Border.all(color: context.refractionColors.border),
    borderRadius: BorderRadius.circular(8),
  ),
  child: Text(_people[id]!, style: const TextStyle(fontSize: 14)),
);

Widget _small({Axis orientation = Axis.vertical, double scale = 1}) =>
    RefractionHierarchyCanvas(
      items: _team,
      orientation: orientation,
      scale: scale,
      cardSize: const Size(140, 72),
      siblingGap: 16,
      levelGap: 40,
      padding: 16,
      itemBuilder: _card,
      semanticLabel: 'Team',
    );

final Map<String, WidgetBuilder> examples = {
  'default': (_) => const RefractionHierarchyCanvas(
    items: _team,
    itemBuilder: _card,
    semanticLabel: 'Team',
  ),
  'small': (_) => _small(),
  'horizontal': (_) => _small(orientation: Axis.horizontal),
  'scaled': (_) => _small(scale: 0.6),
  'forest': (_) => const RefractionHierarchyCanvas(
    items: [
      RefractionHierarchyItem(id: 'ada'),
      RefractionHierarchyItem(id: 'grace', parentId: 'ada'),
      RefractionHierarchyItem(id: 'alan'),
    ],
    cardSize: Size(140, 72),
    siblingGap: 16,
    levelGap: 40,
    padding: 16,
    itemBuilder: _card,
  ),
  'empty': (_) =>
      const RefractionHierarchyCanvas(items: [], itemBuilder: _card),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _small(orientation: Axis.horizontal),
  ),
};
