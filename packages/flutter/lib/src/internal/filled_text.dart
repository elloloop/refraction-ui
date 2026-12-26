import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A fill behind the letters of a text from [start] up to [end], which count
/// like those of a [TextSelection].
///
/// It reaches [padding] past the letters and takes no room for that.
typedef TextFill = ({
  int start,
  int end,
  Color color,
  BorderRadius borderRadius,
  EdgeInsets padding,
});

/// The text that [box] draws, or null when it draws none.
RenderParagraph? paragraphIn(RenderObject? box) {
  if (box == null || box is RenderParagraph) return box as RenderParagraph?;
  RenderParagraph? found;
  box.visitChildren((child) => found ??= paragraphIn(child));
  return found;
}

/// A [Text] with fills behind some of its letters.
///
/// The `backgroundColor` of a [TextStyle] is as high as its line and has square
/// corners. A fill is as high as its letters, has corners, and starts anew on
/// each line, like the background of an inline element on the web.
class FilledText extends SingleChildRenderObjectWidget {
  final List<TextFill> fills;

  const FilledText({
    super.key,
    required this.fills,
    required Widget super.child,
  });

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFilledText(fills);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderObject renderObject,
  ) => (renderObject as _RenderFilledText).fills = fills;
}

class _RenderFilledText extends RenderProxyBox {
  List<TextFill> _fills;

  _RenderFilledText(this._fills);

  set fills(List<TextFill> value) {
    if (listEquals(value, _fills)) return;
    _fills = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_fills.isNotEmpty) {
      if (paragraphIn(child) case final paragraph?) {
        _paintFills(
          context.canvas,
          paragraph,
          offset + paragraph.localToGlobal(Offset.zero, ancestor: this),
        );
      }
    }
    super.paint(context, offset);
  }

  void _paintFills(Canvas canvas, RenderParagraph paragraph, Offset place) {
    for (final fill in _fills) {
      final paint = Paint()..color = fill.color;
      for (final letters in _lines(paragraph, fill)) {
        // What does not fit is cut off, and its fill with it.
        final shown = letters.intersect(Offset.zero & paragraph.size);
        if (shown.width <= 0 || shown.height <= 0) continue;
        canvas.drawRRect(
          fill.borderRadius.toRRect(
            fill.padding.inflateRect(shown.shift(place)),
          ),
          paint,
        );
      }
    }
  }

  static final _pieces = RegExp(r'(\s+)|\S+');

  /// One box for each line that [fill] is on. The letters of a line come in
  /// several where the font changes, such as at an emoji.
  static List<Rect> _lines(RenderParagraph paragraph, TextFill fill) {
    final lines = <Rect>[];
    void add(Rect letters) {
      final last = lines.lastOrNull;
      if (last != null &&
          _onOneLine(letters, last) &&
          letters.left < last.right + 1 &&
          letters.right > last.left - 1) {
        lines.last = last.expandToInclude(letters);
      } else {
        lines.add(letters);
      }
    }

    final text = paragraph.text.toPlainText(includeSemanticsLabels: false);
    var space = const <Rect>[];
    for (final piece in _pieces.allMatches(
      text.substring(fill.start, fill.end),
    )) {
      final boxes = [
        for (final box in paragraph.getBoxesForSelection(
          TextSelection(
            baseOffset: fill.start + piece.start,
            extentOffset: fill.start + piece.end,
          ),
        ))
          box.toRect(),
      ];
      if (piece[1] != null) {
        space = boxes;
        continue;
      }
      if (boxes.isEmpty) continue;
      // The space where a line ends has no fill.
      space.where((box) => _onOneLine(box, boxes.first)).forEach(add);
      space = const [];
      boxes.forEach(add);
    }
    space.forEach(add);
    return lines;
  }

  static bool _onOneLine(Rect a, Rect b) =>
      a.center.dy > b.top && a.center.dy < b.bottom;
}
