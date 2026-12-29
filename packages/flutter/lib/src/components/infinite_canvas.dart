import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../internal/canvas_frame.dart';
import '../internal/card_surface.dart';
import '../internal/focus_ring.dart';
import '../internal/line_icons.dart';
import '../internal/modifier_keys.dart';
import '../internal/pressable.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'icon_button.dart';

/// Transform state for an infinite canvas viewport.
class CanvasTransform {
  final double zoom;
  final double x;
  final double y;

  const CanvasTransform({required this.zoom, required this.x, required this.y});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CanvasTransform &&
          runtimeType == other.runtimeType &&
          zoom == other.zoom &&
          x == other.x &&
          y == other.y;

  @override
  int get hashCode => Object.hash(zoom, x, y);

  @override
  String toString() => 'CanvasTransform(zoom: $zoom, x: $x, y: $y)';
}

/// Axis-aligned bounding box of canvas content.
class CanvasBounds {
  final double minX;
  final double minY;
  final double maxX;
  final double maxY;

  const CanvasBounds({
    required this.minX,
    required this.minY,
    required this.maxX,
    required this.maxY,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CanvasBounds &&
          runtimeType == other.runtimeType &&
          minX == other.minX &&
          minY == other.minY &&
          maxX == other.maxX &&
          maxY == other.maxY;

  @override
  int get hashCode => Object.hash(minX, minY, maxX, maxY);
}

/// The words of a [RefractionInfiniteCanvas]: the names of its zoom buttons.
class RefractionInfiniteCanvasLabels {
  /// The name of the group of buttons.
  final String zoomControls;

  /// The name of the button that zooms out.
  final String zoomOut;

  /// The name of the button that zooms in.
  final String zoomIn;

  /// The name of the button that shows everything.
  final String fit;

  /// Creates the words of a canvas, in English unless told otherwise.
  const RefractionInfiniteCanvasLabels({
    this.zoomControls = 'Zoom controls',
    this.zoomOut = 'Zoom out',
    this.zoomIn = 'Zoom in',
    this.fit = 'Fit to content',
  });
}

/// The look of a [RefractionInfiniteCanvas].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionInfiniteCanvasStyle
    extends RefractionComponentStyle<RefractionInfiniteCanvasStyle> {
  /// The canvas.
  final Color? background;

  /// The dots of the grid.
  final Color? gridColor;

  /// The room between two dots at a zoom of 1.
  final double? gridSpacing;

  /// The radius of a dot.
  final double? gridDotRadius;

  /// The panel of the zoom buttons.
  final Color? controlsBackground;

  /// The line around that panel.
  final Color? controlsBorderColor;

  /// The corners of that panel.
  final BorderRadius? controlsBorderRadius;

  /// The shadow of that panel.
  final List<BoxShadow>? controlsShadow;

  /// The zoom buttons.
  final RefractionIconButtonStyle? controlButton;

  /// How long a zoom button takes from one look to the next.
  final Duration? duration;

  /// The focus ring of the canvas, drawn inside it, and of its buttons.
  final Color? focusRingColor;

  /// The width of the ring of the canvas.
  final double? focusRingWidth;

  /// Creates a style. Everything is optional.
  const RefractionInfiniteCanvasStyle({
    this.background,
    this.gridColor,
    this.gridSpacing,
    this.gridDotRadius,
    this.controlsBackground,
    this.controlsBorderColor,
    this.controlsBorderRadius,
    this.controlsShadow,
    this.controlButton,
    this.duration,
    this.focusRingColor,
    this.focusRingWidth,
  });

  @override
  RefractionInfiniteCanvasStyle merge(RefractionInfiniteCanvasStyle? other) {
    if (other == null) return this;
    return RefractionInfiniteCanvasStyle(
      background: background ?? other.background,
      gridColor: gridColor ?? other.gridColor,
      gridSpacing: gridSpacing ?? other.gridSpacing,
      gridDotRadius: gridDotRadius ?? other.gridDotRadius,
      controlsBackground: controlsBackground ?? other.controlsBackground,
      controlsBorderColor: controlsBorderColor ?? other.controlsBorderColor,
      controlsBorderRadius: controlsBorderRadius ?? other.controlsBorderRadius,
      controlsShadow: controlsShadow ?? other.controlsShadow,
      controlButton:
          controlButton?.merge(other.controlButton) ?? other.controlButton,
      duration: duration ?? other.duration,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      focusRingWidth: focusRingWidth ?? other.focusRingWidth,
    );
  }
}

/// InfiniteCanvas — a pan/zoom viewport foundation.
///
/// The wheel and a pinch zoom around the pointer or fingers; dragging and the
/// arrow keys move the canvas. One with a [zoom], [x] or [y] of its own and no
/// [onTransformChange] is a still picture, and leaves the wheel to the page.
class RefractionInfiniteCanvas extends StatefulWidget {
  /// Controlled zoom level.
  final double? zoom;

  /// Controlled pan offset (x).
  final double? x;

  /// Controlled pan offset (y).
  final double? y;

  /// Whether a drag, two fingers and the arrow keys move the canvas. The wheel
  /// zooms it either way.
  final bool pan;

  /// Minimum zoom level (default 0.25).
  final double minZoom;

  /// Maximum zoom level (default 4.0).
  final double maxZoom;

  /// Show a dot-grid background.
  final bool showGrid;

  /// Show the zoom-controls overlay (−, +, fit).
  final bool showControls;

  /// Called when the wheel, a drag, a key or a zoom button changes the
  /// transform.
  final ValueChanged<CanvasTransform>? onTransformChange;

  /// What the fit control shows. Without it that is all of [child].
  final CanvasBounds? contentBounds;

  /// Children rendered on the infinite canvas.
  final Widget? child;

  /// What a screen reader calls the canvas.
  final String semanticLabel;

  /// The names of the zoom buttons.
  final RefractionInfiniteCanvasLabels labels;

  /// The look of this one canvas. What it leaves out comes from the
  /// [RefractionInfiniteCanvasStyle] of the theme, and then from its tokens.
  final RefractionInfiniteCanvasStyle? style;

  const RefractionInfiniteCanvas({
    super.key,
    this.zoom,
    this.x,
    this.y,
    this.pan = true,
    this.minZoom = 0.25,
    this.maxZoom = 4.0,
    this.showGrid = false,
    this.showControls = false,
    this.onTransformChange,
    this.contentBounds,
    this.child,
    this.semanticLabel = 'Canvas',
    this.labels = const RefractionInfiniteCanvasLabels(),
    this.style,
  });

  @override
  State<RefractionInfiniteCanvas> createState() =>
      _RefractionInfiniteCanvasState();
}

class _RefractionInfiniteCanvasState extends State<RefractionInfiniteCanvas> {
  double _zoom = 1.0;
  double _x = 0.0;
  double _y = 0.0;

  double get zoom => widget.zoom ?? _zoom;
  double get x => widget.x ?? _x;
  double get y => widget.y ?? _y;

  /// Nobody would act on a new transform, so the canvas is a still picture.
  bool get _still => _controlled && widget.onTransformChange == null;

  bool get _controlled =>
      widget.zoom != null || widget.x != null || widget.y != null;

  /// A browser draws a dot of radius 1 with half a pixel of soft edge.
  static const double _dotRadius = 1.25;

  /// How far an arrow key moves the canvas.
  static const double _keyStep = 40;

  double _startZoom = 1.0;

  /// Where the last pointer went down: a drag starts there, not where it was
  /// first told apart from a press.
  Offset _downAt = Offset.zero;

  /// The point of the content that was under the fingers at the start.
  Offset _startPoint = Offset.zero;

  bool _panning = false;
  bool _showFocus = false;

  /// Whether a press gave the focus: no ring shows then.
  bool _pressed = false;

  /// Measured by the fit button.
  final GlobalKey _contentKey = GlobalKey();

  late final FocusNode _focusNode = FocusNode(
    debugLabel: 'RefractionInfiniteCanvas',
    onKeyEvent: _handleKey,
  )..addListener(() => setState(() {}));

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _applyTransform(CanvasTransform next) {
    if (!_controlled) {
      setState(() {
        _zoom = next.zoom;
        _x = next.x;
        _y = next.y;
      });
    }
    widget.onTransformChange?.call(next);
  }

  void _handleScaleStart(ScaleStartDetails details) {
    _startZoom = zoom;
    final from = details.pointerCount > 1 ? details.localFocalPoint : _downAt;
    _startPoint = (from - Offset(x, y)) / zoom;
    setState(() => _panning = true);
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    final next = (_startZoom * details.scale).clamp(
      widget.minZoom,
      widget.maxZoom,
    );
    final corner = details.localFocalPoint - _startPoint * next;
    _applyTransform(CanvasTransform(zoom: next, x: corner.dx, y: corner.dy));
  }

  /// Zooms with the content under [point] staying where it is.
  void _zoomTo(double wanted, Offset point) {
    final next = wanted.clamp(widget.minZoom, widget.maxZoom);
    if (next == zoom) return;
    final corner = point - (point - Offset(x, y)) * (next / zoom);
    _applyTransform(CanvasTransform(zoom: next, x: corner.dx, y: corner.dy));
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    final factor = switch (event) {
      PointerScrollEvent(:final scrollDelta) => math.exp(
        -scrollDelta.dy * 0.001,
      ),
      // Two fingers on a trackpad, in a browser.
      PointerScaleEvent(:final scale) => scale,
      _ => null,
    };
    if (factor == null) return;
    // Claimed, or a page around the canvas would scroll as well.
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (_) => _zoomTo(zoom * factor, event.localPosition),
    );
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (node.hasPrimaryFocus && _pressed) setState(() => _pressed = false);
    if (event is KeyUpEvent ||
        !node.hasPrimaryFocus ||
        shortcutModifierHeld()) {
      return KeyEventResult.ignored;
    }
    final step = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => const Offset(_keyStep, 0),
      LogicalKeyboardKey.arrowRight => const Offset(-_keyStep, 0),
      LogicalKeyboardKey.arrowUp => const Offset(0, _keyStep),
      LogicalKeyboardKey.arrowDown => const Offset(0, -_keyStep),
      _ => null,
    };
    if (step == null) return KeyEventResult.ignored;
    _applyTransform(
      CanvasTransform(zoom: zoom, x: x + step.dx, y: y + step.dy),
    );
    return KeyEventResult.handled;
  }

  /// The box around what the child draws, which may lie left of or above 0, 0.
  CanvasBounds? _measured() {
    final root = _contentKey.currentContext?.findRenderObject();
    if (root is! RenderBox || !root.hasSize) return null;
    // A ColoredBox's render object has no public type, and a release build
    // renames the private one, so it is told by its widget.
    final colored = <RenderObject>{};
    void findColored(Element element) {
      if (element.widget is ColoredBox) colored.add(element.renderObject!);
      element.visitChildren(findColored);
    }

    _contentKey.currentContext!.visitChildElements(findColored);
    Rect? drawn;
    void visit(RenderObject object) {
      // What has a look of its own counts as one piece; the rest only holds
      // other things.
      if (object is RenderBox &&
          object.hasSize &&
          (object is RenderDecoratedBox ||
              object is RenderPhysicalModel ||
              object is RenderPhysicalShape ||
              object is RenderParagraph ||
              object is RenderImage ||
              object is RenderEditable ||
              object is RenderCustomPaint && object.child != null ||
              colored.contains(object))) {
        if (object.size.isEmpty) return;
        final box = MatrixUtils.transformRect(
          object.getTransformTo(root),
          Offset.zero & object.size,
        );
        drawn = drawn?.expandToInclude(box) ?? box;
        return;
      }
      object.visitChildren(visit);
    }

    visit(root);
    final box = drawn ?? Offset.zero & root.size;
    return CanvasBounds(
      minX: box.left,
      minY: box.top,
      maxX: box.right,
      maxY: box.bottom,
    );
  }

  void _handleFit(Size viewportSize) {
    final bounds = widget.contentBounds ?? _measured();
    if (bounds != null && viewportSize.width > 0 && viewportSize.height > 0) {
      const double padding = 32.0;
      final double contentW = bounds.maxX - bounds.minX;
      final double contentH = bounds.maxY - bounds.minY;

      if (contentW > 0 && contentH > 0) {
        final double nextZoom = math
            .min(
              (viewportSize.width - padding * 2) / contentW,
              (viewportSize.height - padding * 2) / contentH,
            )
            .clamp(widget.minZoom, widget.maxZoom);
        _applyTransform(
          CanvasTransform(
            zoom: nextZoom,
            x:
                (viewportSize.width - contentW * nextZoom) / 2 -
                bounds.minX * nextZoom,
            y:
                (viewportSize.height - contentH * nextZoom) / 2 -
                bounds.minY * nextZoom,
          ),
        );
        return;
      }
    }
    _applyTransform(const CanvasTransform(zoom: 1.0, x: 0.0, y: 0.0));
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final ringWidth = style?.focusRingWidth ?? theme.focusRingWidth;

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewportSize = Size(constraints.maxWidth, constraints.maxHeight);

        Widget content = ColoredBox(
          color: style?.background ?? colors.background,
          child: Stack(
            children: [
              if (widget.showGrid)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _InfiniteCanvasGridPainter(
                      color:
                          style?.gridColor ??
                          colors.mutedForeground.withValues(alpha: 0.35),
                      spacing: style?.gridSpacing ?? 24,
                      radius: style?.gridDotRadius ?? _dotRadius,
                      zoom: zoom,
                      x: x,
                      y: y,
                    ),
                  ),
                ),
              Positioned(
                left: x,
                top: y,
                child: Transform.scale(
                  scale: zoom,
                  alignment: Alignment.topLeft,
                  child: KeyedSubtree(
                    key: _contentKey,
                    // Tab goes to the canvas, then to what is on it.
                    child: FocusTraversalOrder(
                      order: const NumericFocusOrder(1),
                      child: widget.child ?? const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );

        final moves = widget.pan && !_still;
        if (moves) {
          content = MouseRegion(
            cursor: _panning
                ? SystemMouseCursors.grabbing
                : SystemMouseCursors.grab,
            child: Listener(
              onPointerDown: (event) {
                _downAt = event.localPosition;
                if (!_focusNode.hasFocus) setState(() => _pressed = true);
                // What is pressed on the canvas asks after this, and has it.
                _focusNode.requestFocus();
              },
              child: CanvasDrag(
                onStart: _handleScaleStart,
                onUpdate: _handleScaleUpdate,
                onEnd: (_) => setState(() => _panning = false),
                child: content,
              ),
            ),
          );
          content = FocusableActionDetector(
            focusNode: _focusNode,
            onShowFocusHighlight: (shown) => setState(() => _showFocus = shown),
            onFocusChange: (focused) => setState(() {
              if (!focused) _pressed = false;
            }),
            // Told below, with the name.
            includeFocusSemantics: false,
            child: content,
          );
          content = FocusTraversalOrder(
            order: const NumericFocusOrder(0),
            child: content,
          );
        }

        // What is moved past the edge ends there.
        final canvas = ClipRect(
          child: Stack(
            children: [
              Positioned.fill(child: content),
              // Not for what has the focus on the canvas, which rings itself.
              if (_showFocus && !_pressed && _focusNode.hasPrimaryFocus)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration:
                          focusRing(
                            shown: true,
                            color: style?.focusRingColor ?? colors.ring,
                            width: ringWidth,
                            gap: -ringWidth,
                          ) ??
                          const BoxDecoration(),
                    ),
                  ),
                ),
              if (widget.showControls)
                PositionedDirectional(
                  bottom: theme.spacingMd,
                  end: theme.spacingMd,
                  child: _controls(style, viewportSize),
                ),
            ],
          ),
        );
        final group = Semantics(
          container: true,
          label: widget.semanticLabel,
          focusable: moves ? true : null,
          focused: moves ? _focusNode.hasPrimaryFocus : null,
          explicitChildNodes: true,
          child: _still
              ? canvas
              : Listener(onPointerSignal: _handlePointerSignal, child: canvas),
        );
        return FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: group,
        );
      },
    );
  }

  Widget _controls(RefractionInfiniteCanvasStyle? style, Size viewportSize) {
    final theme = context.refractionTheme;
    final middle = viewportSize.center(Offset.zero);
    final touch = CanvasFrame.usesFinger(context);
    final lineWidth = CanvasFrame.lineWidth(context);
    final labels = widget.labels;

    Widget button(
      String label,
      RefractionIconShape icon,
      VoidCallback? onPressed,
    ) => _ControlButton(
      label: label,
      icon: icon,
      onPressed: onPressed,
      style:
          style?.controlButton?.merge(_controlButton(style)) ??
          _controlButton(style),
      // Together the buttons are one bar; only a finger needs more room.
      tapTarget: touch ? 44 : 0,
    );

    final panel = DecoratedBox(
      decoration: cardSurface(
        theme,
        background: style?.controlsBackground,
        borderColor: style?.controlsBorderColor,
        borderWidth: lineWidth,
        borderRadius:
            style?.controlsBorderRadius ??
            BorderRadius.circular(theme.borderRadius),
        shadow: style?.controlsShadow ?? theme.elevationSm,
      ),
      child: Padding(
        // A finger gets 44 pixels for each button, and none of them overlap.
        padding: EdgeInsets.all(lineWidth + (touch ? 10 : 2)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: touch ? 16 : 2,
          children: [
            button(
              labels.zoomOut,
              RefractionIcons.canvasZoomOut,
              zoom <= widget.minZoom
                  ? null
                  : () => _zoomTo(zoom / 1.25, middle),
            ),
            button(
              labels.zoomIn,
              RefractionIcons.canvasZoomIn,
              zoom >= widget.maxZoom
                  ? null
                  : () => _zoomTo(zoom * 1.25, middle),
            ),
            button(
              labels.fit,
              RefractionIcons.canvasFit,
              () => _handleFit(viewportSize),
            ),
          ],
        ),
      ),
    );
    final duration = style?.duration;
    return Semantics(
      container: true,
      label: labels.zoomControls,
      explicitChildNodes: true,
      child: duration == null
          ? panel
          : RefractionTheme(
              data: theme.copyWith(motionDuration: duration),
              child: panel,
            ),
    );
  }

  /// The quiet look of a zoom button, in corners that follow those of the panel.
  RefractionIconButtonStyle _controlButton(
    RefractionInfiniteCanvasStyle? style,
  ) {
    final theme = context.refractionTheme;
    return RefractionIconButtonStyle(
      iconSize: 16,
      button: RefractionButtonStyle(
        foreground: theme.colors.mutedForeground,
        hoverForeground: theme.colors.foreground,
        hoverBackground: theme.colors.muted,
        focusRingColor: style?.focusRingColor,
        borderRadius: BorderRadius.circular(
          math.max(0, theme.borderRadius - 3),
        ),
      ),
    );
  }
}

/// A zoom button. One at the end of its range keeps the focus, and its ring
/// lies on the button, inside the panel.
class _ControlButton extends StatefulWidget {
  final String label;
  final RefractionIconShape icon;
  final VoidCallback? onPressed;
  final RefractionIconButtonStyle style;
  final double tapTarget;

  const _ControlButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.style,
    required this.tapTarget,
  });

  @override
  State<_ControlButton> createState() => _ControlButtonState();
}

class _ControlButtonState extends State<_ControlButton> {
  static const double _size = 28;

  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final look = widget.style.button;
    final enabled = widget.onPressed != null;
    final dimension = widget.style.dimension ?? _size;
    final radius = look?.borderRadius ?? BorderRadius.circular(theme.radiusSm);
    return TouchArea(
      least: widget.tapTarget,
      mouse: true,
      child: Pressable(
        onPressed: widget.onPressed,
        busy: !enabled,
        onPressedChanged: (down) => setState(() => _down = down),
        builder: (context, hovered, focused) {
          final lit = enabled && hovered;
          final ink = lit ? look?.hoverForeground : look?.foreground;
          return MouseRegion(
            cursor: enabled ? MouseCursor.defer : SystemMouseCursors.forbidden,
            child: Semantics(
              label: widget.label,
              child: Opacity(
                opacity: enabled
                    ? 1
                    : look?.disabledOpacity ?? theme.disabledOpacity,
                child: Container(
                  width: dimension,
                  height: dimension,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    // Under the finger or the button it is a little darker.
                    color: enabled && _down
                        ? Color.alphaBlend(
                            theme.colors.foreground.withValues(alpha: 0.06),
                            theme.colors.muted,
                          )
                        : lit
                        ? look?.hoverBackground
                        : look?.background,
                    borderRadius: radius,
                  ),
                  foregroundDecoration: focusRing(
                    shown: focused,
                    color: look?.focusRingColor ?? theme.colors.ring,
                    width: theme.focusRingWidth,
                    borderRadius: radius,
                    gap: -theme.focusRingWidth,
                  ),
                  child: ExcludeSemantics(
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: widget.style.iconSize,
                        color: ink,
                      ),
                      child: RefractionIcon(widget.icon),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _InfiniteCanvasGridPainter extends CustomPainter {
  final Color color;
  final double spacing;
  final double radius;
  final double zoom;
  final double x;
  final double y;

  _InfiniteCanvasGridPainter({
    required this.color,
    required this.spacing,
    required this.radius,
    required this.zoom,
    required this.x,
    required this.y,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;

    // Zoomed far out the dots would run together and far in be miles apart, so
    // every second one goes, or one more comes in between.
    final step =
        spacing * zoom * math.pow(2, (-math.log(zoom) / math.ln2).round());
    if (step <= 0) return;

    for (double px = x % step - step; px < size.width + step; px += step) {
      for (double py = y % step - step; py < size.height + step; py += step) {
        canvas.drawCircle(Offset(px, py), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _InfiniteCanvasGridPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.spacing != spacing ||
        oldDelegate.radius != radius ||
        oldDelegate.zoom != zoom ||
        oldDelegate.x != x ||
        oldDelegate.y != y;
  }
}
