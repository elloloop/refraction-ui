import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/canvas_frame.dart';
import '../internal/focus_ring.dart';
import '../internal/modifier_keys.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// A rectangle in 2-D space.
class MiniMapRect {
  final double x;
  final double y;
  final double width;
  final double height;

  const MiniMapRect({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MiniMapRect &&
          runtimeType == other.runtimeType &&
          x == other.x &&
          y == other.y &&
          width == other.width &&
          height == other.height;

  @override
  int get hashCode => Object.hash(x, y, width, height);

  @override
  String toString() =>
      'MiniMapRect(x: $x, y: $y, width: $width, height: $height)';
}

/// A single item to be represented as a dot on the minimap.
class MiniMapItem {
  final String id;
  final double x;
  final double y;
  final double? width;
  final double? height;

  const MiniMapItem({
    required this.id,
    required this.x,
    required this.y,
    this.width,
    this.height,
  });
}

/// How a [RefractionMiniMap] looks. What is left out follows the theme.
class RefractionMiniMapStyle
    extends RefractionComponentStyle<RefractionMiniMapStyle> {
  /// The fill of the box.
  final Color? background;

  /// The line around the box.
  final Color? borderColor;

  /// The width of that line.
  final double? borderWidth;

  /// The corners of the box.
  final BorderRadius? borderRadius;

  /// The shadow of the box, for one that lies over a canvas. None by default.
  final List<BoxShadow>? shadow;

  /// The fill of an item.
  final Color? dotColor;

  /// The corners of an item.
  final BorderRadius? dotBorderRadius;

  /// The fill of the viewport.
  final Color? viewportColor;

  /// The line around the viewport.
  final Color? viewportBorderColor;

  /// The width of that line.
  final double? viewportBorderWidth;

  /// The corners of the viewport.
  final BorderRadius? viewportBorderRadius;

  /// The focus ring of a map that moves the viewport.
  final Color? focusRingColor;

  /// The width of the focus ring.
  final double? focusRingWidth;

  /// Creates a style. Everything is optional.
  const RefractionMiniMapStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.dotColor,
    this.dotBorderRadius,
    this.viewportColor,
    this.viewportBorderColor,
    this.viewportBorderWidth,
    this.viewportBorderRadius,
    this.focusRingColor,
    this.focusRingWidth,
  });

  @override
  RefractionMiniMapStyle merge(RefractionMiniMapStyle? other) {
    if (other == null) return this;
    return RefractionMiniMapStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      dotColor: dotColor ?? other.dotColor,
      dotBorderRadius: dotBorderRadius ?? other.dotBorderRadius,
      viewportColor: viewportColor ?? other.viewportColor,
      viewportBorderColor: viewportBorderColor ?? other.viewportBorderColor,
      viewportBorderWidth: viewportBorderWidth ?? other.viewportBorderWidth,
      viewportBorderRadius: viewportBorderRadius ?? other.viewportBorderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      focusRingWidth: focusRingWidth ?? other.focusRingWidth,
    );
  }
}

/// All of a canvas or an editor in small, with a rectangle around the part that
/// is in view.
///
/// With [onViewportChange] a tap, a drag and the arrow keys move that part.
///
/// ```dart
/// RefractionMiniMap(
///   items: const [
///     MiniMapItem(id: 'a', x: 0, y: 0, width: 120, height: 60),
///     MiniMapItem(id: 'b', x: 300, y: 200, width: 120, height: 60),
///   ],
///   viewport: viewport,
///   onViewportChange: (centre) => setState(() => moveTo(centre)),
/// )
/// ```
class RefractionMiniMap extends StatefulWidget {
  /// Items to render as dots on the minimap.
  final List<MiniMapItem> items;

  /// Current viewport in world coordinates. Renders a viewport indicator rect.
  final MiniMapRect? viewport;

  /// Width of the minimap box in px.
  final double width;

  /// Height of the minimap box in px.
  final double height;

  /// The least room in px between the content and each side.
  final double padding;

  /// Called when the user clicks or drags in the minimap, or presses an arrow
  /// key on it, with the new world-space viewport center `{ x, y }`.
  final ValueChanged<Offset>? onViewportChange;

  /// What a screen reader calls the map.
  final String semanticLabel;

  /// How the map looks, before the theme.
  final RefractionMiniMapStyle? style;

  const RefractionMiniMap({
    super.key,
    required this.items,
    this.viewport,
    this.width = 200.0,
    this.height = 140.0,
    this.padding = 8.0,
    this.onViewportChange,
    this.semanticLabel = 'Minimap',
    this.style,
  });

  @override
  State<RefractionMiniMap> createState() => _RefractionMiniMapState();
}

class _RefractionMiniMapState extends State<RefractionMiniMap> {
  /// How far from the edge the line of a larger viewport stays.
  static const double _inset = 3;

  bool _dragging = false;
  bool _focused = false;

  /// Whether a press gave the focus: no ring shows then.
  bool _pressed = false;

  late final FocusNode _focusNode = FocusNode(debugLabel: 'RefractionMiniMap')
    ..addListener(() {
      if (!_focusNode.hasFocus && _pressed) setState(() => _pressed = false);
    });

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Rect get _content {
    if (widget.items.isEmpty) return Rect.zero;
    var left = double.infinity;
    var top = double.infinity;
    var right = double.negativeInfinity;
    var bottom = double.negativeInfinity;
    for (final item in widget.items) {
      left = math.min(left, item.x);
      top = math.min(top, item.y);
      right = math.max(right, item.x + (item.width ?? 0));
      bottom = math.max(bottom, item.y + (item.height ?? 0));
    }
    return Rect.fromLTRB(left, top, right, bottom);
  }

  /// What fits [content] into the box. Content in one line is fitted along that
  /// line, and a single point keeps its size.
  double _scaleOf(Rect content) {
    final width = widget.width - widget.padding * 2;
    final height = widget.height - widget.padding * 2;
    if (width <= 0 || height <= 0) return 1;
    if (content.width == 0 && content.height == 0) return 1;
    return math.min(
      content.width == 0 ? double.infinity : width / content.width,
      content.height == 0 ? double.infinity : height / content.height,
    );
  }

  /// Where an item is drawn. One without a size is a point: its dot lies around
  /// it. No dot is too small to see.
  static Rect _dot(MiniMapItem item, double scale, Offset origin) {
    double side(double? length) => math.max(
      4,
      length == null || length == 0 ? math.min(8, 8 * scale) : length * scale,
    );
    return Rect.fromCenter(
      center:
          Offset(
                item.x + (item.width ?? 0) / 2,
                item.y + (item.height ?? 0) / 2,
              ) *
              scale +
          origin,
      width: side(item.width),
      height: side(item.height),
    );
  }

  /// Moves the view by a part of itself.
  void _moveBy(Offset share) {
    final viewport = widget.viewport;
    if (viewport == null) return;
    widget.onViewportChange?.call(
      Offset(
        viewport.x + viewport.width * (0.5 + share.dx),
        viewport.y + viewport.height * (0.5 + share.dy),
      ),
    );
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent ||
        widget.viewport == null ||
        shortcutModifierHeld()) {
      return KeyEventResult.ignored;
    }
    final share = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => const Offset(-0.1, 0),
      LogicalKeyboardKey.arrowRight => const Offset(0.1, 0),
      LogicalKeyboardKey.arrowUp => const Offset(0, -0.1),
      LogicalKeyboardKey.arrowDown => const Offset(0, 0.1),
      _ => null,
    };
    if (share == null) return KeyEventResult.ignored;
    if (_pressed) setState(() => _pressed = false);
    _moveBy(share);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final look = RefractionComponentStyle.resolve(context, widget.style);
    final radius =
        look?.borderRadius ?? BorderRadius.circular(theme.borderRadius);
    BorderRadius corner(double most) =>
        BorderRadius.circular(math.min(most, theme.borderRadius));

    final box = Size(widget.width, widget.height);
    final content = _content;
    final scale = _scaleOf(content);
    // The content lies in the middle of the box.
    final origin = box.center(Offset.zero) - content.center * scale;

    // A theme without borders still needs one here, or nothing ends the map.
    final lineWidth = look?.borderWidth ?? theme.lineWidth;

    final viewport = widget.viewport;
    final view = viewport == null
        ? null
        : Offset(viewport.x, viewport.y) * scale + origin &
              Size(viewport.width, viewport.height) * scale;
    final seen = view?.intersect((Offset.zero & box).deflate(_inset));
    final dotColor =
        look?.dotColor ?? colors.mutedForeground.withValues(alpha: 0.4);

    Widget map = Container(
      width: widget.width,
      height: widget.height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: look?.background ?? colors.card,
        borderRadius: radius,
        boxShadow: look?.shadow,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        // A line of no width is still drawn, one device pixel thin.
        border: lineWidth > 0
            ? Border.all(
                color: look?.borderColor ?? colors.border,
                width: lineWidth,
              )
            : null,
      ),
      child: Stack(
        children: [
          for (final item in widget.items)
            Positioned.fromRect(
              rect: _dot(item, scale, origin),
              child: Container(
                decoration: BoxDecoration(
                  color: dotColor,
                  borderRadius: look?.dotBorderRadius ?? corner(2),
                ),
              ),
            ),
          if (seen != null && seen.width > 0 && seen.height > 0)
            Positioned.fromRect(
              rect: seen,
              child: Container(
                decoration: BoxDecoration(
                  color:
                      look?.viewportColor ??
                      colors.primary.withValues(alpha: 0.08),
                  // Follows the corners of the box, which would cut it off.
                  borderRadius:
                      look?.viewportBorderRadius ??
                      corner(math.max(3, theme.borderRadius - 3)),
                  border: Border.all(
                    color: look?.viewportBorderColor ?? colors.primary,
                    width: look?.viewportBorderWidth ?? 1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    final onChange = widget.onViewportChange;
    if (onChange == null) {
      return _sized(
        Semantics(label: widget.semanticLabel, image: true, child: map),
      );
    }

    void moveTo(Offset at) => onChange((at - origin) / scale);
    void end() => setState(() => _dragging = false);
    map = Listener(
      onPointerDown: (event) {
        if (event.buttons != kPrimaryButton) return;
        if (!_focusNode.hasFocus) setState(() => _pressed = true);
        _focusNode.requestFocus();
        moveTo(event.localPosition);
      },
      child: CanvasDrag(
        onStart: (_) => setState(() => _dragging = true),
        onUpdate: (details) => moveTo(details.localFocalPoint),
        onEnd: (_) => end(),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration:
              focusRing(
                shown: _focused && !_pressed,
                color: look?.focusRingColor ?? colors.ring,
                width: look?.focusRingWidth ?? theme.focusRingWidth,
                borderRadius: radius,
              ) ??
              const BoxDecoration(),
          child: map,
        ),
      ),
    );
    return _sized(
      Semantics(
        container: true,
        explicitChildNodes: true,
        label: widget.semanticLabel,
        onScrollLeft: () => _moveBy(const Offset(0.5, 0)),
        onScrollRight: () => _moveBy(const Offset(-0.5, 0)),
        onScrollUp: () => _moveBy(const Offset(0, 0.5)),
        onScrollDown: () => _moveBy(const Offset(0, -0.5)),
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _handleKey,
          child: FocusableActionDetector(
            focusNode: _focusNode,
            mouseCursor: _dragging
                ? SystemMouseCursors.grabbing
                : SystemMouseCursors.grab,
            onShowFocusHighlight: (shown) => setState(() => _focused = shown),
            child: map,
          ),
        ),
      ),
    );
  }

  /// The map keeps its own size where what holds it would stretch it.
  Widget _sized(Widget map) => Align(
    alignment: AlignmentDirectional.topStart,
    widthFactor: 1,
    heightFactor: 1,
    child: map,
  );
}
