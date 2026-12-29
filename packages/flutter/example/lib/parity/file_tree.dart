import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _nodes = [
  RefractionFileTreeNode(
    id: 'src',
    label: 'src',
    children: [
      RefractionFileTreeNode(
        id: 'components',
        label: 'components',
        children: [RefractionFileTreeNode(id: 'button', label: 'button.ts')],
      ),
      RefractionFileTreeNode(id: 'index', label: 'index.ts'),
      RefractionFileTreeNode(id: 'secret', label: 'locked.ts', disabled: true),
    ],
  ),
  RefractionFileTreeNode(id: 'public', label: 'public', children: []),
  RefractionFileTreeNode(id: 'readme', label: 'README.md'),
];

const _long = [
  RefractionFileTreeNode(
    id: 'a',
    label:
        'a-folder-with-a-very-long-name-that-does-not-fit-on-a-narrow-screen-at-all',
    children: [
      RefractionFileTreeNode(
        id: 'b',
        label:
            'the-report-of-the-whole-year-written-by-ada-lovelace-and-grace-hopper.md',
      ),
    ],
  ),
];

const _basic = RefractionFileTree(
  nodes: _nodes,
  initialExpandedIds: {'src'},
  initialSelectedId: 'index',
  semanticLabel: 'Files',
);

final Map<String, WidgetBuilder> examples = {
  'basic': (_) => _basic,
  'closed': (_) =>
      const RefractionFileTree(nodes: _nodes, semanticLabel: 'Files'),
  'long': (_) => const RefractionFileTree(
    nodes: _long,
    initialExpandedIds: {'a'},
    initialSelectedId: 'b',
    semanticLabel: 'Files',
  ),
  'empty': (_) => const RefractionFileTree(nodes: [], semanticLabel: 'Files'),
  'rtl': (_) =>
      const Directionality(textDirection: TextDirection.rtl, child: _basic),
};
