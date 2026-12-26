import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  final nodes = [
    const FlowNode(id: '1', x: 50, y: 50, label: 'Node A'),
    const FlowNode(id: '2', x: 250, y: 150, label: 'Node B'),
  ];

  final edges = [
    const FlowEdge(id: 'e1', source: '1', target: '2', label: 'Connection'),
  ];

  testWidgets('RefractionFlowEditor renders nodes and edges labels', (
    WidgetTester tester,
  ) async {
    String? clickedNodeId;

    await tester.pumpWidget(
      buildTestApp(
        RefractionFlowEditor(
          nodes: nodes,
          edges: edges,
          onNodeClick: (id) => clickedNodeId = id,
        ),
      ),
    );

    // Verify nodes are displayed
    expect(find.text('Node A'), findsOneWidget);
    expect(find.text('Node B'), findsOneWidget);

    // Click on Node A
    await tester.tap(find.text('Node A'));
    await tester.pump();

    // Verify click callback was triggered
    expect(clickedNodeId, equals('1'));
  });

  testWidgets('RefractionFlowEditor respects custom renderNode callback', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        RefractionFlowEditor(
          nodes: nodes,
          edges: edges,
          renderNode: (node) => Text('Custom ${node.label}'),
        ),
      ),
    );

    // Verify custom node rendering is active
    expect(find.text('Custom Node A'), findsOneWidget);
    expect(find.text('Custom Node B'), findsOneWidget);
    expect(find.text('Node A'), findsNothing);
  });

  expectReadableInEveryTheme(
    'a flow editor with a selected node',
    () => SizedBox(
      width: 460,
      height: 260,
      child: RefractionFlowEditor(
        nodes: nodes,
        edges: edges,
        selectedId: '2',
        onNodeClick: (_) {},
      ),
    ),
    size: const Size(500, 300),
  );

  testWidgets('a line has an arrowhead at its target, in its own colour', (
    tester,
  ) async {
    const color = Color(0xFF112233);
    await tester.pumpWidget(
      buildTestApp(
        RefractionFlowEditor(
          nodes: nodes,
          edges: edges,
          style: const RefractionFlowEditorStyle(edgeColor: color),
        ),
      ),
    );
    final lines = find.byWidgetPredicate(
      (widget) => widget is CustomPaint && '${widget.painter}'.contains('Edge'),
    );
    // The middle of the left side of the second node is at (250, 174).
    expect(
      lines,
      paints..path(
        color: color,
        strokeWidth: 1.5,
        includes: const [Offset(246, 176)],
        excludes: const [Offset(251, 174)],
      ),
    );
    // One path for both, or a see-through line would show under its head.
    expect(lines, paintsExactlyCountTimes(#drawPath, 1));
  });

  testWidgets('a drag moves the node, at the zoom of the canvas', (
    tester,
  ) async {
    var place = const Offset(300, 200);
    await tester.pumpWidget(
      buildTestApp(
        StatefulBuilder(
          builder: (context, setState) => RefractionFlowEditor(
            nodes: [FlowNode(id: 'a', x: place.dx, y: place.dy, label: 'Node')],
            edges: const [],
            onNodeMove: (id, x, y) => setState(() => place = Offset(x, y)),
          ),
        ),
      ),
    );
    Future<Offset> drag() async {
      final before = tester.getCenter(find.text('Node'));
      final gesture = await tester.startGesture(
        before,
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(20, 0));
      await tester.pump();
      final start = place;
      await gesture.moveBy(const Offset(50, 25));
      await tester.pump();
      await gesture.up();
      return place - start;
    }

    expect(await drag(), const Offset(50, 25));
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(await drag(), const Offset(40, 20));
  });

  testWidgets('a node left of the start of the canvas can be clicked', (
    tester,
  ) async {
    String? clicked;
    await tester.pumpWidget(
      buildTestApp(
        RefractionFlowEditor(
          nodes: const [
            FlowNode(id: 'far', x: -200, y: -60, label: 'Far'),
            FlowNode(id: 'near', x: 40, y: 40, label: 'Near'),
          ],
          edges: const [],
          onNodeClick: (id) => clicked = id,
        ),
      ),
    );
    await tester.dragFrom(const Offset(500, 400), const Offset(300, 100));
    await tester.pump();
    await tester.tap(find.text('Far'));
    expect(clicked, 'far');
  });

  testWidgets('the keyboard chooses a node and moves it', (tester) async {
    final semantics = tester.ensureSemantics();
    String? clicked;
    Offset? moved;
    await tester.pumpWidget(
      buildTestApp(
        RefractionFlowEditor(
          nodes: const [FlowNode(id: 'a', x: 48, y: 48, label: 'Node')],
          edges: const [],
          selectedId: 'a',
          showControls: false,
          onNodeClick: (id) => clicked = id,
          onNodeMove: (id, x, y) => moved = Offset(x, y),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Node')),
      isSemantics(label: 'Node', isButton: true, isSelected: true),
    );
    // The first stop is the canvas, the second the node.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(clicked, 'a');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(moved, const Offset(56, 48));
    semantics.dispose();
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final tokens = RefractionThemeData.minimalLight();
    Color? fill() =>
        (tester
                    .widget<AnimatedContainer>(
                      find
                          .ancestor(
                            of: find.text('Node A'),
                            matching: find.byType(AnimatedContainer),
                          )
                          .first,
                    )
                    .decoration!
                as BoxDecoration)
            .color;
    Future<void> show(
      RefractionThemeData data, [
      RefractionFlowEditorStyle? style,
    ]) => tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: Scaffold(
            body: RefractionFlowEditor(
              nodes: nodes,
              edges: edges,
              style: style,
            ),
          ),
        ),
      ),
    );
    final branded = tokens.copyWith(
      componentStyles: const [RefractionFlowEditorStyle(nodeBackground: brand)],
    );

    await show(tokens);
    expect(fill(), tokens.colors.card);
    await show(branded);
    expect(fill(), brand);
    await show(branded, const RefractionFlowEditorStyle(nodeBackground: own));
    expect(fill(), own);
  });
}
