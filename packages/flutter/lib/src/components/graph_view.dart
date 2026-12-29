import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../internal/canvas_frame.dart';
import '../internal/canvas_layer.dart';
import '../internal/card_surface.dart';
import '../internal/focus_ring.dart';
import '../internal/press_look.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'infinite_canvas.dart';

/// Visual mastery state of a node in the knowledge graph.
enum GraphNodeState { mastered, inProgress, notStarted, highlight }

/// A concept node in the knowledge / dependency graph.
class GraphNode {
  final String id;
  final double x;
  final double y;
  final String label;
  final GraphNodeState state;

  const GraphNode({
    required this.id,
    required this.x,
    required this.y,
    required this.label,
    this.state = GraphNodeState.notStarted,
  });
}

/// A directed edge connecting two nodes.
class GraphEdge {
  final String id;
  final String source;
  final String target;

  const GraphEdge({
    required this.id,
    required this.source,
    required this.target,
  });
}

/// The words of a [RefractionGraphView]: its states, its legend and the names of
/// its zoom buttons.
class RefractionGraphViewLabels extends RefractionInfiniteCanvasLabels {
  /// The name of [GraphNodeState.mastered].
  final String mastered;

  /// The name of [GraphNodeState.inProgress].
  final String inProgress;

  /// The name of [GraphNodeState.notStarted].
  final String notStarted;

  /// The name of [GraphNodeState.highlight].
  final String highlight;

  /// The name of the legend, which only a screen reader says.
  final String legend;

  /// Creates the words of a graph, in English unless told otherwise.
  const RefractionGraphViewLabels({
    super.zoomControls,
    super.zoomOut,
    super.zoomIn,
    super.fit,
    this.mastered = 'Mastered',
    this.inProgress = 'In Progress',
    this.notStarted = 'Not Started',
    this.highlight = 'Highlight',
    this.legend = 'Graph legend',
  });

  /// The name of [state].
  String of(GraphNodeState state) => switch (state) {
    GraphNodeState.mastered => mastered,
    GraphNodeState.inProgress => inProgress,
    GraphNodeState.notStarted => notStarted,
    GraphNodeState.highlight => highlight,
  };
}

/// The colours of a node in one state. What is left out comes from the theme.
class GraphNodeColors {
  /// The fill.
  final Color? background;

  /// The text.
  final Color? foreground;

  /// The line around it.
  final Color? border;

  const GraphNodeColors({this.background, this.foreground, this.border});
}

/// The look of a [RefractionGraphView].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionGraphViewStyle
    extends RefractionComponentStyle<RefractionGraphViewStyle> {
  /// The canvas.
  final Color? background;

  /// The line around the graph.
  final Color? borderColor;

  /// The width of the lines around the graph and its nodes.
  final double? borderWidth;

  /// The corners of the graph.
  final BorderRadius? borderRadius;

  /// How high the graph is in a page that scrolls. Elsewhere it is as high as
  /// there is room.
  final double? height;

  /// How long a node takes from one look to the next.
  final Duration? duration;

  /// The grid and the zoom buttons.
  final RefractionInfiniteCanvasStyle? canvas;

  /// The lines between nodes, with their arrowheads.
  final Color? edgeColor;

  /// The width of those lines.
  final double? edgeWidth;

  /// The room around the text of a node.
  final EdgeInsetsGeometry? nodePadding;

  /// The corners of a node.
  final BorderRadius? nodeBorderRadius;

  /// The text of a node; its colour is that of the state.
  final TextStyle? nodeTextStyle;

  /// The shadow of a node.
  final List<BoxShadow>? nodeShadow;

  /// A node that is mastered.
  final GraphNodeColors? mastered;

  /// A node that is in progress.
  final GraphNodeColors? inProgress;

  /// A node that is not started.
  final GraphNodeColors? notStarted;

  /// A node to look at.
  final GraphNodeColors? highlight;

  /// The glow around a node to look at.
  final List<BoxShadow>? highlightShadow;

  /// The panel of the legend.
  final Color? legendBackground;

  /// The line around the legend.
  final Color? legendBorderColor;

  /// The corners of the legend.
  final BorderRadius? legendBorderRadius;

  /// The shadow of the legend.
  final List<BoxShadow>? legendShadow;

  /// The names of the states.
  final TextStyle? legendTextStyle;

  /// How many nodes are in a state.
  final TextStyle? legendCountStyle;

  /// The focus ring of a node.
  final Color? focusRingColor;

  /// The width of that ring.
  final double? focusRingWidth;

  /// Creates a style. Everything is optional.
  const RefractionGraphViewStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.height,
    this.duration,
    this.canvas,
    this.edgeColor,
    this.edgeWidth,
    this.nodePadding,
    this.nodeBorderRadius,
    this.nodeTextStyle,
    this.nodeShadow,
    this.mastered,
    this.inProgress,
    this.notStarted,
    this.highlight,
    this.highlightShadow,
    this.legendBackground,
    this.legendBorderColor,
    this.legendBorderRadius,
    this.legendShadow,
    this.legendTextStyle,
    this.legendCountStyle,
    this.focusRingColor,
    this.focusRingWidth,
  });

  @override
  RefractionGraphViewStyle merge(RefractionGraphViewStyle? other) {
    if (other == null) return this;
    return RefractionGraphViewStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      height: height ?? other.height,
      duration: duration ?? other.duration,
      canvas: canvas?.merge(other.canvas) ?? other.canvas,
      edgeColor: edgeColor ?? other.edgeColor,
      edgeWidth: edgeWidth ?? other.edgeWidth,
      nodePadding: nodePadding ?? other.nodePadding,
      nodeBorderRadius: nodeBorderRadius ?? other.nodeBorderRadius,
      nodeTextStyle: other.nodeTextStyle?.merge(nodeTextStyle) ?? nodeTextStyle,
      nodeShadow: nodeShadow ?? other.nodeShadow,
      mastered: mastered ?? other.mastered,
      inProgress: inProgress ?? other.inProgress,
      notStarted: notStarted ?? other.notStarted,
      highlight: highlight ?? other.highlight,
      highlightShadow: highlightShadow ?? other.highlightShadow,
      legendBackground: legendBackground ?? other.legendBackground,
      legendBorderColor: legendBorderColor ?? other.legendBorderColor,
      legendBorderRadius: legendBorderRadius ?? other.legendBorderRadius,
      legendShadow: legendShadow ?? other.legendShadow,
      legendTextStyle:
          other.legendTextStyle?.merge(legendTextStyle) ?? legendTextStyle,
      legendCountStyle:
          other.legendCountStyle?.merge(legendCountStyle) ?? legendCountStyle,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      focusRingWidth: focusRingWidth ?? other.focusRingWidth,
    );
  }
}

/// GraphView — a read-only knowledge / dependency graph.
class RefractionGraphView extends StatelessWidget {
  /// Nodes to render.
  final List<GraphNode> nodes;

  /// Directed edges connecting nodes.
  final List<GraphEdge> edges;

  /// Called when a node is clicked. With it the nodes are buttons.
  final ValueChanged<GraphNode>? onNodeClick;

  /// Show a legend summarising mastery-state counts.
  final bool showLegend;

  /// What a screen reader calls the graph.
  final String semanticLabel;

  /// The names of the states, of the legend and of the zoom buttons.
  final RefractionGraphViewLabels labels;

  /// The look of this one graph. What it leaves out comes from the
  /// [RefractionGraphViewStyle] of the theme, and then from its tokens.
  final RefractionGraphViewStyle? style;

  const RefractionGraphView({
    super.key,
    required this.nodes,
    required this.edges,
    this.onNodeClick,
    this.showLegend = false,
    this.semanticLabel = 'Knowledge graph',
    this.labels = const RefractionGraphViewLabels(),
    this.style,
  });

  /// The box around the nodes, each as large as its name makes it.
  CanvasBounds _bounds(BuildContext context, RefractionGraphViewStyle? style) {
    Rect? all;
    for (final node in nodes) {
      final size = _nodeSize(context, node.label, style);
      final box = Rect.fromCenter(
        center: Offset(node.x, node.y),
        width: size.width,
        height: size.height,
      );
      all = all?.expandToInclude(box) ?? box;
    }
    return CanvasBounds(
      minX: all?.left ?? 0,
      minY: all?.top ?? 0,
      maxX: all?.right ?? 0,
      maxY: all?.bottom ?? 0,
    );
  }

  static Size _nodeSize(
    BuildContext context,
    String label,
    RefractionGraphViewStyle? style,
  ) {
    final theme = context.refractionTheme;
    final direction = Directionality.of(context);
    final text = TextPainter(
      text: TextSpan(
        text: label,
        style: DefaultTextStyle.of(
          context,
        ).style.merge(_nodeTextStyle(theme, style)),
      ),
      textDirection: direction,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final padding = _nodePadding(style).resolve(direction);
    final line = (style?.borderWidth ?? CanvasFrame.lineWidth(context)) * 2;
    final size = Size(
      text.width + padding.horizontal + line,
      text.height + padding.vertical + line,
    );
    text.dispose();
    return size;
  }

  /// How far above the middle of a node an arrow to it ends, or it would be
  /// hidden behind that node: half its height, and the glow of a highlight.
  static double _nodeReach(
    BuildContext context,
    RefractionGraphViewStyle? style,
  ) => _nodeSize(context, ' ', style).height / 2 + _glow;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final background = style?.background ?? colors.background;
    final bounds = _bounds(context, style);

    return CanvasFrame(
      semanticLabel: semanticLabel,
      background: background,
      borderColor: style?.borderColor,
      borderWidth: style?.borderWidth ?? CanvasFrame.lineWidth(context),
      borderRadius: style?.borderRadius,
      height: style?.height ?? 320,
      child: Stack(
        children: [
          Positioned.fill(
            child: RefractionInfiniteCanvas(
              showGrid: true,
              showControls: true,
              contentBounds: bounds,
              labels: labels,
              style:
                  style?.canvas?.merge(
                    RefractionInfiniteCanvasStyle(background: background),
                  ) ??
                  RefractionInfiniteCanvasStyle(background: background),
              child: CanvasLayer(
                bounds: bounds,
                lines: _GraphEdgePainter(
                  nodes: nodes,
                  edges: edges,
                  color:
                      style?.edgeColor ??
                      colors.mutedForeground.withValues(alpha: 0.5),
                  width: style?.edgeWidth ?? 1.5,
                  nodeReach: _nodeReach(context, style),
                ),
                nodes: [
                  for (final node in nodes)
                    (
                      at: Offset(node.x, node.y),
                      key: ValueKey(node.id),
                      child: FractionalTranslation(
                        translation: const Offset(-0.5, -0.5),
                        // Tab goes to the nodes in the order of the list.
                        child: FocusTraversalOrder(
                          order: NumericFocusOrder(
                            1 + nodes.indexOf(node) / nodes.length,
                          ),
                          child: _GraphNodeChip(
                            node: node,
                            state: labels.of(node.state),
                            style: style,
                            onPressed: onNodeClick == null
                                ? null
                                : () => onNodeClick!(node),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (showLegend && nodes.isNotEmpty)
            PositionedDirectional(
              bottom: theme.spacingMd,
              start: theme.spacingMd,
              // Clear of the zoom buttons in the other corner.
              end:
                  theme.spacingMd +
                  (CanvasFrame.usesFinger(context) ? 164 : 120),
              child: Align(
                alignment: AlignmentDirectional.bottomStart,
                heightFactor: 1,
                child: _legend(context, style),
              ),
            ),
        ],
      ),
    );
  }

  Widget _legend(BuildContext context, RefractionGraphViewStyle? style) {
    final theme = context.refractionTheme;
    final typography = theme.resolvedTypography;
    final text = typography.caption
        .copyWith(color: theme.colors.cardForeground)
        .merge(style?.legendTextStyle);
    final countText = typography.caption
        .copyWith(
          color: theme.colors.mutedForeground,
          fontFeatures: const [FontFeature.tabularFigures()],
        )
        .merge(style?.legendCountStyle);

    final lineWidth = style?.borderWidth ?? CanvasFrame.lineWidth(context);

    Widget entry(GraphNodeState state, int count) {
      final look = _GraphNodeLook.of(context, state, style);
      return MergeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: look.background,
                border: _line(look.border, lineWidth),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(child: Text(labels.of(state), style: text)),
            const SizedBox(width: 6),
            Text('$count', style: countText),
          ],
        ),
      );
    }

    return Semantics(
      container: true,
      label: labels.legend,
      explicitChildNodes: true,
      child: DecoratedBox(
        decoration: cardSurface(
          theme,
          background: style?.legendBackground,
          borderColor: style?.legendBorderColor,
          borderWidth: lineWidth,
          borderRadius:
              style?.legendBorderRadius ??
              BorderRadius.circular(theme.borderRadius),
          shadow: style?.legendShadow ?? theme.elevationSm,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacingMd + lineWidth,
            vertical: theme.spacingSm + lineWidth,
          ),
          // As wide as a row of all of them, or all the room once they wrap.
          child: IntrinsicWidth(
            child: Wrap(
              spacing: theme.spacingLg,
              runSpacing: 6,
              children: [
                for (final state in GraphNodeState.values)
                  if (nodes.where((node) => node.state == state).length
                      case final count when count > 0)
                    entry(state, count),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// How far the glow around a node to look at reaches.
const double _glow = 3;

/// The text of a node, without the colour of its state.
TextStyle _nodeTextStyle(
  RefractionThemeData theme,
  RefractionGraphViewStyle? style,
) => theme.resolvedTypography.caption
    .copyWith(fontWeight: FontWeight.w500)
    .merge(style?.nodeTextStyle);

EdgeInsetsGeometry _nodePadding(RefractionGraphViewStyle? style) =>
    style?.nodePadding ??
    const EdgeInsets.symmetric(horizontal: 10, vertical: 5);

/// A line of no width is still drawn, one device pixel thin, so it is left out.
Border? _line(Color color, double width) =>
    width > 0 ? Border.all(color: color, width: width) : null;

/// The colours of a state, from the style or else the theme.
class _GraphNodeLook {
  final Color background;
  final Color foreground;
  final Color border;

  const _GraphNodeLook(this.background, this.foreground, this.border);

  factory _GraphNodeLook.of(
    BuildContext context,
    GraphNodeState state,
    RefractionGraphViewStyle? style,
  ) {
    final colors = context.refractionTheme.colors;
    final (own, base) = switch (state) {
      GraphNodeState.mastered => (
        style?.mastered,
        _GraphNodeLook(
          colors.primary,
          colors.primaryForeground,
          colors.primary,
        ),
      ),
      GraphNodeState.inProgress => (
        style?.inProgress,
        _GraphNodeLook(
          colors.primarySoft,
          colors.primarySoftForeground,
          colors.primary.withValues(alpha: 0.4),
        ),
      ),
      GraphNodeState.notStarted => (
        style?.notStarted,
        _GraphNodeLook(
          colors.muted,
          colors.mutedForeground,
          colors.mutedForeground.withValues(alpha: 0.4),
        ),
      ),
      GraphNodeState.highlight => (
        style?.highlight,
        _GraphNodeLook(colors.card, colors.cardForeground, colors.primary),
      ),
    };
    return _GraphNodeLook(
      own?.background ?? base.background,
      own?.foreground ?? base.foreground,
      own?.border ?? base.border,
    );
  }
}

class _GraphNodeChip extends StatelessWidget {
  final GraphNode node;

  /// The name of its state.
  final String state;
  final RefractionGraphViewStyle? style;
  final VoidCallback? onPressed;

  const _GraphNodeChip({
    required this.node,
    required this.state,
    required this.style,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return onPressed == null
        ? MergeSemantics(child: _chip(context, false, false, false))
        : PressLook(onPressed: onPressed, builder: _chip);
  }

  Widget _chip(BuildContext context, bool hovered, bool focused, bool pressed) {
    final theme = context.refractionTheme;
    final look = _GraphNodeLook.of(context, node.state, style);
    final radius =
        style?.nodeBorderRadius ?? BorderRadius.circular(theme.radiusSm);
    final glows =
        node.state == GraphNodeState.highlight &&
        style?.highlightShadow == null;
    final chip = AnimatedContainer(
      duration: motionOf(context, style?.duration),
      curve: theme.motionCurve,
      padding: _nodePadding(style),
      decoration: BoxDecoration(
        // A veil in the colour of the text shows on every state.
        color: hovered || pressed
            ? Color.alphaBlend(
                look.foreground.withValues(alpha: pressed ? 0.16 : 0.08),
                look.background,
              )
            : look.background,
        borderRadius: radius,
        border: _line(
          look.border,
          style?.borderWidth ?? CanvasFrame.lineWidth(context),
        ),
        boxShadow: node.state == GraphNodeState.highlight
            ? style?.highlightShadow
            : style?.nodeShadow ?? theme.elevationSm,
      ),
      foregroundDecoration: focusRing(
        shown: focused,
        color: style?.focusRingColor ?? theme.colors.ring,
        width: style?.focusRingWidth ?? theme.focusRingWidth,
        borderRadius: radius,
      ),
      child: Semantics(
        hint: state,
        child: Text(
          node.label,
          maxLines: 1,
          softWrap: false,
          style: _nodeTextStyle(theme, style).copyWith(color: look.foreground),
        ),
      ),
    );
    return glows
        ? CustomPaint(
            painter: _Glow(
              color: theme.colors.primary.withValues(alpha: 0.2),
              radius: radius,
            ),
            child: chip,
          )
        : chip;
  }
}

/// The glow of a node to look at. Its corners are round about those of the
/// node, as a browser draws a spread shadow; a [BoxShadow] keeps the node's.
class _Glow extends CustomPainter {
  final Color color;
  final BorderRadius radius;

  const _Glow({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final node = radius.toRRect(Offset.zero & size);
    canvas.drawDRRect(node.inflate(_glow), node, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Glow oldDelegate) =>
      color != oldDelegate.color || radius != oldDelegate.radius;
}

class _GraphEdgePainter extends CustomPainter {
  final List<GraphNode> nodes;
  final List<GraphEdge> edges;
  final Color color;
  final double width;

  /// How far above the middle of a node an arrow to it ends.
  final double nodeReach;

  _GraphEdgePainter({
    required this.nodes,
    required this.edges,
    required this.color,
    required this.width,
    required this.nodeReach,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width;
    final byId = {for (final node in nodes) node.id: node};

    for (final edge in edges) {
      final source = byId[edge.source];
      final target = byId[edge.target];
      if (source == null || target == null) continue;

      final end = Offset(target.x, target.y - nodeReach);
      final bend = math.max((end.dy - source.y).abs() * 0.5, 40.0);
      canvas.drawPath(
        Path()
          ..moveTo(source.x, source.y)
          ..cubicTo(
            source.x,
            source.y + bend,
            end.dx,
            end.dy - bend,
            end.dx,
            end.dy,
          )
          // The arrowhead is of the same path: painted on its own, it would be
          // darker where it lies over a line that is see-through.
          ..moveTo(end.dx - 5, end.dy - 7)
          ..lineTo(end.dx, end.dy)
          ..lineTo(end.dx + 5, end.dy - 7),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GraphEdgePainter oldDelegate) {
    return oldDelegate.nodes != nodes ||
        oldDelegate.edges != edges ||
        oldDelegate.color != color ||
        oldDelegate.width != width ||
        oldDelegate.nodeReach != nodeReach;
  }
}
