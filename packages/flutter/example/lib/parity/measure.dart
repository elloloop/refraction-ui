import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// What is painted on the screen: boxes, texts and icons, in the same shape as
/// docs-site/parity/measure.ts gives them.
List<Map<String, Object?>> measurePainted() {
  final painted = <Map<String, Object?>>[];
  void visit(Element element, double opacity) {
    final widget = element.widget;
    var seen = opacity;
    if (widget is Opacity) seen *= widget.opacity;
    if (widget is FadeTransition) seen *= widget.opacity.value;
    if (seen < 0.01) return;
    final box = element.renderObject;
    if (box is RenderBox && box.attached && box.hasSize) {
      _paintedBy(widget, box, seen, painted);
    }
    // Leaves out the pages and tabs that are kept but not shown.
    element.debugVisitOnstageChildren((child) => visit(child, seen));
  }

  WidgetsBinding.instance.rootElement?.visitChildren((e) => visit(e, 1));
  return painted;
}

void _paintedBy(
  Widget widget,
  RenderBox box,
  double opacity,
  List<Map<String, Object?>> painted,
) {
  switch (widget) {
    case ColoredBox(:final color):
      _box(painted, box, opacity, fill: color);
    case DecoratedBox(:final BoxDecoration decoration):
      _decoration(painted, box, opacity, decoration);
    case DecoratedBox(:final ShapeDecoration decoration):
      _shape(
        painted,
        box,
        opacity,
        decoration.color,
        decoration.shape,
        decoration.shadows?.isNotEmpty ?? false,
      );
    case PhysicalModel(:final color, :final borderRadius, :final elevation):
      _box(
        painted,
        box,
        opacity,
        fill: color,
        radius: borderRadius,
        shadow: elevation > 0,
      );
    case PhysicalShape(:final color, :final elevation, :final clipper):
      _shape(
        painted,
        box,
        opacity,
        color,
        clipper is ShapeBorderClipper ? clipper.shape : null,
        elevation > 0,
      );
    // Icons are drawn by hand; bigger drawings are charts and the like.
    case CustomPaint(painter: != null, child: null)
        when box.size.longestSide <= 48:
      // Around its middle, so that one that turns keeps its size.
      final at = Rect.fromCenter(
        center: _rect(box).center,
        width: box.size.width,
        height: box.size.height,
      );
      painted.add({'kind': 'icon', ..._at(at)});
    case EditableText():
      final text = widget.controller.text;
      if (text.isEmpty) return;
      _text(
        painted,
        box,
        opacity,
        widget.obscureText ? '•' * text.length : text,
        widget.style,
      );
    case RichText(:final text) when box is RenderParagraph:
      _spans(painted, box, opacity, text);
    default:
  }
}

void _decoration(
  List<Map<String, Object?>> painted,
  RenderBox box,
  double opacity,
  BoxDecoration decoration,
) {
  final border = decoration.border;
  final sides = switch (border) {
    Border() => [border.top, border.right, border.bottom, border.left],
    BorderDirectional() => [
      border.top,
      border.end,
      border.bottom,
      border.start,
    ],
    _ => const <BorderSide>[],
  }.where((side) => side.style != BorderStyle.none && side.width > 0);
  _box(
    painted,
    box,
    opacity,
    fill: decoration.color,
    side: sides.firstOrNull,
    radius: decoration.borderRadius?.resolve(TextDirection.ltr),
    circle: decoration.shape == BoxShape.circle,
    shadow: decoration.boxShadow?.any((s) => s.color.a > 0) ?? false,
    always: decoration.gradient != null || decoration.image != null,
  );
}

void _shape(
  List<Map<String, Object?>> painted,
  RenderBox box,
  double opacity,
  Color? fill,
  ShapeBorder? shape,
  bool shadow,
) => _box(
  painted,
  box,
  opacity,
  fill: fill,
  side: shape is OutlinedBorder && shape.side.style != BorderStyle.none
      ? shape.side
      : null,
  radius: shape is RoundedRectangleBorder
      ? shape.borderRadius.resolve(TextDirection.ltr)
      : null,
  circle: shape is CircleBorder || shape is StadiumBorder,
  shadow: shadow || _paintsShadow(shape),
);

/// The surface of a menu paints its shadow itself, in a shape of its own.
bool _paintsShadow(ShapeBorder? shape) {
  try {
    return ((shape as dynamic).shadow as List).isNotEmpty;
  } on NoSuchMethodError {
    return false;
  }
}

void _box(
  List<Map<String, Object?>> painted,
  RenderBox box,
  double opacity, {
  Color? fill,
  BorderSide? side,
  BorderRadius? radius,
  bool circle = false,
  bool shadow = false,
  bool always = false,
}) {
  final filled = _colour(fill, opacity);
  final border = side == null ? null : _colour(side.color, opacity);
  if (filled == null && border == null && !shadow && !always) return;
  // A focus ring is a border drawn outside its box.
  final outside = border == null ? 0.0 : side!.strokeOutset;
  final rect = _rect(box).inflate(outside);
  if (rect.width < 1 || rect.height < 1) return;
  final corner = radius?.topLeft.x ?? 0;
  final half = rect.shortestSide / 2;
  painted.add({
    'kind': 'box',
    ..._at(rect),
    'fill': filled,
    'border': border,
    'borderWidth': border == null ? 0 : side!.width,
    'radius': circle
        ? half
        : (corner == 0 ? 0 : corner + outside).clamp(0, half),
    'shadow': shadow,
  });
}

/// Each run of one style is a text of its own, as each text node is on the web.
void _spans(
  List<Map<String, Object?>> painted,
  RenderParagraph paragraph,
  double opacity,
  InlineSpan root,
) {
  var offset = 0;
  void walk(InlineSpan span, TextStyle inherited) {
    final style = inherited.merge(span.style);
    if (span is TextSpan) {
      final text = span.text ?? '';
      if (text.trim().isNotEmpty) {
        final selection = TextSelection(
          baseOffset: offset,
          extentOffset: offset + text.length,
        );
        final boxes = paragraph.getBoxesForSelection(selection);
        if (boxes.isNotEmpty) {
          final local = boxes
              .map((b) => b.toRect())
              .reduce((a, b) => a.expandToInclude(b));
          _text(painted, paragraph, opacity, text, style, local: local);
        }
      }
      offset += text.length;
      for (final child in span.children ?? const <InlineSpan>[]) {
        walk(child, style);
      }
    } else {
      offset += 1;
    }
  }

  walk(root, const TextStyle());
}

bool _isIcon(String text) {
  final rune = text.runes.first;
  return text.runes.length == 1 &&
      (rune >= 0xE000 && rune <= 0xF8FF || rune >= 0xF0000);
}

void _text(
  List<Map<String, Object?>> painted,
  RenderBox box,
  double opacity,
  String text,
  TextStyle style, {
  Rect? local,
}) {
  final rect = _rect(box, local);
  final color = _colour(style.color, opacity);
  if (color == null || rect.width < 1) return;
  if (_isIcon(text)) {
    painted.add({'kind': 'icon', ..._at(_rect(box)), 'color': color});
    return;
  }
  painted.add({
    'kind': 'text',
    ..._at(rect),
    'text': text.replaceAll(RegExp(r'\s+'), ' ').trim(),
    'size': style.fontSize ?? 14,
    'weight': (style.fontWeight ?? FontWeight.w400).value,
    'color': color,
  });
}

Rect _rect(RenderBox box, [Rect? local]) => MatrixUtils.transformRect(
  box.getTransformTo(null),
  local ?? Offset.zero & box.size,
);

Map<String, double> _at(Rect rect) => {
  'x': rect.left,
  'y': rect.top,
  'w': rect.width,
  'h': rect.height,
};

List<num>? _colour(Color? color, double opacity) {
  if (color == null) return null;
  final alpha = (color.a * opacity * 100).round() / 100;
  if (alpha < 0.01) return null;
  int byte(double part) => (part * 255).round();
  return [byte(color.r), byte(color.g), byte(color.b), alpha];
}
