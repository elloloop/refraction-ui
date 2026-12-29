import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _nodes = [
  GraphNode(
    id: 'count',
    x: 16,
    y: 40,
    label: 'Counting',
    state: GraphNodeState.mastered,
  ),
  GraphNode(
    id: 'add',
    x: 170,
    y: 40,
    label: 'Adding',
    state: GraphNodeState.inProgress,
  ),
  GraphNode(
    id: 'multiply',
    x: 16,
    y: 150,
    label: 'Multiplying',
    state: GraphNodeState.notStarted,
  ),
  GraphNode(
    id: 'fraction',
    x: 170,
    y: 150,
    label: 'Fractions',
    state: GraphNodeState.highlight,
  ),
];
const _edges = [
  GraphEdge(id: 'a', source: 'count', target: 'add'),
  GraphEdge(id: 'b', source: 'add', target: 'multiply'),
  GraphEdge(id: 'c', source: 'multiply', target: 'fraction'),
];

final Map<String, WidgetBuilder> examples = {
  'states': (_) => const RefractionGraphView(nodes: _nodes, edges: _edges),
  'legend': (_) =>
      const RefractionGraphView(nodes: _nodes, edges: _edges, showLegend: true),
  'clickable': (_) =>
      RefractionGraphView(nodes: _nodes, edges: _edges, onNodeClick: (_) {}),
  'plain': (_) => const RefractionGraphView(
    nodes: [
      GraphNode(
        id: 'a',
        x: 16,
        y: 30,
        label: 'Ada Lovelace wrote the first published computer program',
      ),
      GraphNode(id: 'b', x: 120, y: 160, label: 'Notes'),
      GraphNode(id: 'c', x: 600, y: 420, label: 'Far away'),
    ],
    edges: [
      GraphEdge(id: 'x', source: 'a', target: 'b'),
      GraphEdge(id: 'y', source: 'b', target: 'c'),
    ],
  ),
  'empty': (_) =>
      const RefractionGraphView(nodes: [], edges: [], showLegend: true),
  'rtl': (_) => const Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionGraphView(nodes: _nodes, edges: _edges, showLegend: true),
  ),
};
