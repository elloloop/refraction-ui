import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/card_surface.dart';
import '../internal/focus_ring.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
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

  /// The focus ring, drawn inside the canvas.
  final Color? focusRingColor;

  /// The width of that ring.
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
      focusRingColor: focusRingColor ?? other.focusRingColor,
      focusRingWidth: focusRingWidth ?? other.focusRingWidth,
    );
  }
}

/// InfiniteCanvas — a pan/zoom viewport foundation.
///
/// The wheel and a pinch zoom around the pointer or fingers; dragging and the
/// arrow keys move the canvas.
class RefractionInfiniteCanvas extends StatefulWidget {
  /// Controlled zoom level.
  final double? zoom;

  /// Controlled pan offset (x).
  final double? x;

  /// Controlled pan offset (y).
  final double? y;

  /// Whether dragging, the wheel and the arrow keys move and zoom the canvas.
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

  /// Content bounds used by the fit/reset control.
  final CanvasBounds? contentBounds;

  /// Children rendered on the infinite canvas.
  final Widget? child;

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

  /// How far an arrow key moves the canvas.
  static const double _keyStep = 40;

  double _startZoom = 1.0;

  /// The point of the content that was under the fingers at the start.
  Offset _startPoint = Offset.zero;

  bool _panning = false;
  bool _showFocus = false;

  late final FocusNode _focusNode = FocusNode(
    debugLabel: 'RefractionInfiniteCanvas',
    onKeyEvent: _handleKey,
  );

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
    _startPoint = (details.localFocalPoint - Offset(x, y)) / zoom;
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
    if (_still) return;
    if (event is! PointerScrollEvent) return;
    // Claimed, or a page around the canvas would scroll as well.
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (_) => _zoomTo(
        zoom * math.exp(-event.scrollDelta.dy * 0.001),
        event.localPosition,
      ),
    );
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || !node.hasPrimaryFocus) {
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

  void _handleFit(Size viewportSize) {
    final bounds = widget.contentBounds;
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
                      radius: style?.gridDotRadius ?? 1,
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
                  child: widget.child,
                ),
              ),
            ],
          ),
        );

        if (widget.pan && !_still) {
          content = MouseRegion(
            cursor: _panning
                ? SystemMouseCursors.grabbing
                : SystemMouseCursors.grab,
            child: Listener(
              onPointerSignal: _handlePointerSignal,
              child: GestureDetector(
                onScaleStart: _handleScaleStart,
                onScaleUpdate: _handleScaleUpdate,
                onScaleEnd: (_) => setState(() => _panning = false),
                child: content,
              ),
            ),
          );
          content = FocusableActionDetector(
            focusNode: _focusNode,
            onShowFocusHighlight: (shown) => setState(() => _showFocus = shown),
            onFocusChange: (_) => setState(() {}),
            // Told below, with the name.
            includeFocusSemantics: false,
            child: Semantics(
              container: true,
              focusable: true,
              focused: _focusNode.hasPrimaryFocus,
              label: 'Infinite canvas',
              explicitChildNodes: true,
              child: content,
            ),
          );
        }

        // What is moved past the edge ends there.
        return ClipRect(
          child: Stack(
            children: [
              Positioned.fill(child: content),
              if (_showFocus)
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
      },
    );
  }

  Widget _controls(RefractionInfiniteCanvasStyle? style, Size viewportSize) {
    final theme = context.refractionTheme;
    final middle = viewportSize.center(Offset.zero);
    final touch = switch (Theme.of(context).platform) {
      TargetPlatform.android || TargetPlatform.iOS => true,
      _ => false,
    };

    Widget button(String label, IconData icon, VoidCallback? onPressed) =>
        RefractionIconButton(
          icon: Icon(icon),
          label: label,
          onPressed: onPressed,
          size: RefractionIconButtonSize.xs,
          // Together the buttons are one bar; only a finger needs more room.
          minTapTarget: touch ? 44 : 0,
          style: const RefractionIconButtonStyle(
            iconSize: 16,
          ).merge(style?.controlButton),
        );

    return DecoratedBox(
      decoration: cardSurface(
        theme,
        background: style?.controlsBackground,
        borderColor: style?.controlsBorderColor,
        borderRadius:
            style?.controlsBorderRadius ??
            BorderRadius.circular(theme.radiusMd + 2),
        shadow: style?.controlsShadow,
      ),
      child: Padding(
        padding: EdgeInsets.all(theme.borderWidth + 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: touch ? 0 : 2,
          children: [
            button(
              'Zoom out',
              Icons.remove,
              zoom <= widget.minZoom
                  ? null
                  : () => _zoomTo(zoom / 1.25, middle),
            ),
            button(
              'Zoom in',
              Icons.add,
              zoom >= widget.maxZoom
                  ? null
                  : () => _zoomTo(zoom * 1.25, middle),
            ),
            button(
              'Fit to content',
              Icons.fit_screen,
              () => _handleFit(viewportSize),
            ),
          ],
        ),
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
