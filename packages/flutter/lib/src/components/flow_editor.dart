import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/canvas_layer.dart';
import '../internal/focus_ring.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'infinite_canvas.dart';

/// A node in the flow editor canvas.
class FlowNode {
  final String id;
  final double x;
  final double y;
  final double? width;
  final double? height;
  final String label;
  final bool selected;

  const FlowNode({
    required this.id,
    required this.x,
    required this.y,
    this.width,
    this.height,
    required this.label,
    this.selected = false,
  });

  FlowNode copyWith({
    String? id,
    double? x,
    double? y,
    double? width,
    double? height,
    String? label,
    bool? selected,
  }) {
    return FlowNode(
      id: id ?? this.id,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      label: label ?? this.label,
      selected: selected ?? this.selected,
    );
  }
}

/// A directed edge connecting two nodes.
class FlowEdge {
  final String id;
  final String source;
  final String target;
  final String? label;

  const FlowEdge({
    required this.id,
    required this.source,
    required this.target,
    this.label,
  });
}

Size _sizeOf(FlowNode node) => Size(node.width ?? 160, node.height ?? 48);

/// The look of a [RefractionFlowEditor].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionFlowEditorStyle
    extends RefractionComponentStyle<RefractionFlowEditorStyle> {
  /// The canvas, its grid and the zoom buttons.
  final RefractionInfiniteCanvasStyle? canvas;

  /// The lines between nodes, with their arrowheads.
  final Color? edgeColor;

  /// The width of those lines.
  final double? edgeWidth;

  /// The text on a line.
  final TextStyle? edgeLabelStyle;

  /// The fill of a node.
  final Color? nodeBackground;

  /// The line around a node.
  final Color? nodeBorderColor;

  /// That line under the pointer.
  final Color? nodeBorderColorHover;

  /// That line, drawn twice as wide, of the selected node.
  final Color? nodeBorderColorSelected;

  /// The width of that line.
  final double? nodeBorderWidth;

  /// The corners of a node.
  final BorderRadius? nodeBorderRadius;

  /// The shadow of a node.
  final List<BoxShadow>? nodeShadow;

  /// That shadow under the pointer, and of the selected node.
  final List<BoxShadow>? nodeShadowRaised;

  /// The room around the content of a node.
  final EdgeInsetsGeometry? nodePadding;

  /// The text of a node.
  final TextStyle? nodeTextStyle;

  /// The focus ring of a node.
  final Color? focusRingColor;

  /// The width of that ring.
  final double? focusRingWidth;

  /// Creates a style. Everything is optional.
  const RefractionFlowEditorStyle({
    this.canvas,
    this.edgeColor,
    this.edgeWidth,
    this.edgeLabelStyle,
    this.nodeBackground,
    this.nodeBorderColor,
    this.nodeBorderColorHover,
    this.nodeBorderColorSelected,
    this.nodeBorderWidth,
    this.nodeBorderRadius,
    this.nodeShadow,
    this.nodeShadowRaised,
    this.nodePadding,
    this.nodeTextStyle,
    this.focusRingColor,
    this.focusRingWidth,
  });

  @override
  RefractionFlowEditorStyle merge(RefractionFlowEditorStyle? other) {
    if (other == null) return this;
    return RefractionFlowEditorStyle(
      canvas: canvas?.merge(other.canvas) ?? other.canvas,
      edgeColor: edgeColor ?? other.edgeColor,
      edgeWidth: edgeWidth ?? other.edgeWidth,
      edgeLabelStyle:
          other.edgeLabelStyle?.merge(edgeLabelStyle) ?? edgeLabelStyle,
      nodeBackground: nodeBackground ?? other.nodeBackground,
      nodeBorderColor: nodeBorderColor ?? other.nodeBorderColor,
      nodeBorderColorHover: nodeBorderColorHover ?? other.nodeBorderColorHover,
      nodeBorderColorSelected:
          nodeBorderColorSelected ?? other.nodeBorderColorSelected,
      nodeBorderWidth: nodeBorderWidth ?? other.nodeBorderWidth,
      nodeBorderRadius: nodeBorderRadius ?? other.nodeBorderRadius,
      nodeShadow: nodeShadow ?? other.nodeShadow,
      nodeShadowRaised: nodeShadowRaised ?? other.nodeShadowRaised,
      nodePadding: nodePadding ?? other.nodePadding,
      nodeTextStyle: other.nodeTextStyle?.merge(nodeTextStyle) ?? nodeTextStyle,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      focusRingWidth: focusRingWidth ?? other.focusRingWidth,
    );
  }
}

/// FlowEditor — a node-and-edge diagram editor.
///
/// With [onNodeMove] a node follows the pointer, and the arrow keys while it
/// has the focus.
class RefractionFlowEditor extends StatelessWidget {
  /// The nodes to render on the canvas.
  final List<FlowNode> nodes;

  /// The directed edges connecting nodes.
  final List<FlowEdge> edges;

  /// Called when a node is clicked; receives the node's id.
  final ValueChanged<String>? onNodeClick;

  /// Called when a node is dragged, or moved with the arrow keys.
  final void Function(String id, double x, double y)? onNodeMove;

  /// Override the rendering of individual node boxes.
  final Widget Function(FlowNode node)? renderNode;

  /// Id of the currently selected node (controlled).
  final String? selectedId;

  /// Whether to show the pan/zoom grid.
  final bool showGrid;

  /// Whether to show zoom/pan controls.
  final bool showControls;

  /// The look of this one editor. What it leaves out comes from the
  /// [RefractionFlowEditorStyle] of the theme, and then from its tokens.
  final RefractionFlowEditorStyle? style;

  const RefractionFlowEditor({
    super.key,
    required this.nodes,
    required this.edges,
    this.onNodeClick,
    this.onNodeMove,
    this.renderNode,
    this.selectedId,
    this.showGrid = true,
    this.showControls = true,
    this.style,
  });

  CanvasBounds _bounds() {
    if (nodes.isEmpty) {
      return const CanvasBounds(minX: 0, minY: 0, maxX: 0, maxY: 0);
    }
    return CanvasBounds(
      minX: nodes.map((node) => node.x).reduce(math.min),
      minY: nodes.map((node) => node.y).reduce(math.min),
      maxX: nodes.map((node) => node.x + _sizeOf(node).width).reduce(math.max),
      maxY: nodes.map((node) => node.y + _sizeOf(node).height).reduce(math.max),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final bounds = _bounds();
    // What the lines of the labels are drawn against.
    final background =
        style?.canvas?.background ??
        theme.componentStyle<RefractionInfiniteCanvasStyle>()?.background ??
        colors.background;

    return RefractionInfiniteCanvas(
      showGrid: showGrid,
      showControls: showControls,
      contentBounds: bounds,
      style: style?.canvas,
      child: CanvasLayer(
        bounds: bounds,
        lines: _FlowEdgePainter(
          nodes: nodes,
          edges: edges,
          color:
              style?.edgeColor ?? colors.mutedForeground.withValues(alpha: 0.6),
          width: style?.edgeWidth ?? 1.5,
          background: background,
          labelStyle: theme.resolvedTypography.caption
              .copyWith(
                color: colors.mutedForeground,
                fontWeight: FontWeight.w500,
              )
              .merge(style?.edgeLabelStyle),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        ),
        nodes: [
          for (final node in nodes)
            (
              at: Offset(node.x, node.y),
              // The node that is dragged stays the same one while others come
              // and go.
              key: ValueKey(node.id),
              child: _FlowNodeBox(
                node: node,
                selected: node.selected || node.id == selectedId,
                style: style,
                onPressed: onNodeClick == null
                    ? null
                    : () => onNodeClick!(node.id),
                onMove: onNodeMove == null
                    ? null
                    : (to) => onNodeMove!(node.id, to.dx, to.dy),
                child: renderNode?.call(node),
              ),
            ),
        ],
      ),
    );
  }
}

class _FlowNodeBox extends StatefulWidget {
  final FlowNode node;
  final bool selected;
  final RefractionFlowEditorStyle? style;
  final VoidCallback? onPressed;
  final ValueChanged<Offset>? onMove;

  /// Drawn instead of the label.
  final Widget? child;

  const _FlowNodeBox({
    required this.node,
    required this.selected,
    required this.style,
    required this.onPressed,
    required this.onMove,
    required this.child,
  });

  @override
  State<_FlowNodeBox> createState() => _FlowNodeBoxState();
}

class _FlowNodeBoxState extends State<_FlowNodeBox> {
  /// How far an arrow key moves a node.
  static const double _keyStep = 8;

  Offset _place = Offset.zero;

  Offset get _now => Offset(widget.node.x, widget.node.y);

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final step = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => const Offset(-_keyStep, 0),
      LogicalKeyboardKey.arrowRight => const Offset(_keyStep, 0),
      LogicalKeyboardKey.arrowUp => const Offset(0, -_keyStep),
      LogicalKeyboardKey.arrowDown => const Offset(0, _keyStep),
      _ => null,
    };
    if (step == null) return KeyEventResult.ignored;
    widget.onMove?.call(_now + step);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final onPressed = widget.onPressed;
    final onMove = widget.onMove;
    if (onPressed == null && onMove == null) {
      return MergeSemantics(child: _box(context, false, false));
    }

    final box = Pressable(onPressed: onPressed ?? () {}, builder: _box);
    if (onMove == null) return box;
    return Focus(
      // The node inside holds the focus; this one only hears its keys.
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _handleKey,
      child: GestureDetector(
        onPanStart: (_) => _place = _now,
        onPanUpdate: (details) => onMove(_place += details.delta),
        child: box,
      ),
    );
  }

  Widget _box(BuildContext context, bool hovered, bool focused) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = widget.style;
    final radius =
        style?.nodeBorderRadius ?? BorderRadius.circular(theme.radiusMd);
    final lineWidth = style?.nodeBorderWidth ?? theme.borderWidth;
    final chosen = style?.nodeBorderColorSelected ?? colors.primary;
    final raised = style?.nodeShadowRaised ?? theme.elevationMd;
    final size = _sizeOf(widget.node);

    return Semantics(
      selected: widget.selected,
      child: AnimatedContainer(
        duration: motionOf(context),
        curve: theme.motionCurve,
        width: size.width,
        height: size.height,
        alignment: Alignment.center,
        padding:
            style?.nodePadding ??
            EdgeInsets.symmetric(horizontal: theme.spacingMd),
        decoration: BoxDecoration(
          color: style?.nodeBackground ?? colors.card,
          borderRadius: radius,
          border: Border.all(
            color: widget.selected
                ? chosen
                : hovered
                ? style?.nodeBorderColorHover ??
                      colors.mutedForeground.withValues(alpha: 0.5)
                : style?.nodeBorderColor ?? colors.border,
            width: lineWidth,
          ),
          boxShadow: widget.selected
              // Outside the box, so that its content does not move.
              ? [BoxShadow(color: chosen, spreadRadius: lineWidth), ...?raised]
              : hovered
              ? raised
              : style?.nodeShadow ?? theme.elevationSm,
        ),
        foregroundDecoration: focusRing(
          shown: focused,
          color: style?.focusRingColor ?? colors.ring,
          width: style?.focusRingWidth ?? theme.focusRingWidth,
          borderRadius: radius,
          gap: 3,
        ),
        child:
            widget.child ??
            Text(
              widget.node.label,
              style: theme.resolvedTypography.body
                  .copyWith(
                    color: colors.cardForeground,
                    fontWeight: FontWeight.w500,
                  )
                  .merge(style?.nodeTextStyle),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
      ),
    );
  }
}

class _FlowEdgePainter extends CustomPainter {
  final List<FlowNode> nodes;
  final List<FlowEdge> edges;
  final Color color;
  final double width;

  /// Of the canvas, for the rim that keeps a line away from its label.
  final Color background;
  final TextStyle labelStyle;
  final TextDirection textDirection;
  final TextScaler textScaler;

  _FlowEdgePainter({
    required this.nodes,
    required this.edges,
    required this.color,
    required this.width,
    required this.background,
    required this.labelStyle,
    required this.textDirection,
    required this.textScaler,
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

      final from = Offset(
        source.x + _sizeOf(source).width,
        source.y + _sizeOf(source).height / 2,
      );
      final to = Offset(target.x, target.y + _sizeOf(target).height / 2);
      final bend = math.max((to.dx - from.dx).abs() * 0.5, 40.0);
      canvas.drawPath(
        Path()
          ..moveTo(from.dx, from.dy)
          ..cubicTo(from.dx + bend, from.dy, to.dx - bend, to.dy, to.dx, to.dy)
          // The arrowhead is of the same path: painted on its own, it would be
          // darker where it lies over a line that is see-through.
          ..moveTo(to.dx - 7, to.dy - 5)
          ..lineTo(to.dx, to.dy)
          ..lineTo(to.dx - 7, to.dy + 5),
        paint,
      );

      final label = edge.label;
      if (label != null) _paintLabel(canvas, label, (from + to) / 2);
    }
  }

  void _paintLabel(Canvas canvas, String label, Offset middle) {
    final rim = Paint()
      ..color = background
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 6;
    for (final style in [labelStyle.copyWith(foreground: rim), labelStyle]) {
      final text = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: textDirection,
        textScaler: textScaler,
      )..layout();
      text.paint(canvas, middle - text.size.center(Offset.zero));
      text.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant _FlowEdgePainter oldDelegate) {
    return oldDelegate.nodes != nodes ||
        oldDelegate.edges != edges ||
        oldDelegate.color != color ||
        oldDelegate.width != width ||
        oldDelegate.background != background ||
        oldDelegate.labelStyle != labelStyle ||
        oldDelegate.textDirection != textDirection ||
        oldDelegate.textScaler != textScaler;
  }
}
