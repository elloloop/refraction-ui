import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _names = {
  'ada': 'Ada Lovelace',
  'alan': 'Alan Turing',
  'grace': 'Grace Hopper',
  'edsger': 'Edsger Dijkstra',
};

const _items = [
  RefractionHierarchyItem(id: 'ada'),
  RefractionHierarchyItem(id: 'alan', parentId: 'ada'),
  RefractionHierarchyItem(id: 'grace', parentId: 'ada'),
  RefractionHierarchyItem(id: 'edsger', parentId: 'alan'),
];

Widget _person(BuildContext context, String id) => DecoratedBox(
  decoration: BoxDecoration(
    color: context.refractionColors.card,
    borderRadius: BorderRadius.circular(context.refractionTheme.radiusLg),
    border: Border.all(color: context.refractionColors.border),
  ),
  child: Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        _names[id]!,
        textAlign: TextAlign.center,
        style: context.refractionTheme.textStyle.copyWith(fontSize: 14),
      ),
    ),
  ),
);

@widgetbook.UseCase(name: 'Top to bottom', type: RefractionHierarchyCanvas)
Widget defaultHierarchyCanvas(BuildContext context) => const SizedBox(
  width: 420,
  height: 260,
  child: RefractionHierarchyCanvas(
    semanticLabel: 'Organization',
    items: _items,
    itemBuilder: _person,
    cardSize: Size(150, 56),
    levelGap: 32,
    padding: 12,
  ),
);

@widgetbook.UseCase(name: 'Start to end', type: RefractionHierarchyCanvas)
Widget sidewaysHierarchyCanvas(BuildContext context) => const SizedBox(
  width: 420,
  height: 180,
  child: RefractionHierarchyCanvas(
    semanticLabel: 'Organization',
    items: _items,
    itemBuilder: _person,
    orientation: Axis.horizontal,
    cardSize: Size(120, 48),
    siblingGap: 16,
    levelGap: 24,
    padding: 12,
  ),
);
