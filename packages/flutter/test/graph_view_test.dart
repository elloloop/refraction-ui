import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

import 'line_icon_find.dart';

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
    const GraphNode(
      id: '1',
      x: 100,
      y: 100,
      label: 'Node A',
      state: GraphNodeState.mastered,
    ),
    const GraphNode(
      id: '2',
      x: 300,
      y: 200,
      label: 'Node B',
      state: GraphNodeState.inProgress,
    ),
  ];

  final edges = [const GraphEdge(id: 'e1', source: '1', target: '2')];

  testWidgets('RefractionGraphView renders nodes and handles click', (
    WidgetTester tester,
  ) async {
    GraphNode? clickedNode;

    await tester.pumpWidget(
      buildTestApp(
        RefractionGraphView(
          nodes: nodes,
          edges: edges,
          onNodeClick: (node) => clickedNode = node,
        ),
      ),
    );

    // Verify node labels are rendered
    expect(find.text('Node A'), findsOneWidget);
    expect(find.text('Node B'), findsOneWidget);

    // Click Node B
    await tester.tap(find.text('Node B'));
    await tester.pump();

    // Verify click callback was triggered with correct node
    expect(clickedNode, isNotNull);
    expect(clickedNode!.id, equals('2'));
  });

  testWidgets('RefractionGraphView renders legend when showLegend is true', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        RefractionGraphView(nodes: nodes, edges: edges, showLegend: true),
      ),
    );

    // Verify legend states with counts are displayed
    expect(find.text('Mastered'), findsOneWidget);
    expect(find.text('In Progress'), findsOneWidget);

    // Count is shown in the legend chip
    expect(
      find.text('1'),
      findsNWidgets(2),
    ); // One for Mastered (1), one for In Progress (1)
  });

  const everyState = [
    GraphNode(
      id: 'a',
      x: 70,
      y: 40,
      label: 'Arrays',
      state: GraphNodeState.mastered,
    ),
    GraphNode(
      id: 'b',
      x: 200,
      y: 40,
      label: 'Sorting',
      state: GraphNodeState.inProgress,
    ),
    GraphNode(id: 'c', x: 70, y: 120, label: 'Graphs'),
    GraphNode(
      id: 'd',
      x: 200,
      y: 120,
      label: 'Trees',
      state: GraphNodeState.highlight,
    ),
  ];

  for (final click in [true, false]) {
    expectReadableInEveryTheme(
      'a graph ${click ? 'to click' : 'to read'}',
      () => SizedBox(
        width: 480,
        height: 280,
        child: RefractionGraphView(
          nodes: everyState,
          edges: const [GraphEdge(id: '1', source: 'a', target: 'c')],
          showLegend: true,
          onNodeClick: click ? (_) {} : null,
        ),
      ),
      size: const Size(520, 320),
    );
  }

  testWidgets('a node says its state, and is a button only with a click', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    Future<void> show(ValueChanged<GraphNode>? onNodeClick) =>
        tester.pumpWidget(
          buildTestApp(
            RefractionGraphView(
              nodes: everyState,
              edges: const [],
              onNodeClick: onNodeClick,
            ),
          ),
        );

    await show(null);
    expect(
      tester.getSemantics(find.text('Arrays')),
      isSemantics(label: 'Arrays', hint: 'Mastered', isButton: false),
    );
    await show((_) {});
    expect(
      tester.getSemantics(find.text('Arrays')),
      isSemantics(label: 'Arrays', hint: 'Mastered', isButton: true),
    );
    semantics.dispose();
  });

  testWidgets('keeps a node with a long name inside the graph', (tester) async {
    const name = 'A name of a node that is much longer than most names are';
    await tester.pumpWidget(
      buildTestApp(
        const RefractionGraphView(
          nodes: [
            GraphNode(id: '1', x: 0, y: 0, label: 'Short'),
            GraphNode(id: '2', x: 600, y: 300, label: name),
          ],
          edges: [],
        ),
      ),
    );
    await tester.tap(findLineIcon(RefractionIcons.canvasFit));
    await tester.pumpAndSettle();
    final graph = tester.getRect(find.byType(RefractionGraphView));
    final node = tester.getRect(find.text(name));
    expect(graph.contains(node.topLeft), isTrue);
    expect(graph.contains(node.bottomRight), isTrue);
  });

  testWidgets('a line has an arrowhead that ends above its target', (
    tester,
  ) async {
    const color = Color(0xFF112233);
    for (final textScale in [1.0, 2.0]) {
      await tester.pumpWidget(
        buildTestApp(
          MediaQuery.withClampedTextScaling(
            minScaleFactor: textScale,
            child: RefractionGraphView(
              nodes: nodes,
              edges: edges,
              style: const RefractionGraphViewStyle(edgeColor: color),
            ),
          ),
        ),
      );
      final lines = find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint && '${widget.painter}'.contains('Edge'),
      );
      final chip = tester.getRect(
        find.ancestor(
          of: find.text('Node B'),
          matching: find.byType(AnimatedContainer),
        ),
      );
      // The second node is at (300, 200); 3 is for the glow of a highlight.
      final tip = 200 - chip.height / 2 - 3;
      expect(
        lines,
        paints..path(
          color: color,
          strokeWidth: 1.5,
          includes: [Offset(302, tip - 4)],
          excludes: [Offset(300, tip + 1)],
        ),
      );
      // One path for both, or a see-through line would show under its head.
      expect(lines, paintsExactlyCountTimes(#drawPath, 1));
    }
  });

  testWidgets('the legend fits a narrow graph, and an empty one has none', (
    tester,
  ) async {
    Future<void> show(List<GraphNode> nodes) => tester.pumpWidget(
      buildTestApp(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            height: 300,
            child: RefractionGraphView(
              nodes: nodes,
              edges: const [],
              showLegend: true,
            ),
          ),
        ),
      ),
    );

    await show(everyState);
    expect(
      tester.getRect(find.text('Mastered')).right,
      lessThan(
        tester.getRect(findLineIcon(RefractionIcons.canvasZoomOut)).left,
      ),
    );
    await show(const []);
    expect(find.text('Mastered'), findsNothing);
  });

  testWidgets('the states, the legend and the buttons speak your words', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(
        RefractionGraphView(nodes: nodes, edges: edges, showLegend: true),
      ),
    );
    expect(find.bySemanticsLabel('Knowledge graph'), findsOneWidget);
    expect(find.bySemanticsLabel('Graph legend'), findsOneWidget);

    await tester.pumpWidget(
      buildTestApp(
        RefractionGraphView(
          nodes: nodes,
          edges: edges,
          showLegend: true,
          semanticLabel: 'Wissen',
          labels: const RefractionGraphViewLabels(
            mastered: 'Gemeistert',
            inProgress: 'In Arbeit',
            legend: 'Legende',
            zoomIn: 'Vergrößern',
          ),
        ),
      ),
    );
    expect(find.text('Gemeistert'), findsOneWidget);
    expect(find.text('In Arbeit'), findsOneWidget);
    expect(find.text('Mastered'), findsNothing);
    for (final name in ['Wissen', 'Legende', 'Vergrößern', 'Zoom out']) {
      expect(find.bySemanticsLabel(name), findsOneWidget, reason: name);
    }
    expect(
      tester.getSemantics(find.text('Node A')),
      isSemantics(label: 'Node A', hint: 'Gemeistert'),
    );
    semantics.dispose();
  });

  testWidgets('in a page that scrolls it is 320 high, or what a style says', (
    tester,
  ) async {
    Future<double> height([RefractionGraphViewStyle? style]) async {
      await tester.pumpWidget(
        buildTestApp(
          SingleChildScrollView(
            child: RefractionGraphView(
              nodes: nodes,
              edges: edges,
              style: style,
            ),
          ),
        ),
      );
      return tester.getSize(find.byType(RefractionGraphView)).height;
    }

    expect(await height(), 320);
    expect(await height(const RefractionGraphViewStyle(height: 200)), 200);
  });

  testWidgets('a style can say how long a node takes to change', (
    tester,
  ) async {
    Future<Duration> duration([RefractionGraphViewStyle? style]) async {
      await tester.pumpWidget(
        buildTestApp(
          RefractionGraphView(nodes: nodes, edges: edges, style: style),
        ),
      );
      return tester
          .widget<AnimatedContainer>(
            find.ancestor(
              of: find.text('Node A'),
              matching: find.byType(AnimatedContainer),
            ),
          )
          .duration;
    }

    expect(await duration(), RefractionThemeData.minimalLight().motionDuration);
    const quick = Duration(milliseconds: 40);
    expect(
      await duration(const RefractionGraphViewStyle(duration: quick)),
      quick,
    );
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
                      find.ancestor(
                        of: find.text('Node A'),
                        matching: find.byType(AnimatedContainer),
                      ),
                    )
                    .decoration!
                as BoxDecoration)
            .color;
    Future<void> show(
      RefractionThemeData data, [
      RefractionGraphViewStyle? style,
    ]) => tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: Scaffold(
            body: RefractionGraphView(nodes: nodes, edges: edges, style: style),
          ),
        ),
      ),
    );
    final branded = tokens.copyWith(
      componentStyles: const [
        RefractionGraphViewStyle(mastered: GraphNodeColors(background: brand)),
      ],
    );

    await show(tokens);
    expect(fill(), tokens.colors.primary);
    await show(branded);
    expect(fill(), brand);
    await show(
      branded,
      const RefractionGraphViewStyle(
        mastered: GraphNodeColors(background: own),
      ),
    );
    expect(fill(), own);
  });

  testWidgets('a node changes at once for one who asks for less motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: RefractionGraphView(nodes: nodes, edges: edges),
        ),
      ),
    );
    for (final box in tester.widgetList<AnimatedContainer>(
      find.ancestor(
        of: find.text('Node A'),
        matching: find.byType(AnimatedContainer),
      ),
    )) {
      expect(box.duration, Duration.zero);
    }
    expect(
      find.ancestor(
        of: find.text('Node A'),
        matching: find.byType(AnimatedContainer),
      ),
      findsWidgets,
    );
  });
}
