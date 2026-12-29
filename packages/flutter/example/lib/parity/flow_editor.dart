import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _nodes = [
  FlowNode(id: 'start', x: 16, y: 40, width: 130, label: 'Order placed'),
  FlowNode(id: 'pay', x: 190, y: 130, width: 130, label: 'Take payment'),
  FlowNode(id: 'ship', x: 16, y: 240, width: 130, label: 'Ship it'),
];
const _edges = [
  FlowEdge(id: 'a', source: 'start', target: 'pay', label: 'then'),
  FlowEdge(id: 'b', source: 'pay', target: 'ship'),
];

class _Editable extends StatefulWidget {
  const _Editable();

  @override
  State<_Editable> createState() => _EditableState();
}

class _EditableState extends State<_Editable> {
  List<FlowNode> _places = _nodes;
  String? _chosen;

  @override
  Widget build(BuildContext context) => RefractionFlowEditor(
    nodes: _places,
    edges: _edges,
    selectedId: _chosen,
    onNodeClick: (id) => setState(() => _chosen = id),
    onNodeMove: (id, x, y) => setState(
      () => _places = [
        for (final node in _places)
          node.id == id ? node.copyWith(x: x, y: y) : node,
      ],
    ),
  );
}

final Map<String, WidgetBuilder> examples = {
  'still': (_) => const RefractionFlowEditor(
    nodes: _nodes,
    edges: _edges,
    selectedId: 'pay',
  ),
  'editable': (_) => const _Editable(),
  'clickable': (_) => RefractionFlowEditor(
    nodes: _nodes,
    edges: _edges,
    onNodeClick: (_) {},
    selectedId: 'start',
    size: RefractionFlowEditorSize.sm,
  ),
  'bare': (_) => const RefractionFlowEditor(
    nodes: [
      FlowNode(
        id: 'a',
        x: 16,
        y: 24,
        label:
            'A step with a very long name that has to wrap onto lines and then stop',
      ),
      FlowNode(id: 'b', x: 120, y: 140, label: 'Done'),
    ],
    edges: [
      FlowEdge(id: 'e', source: 'a', target: 'b', label: 'when approved'),
    ],
    showGrid: false,
    showControls: false,
    size: RefractionFlowEditorSize.sm,
  ),
  'empty': (_) => const RefractionFlowEditor(
    nodes: [],
    edges: [],
    size: RefractionFlowEditorSize.lg,
  ),
  'rtl': (_) => const Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionFlowEditor(nodes: _nodes, edges: _edges),
  ),
};
